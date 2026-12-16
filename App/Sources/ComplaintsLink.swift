import Foundation

/// 2.7: the "No complaining" habit ticks itself. AMS Stop Complaining writes `Documents/Glance/complaints.json`
/// into AMS Walk Through's iCloud container (figure "7 of 21" or "Not started", updated = ISO 8601 moment).
/// Its count = complaint-free days in a row UP TO YESTERDAY of the day it was written. So the N days before the
/// `updated` day were free: each of them is ticked on the linked habit. Never un-ticks, never touches a skip mark
/// or a day before the habit was made. When the file cannot be read, Settings and the habit page say so.
enum ComplaintsLink {
    static let container = WalkGlance.container
    static let path = "Documents/Glance/complaints.json"
    static let flagKey = "autoFrom"
    static let flagValue = "stopComplaining"
    /// The newest day this link already handled: a day the user unticks by hand stays unticked.
    static let doneUpToKey = "autoUpTo"
    static let habitName = "No complaining"
    /// How far back one reading may tick (a new habit gets the run Stop Complaining already counted).
    static let reach = 60

    struct Glance: Decodable, Equatable {
        var figure: String
        var updated: String
        /// 2.7.1: the local day Stop Complaining made the count ("YYYY-MM-DD"), when it writes one. Wins over `updated`.
        var day: String? = nil

        /// The day the count belongs to: `day` when valid, else the day of `updated` on this device.
        var countDay: String? {
            let fromMoment = ComplaintsLink.moment(updated).map(DayKey.key)
            // Only an exact, real day within one day of `updated` is trusted; otherwise the moment decides.
            if let day, day.count == 10, let d = DayKey.date(day), DayKey.key(d) == day {
                guard let m = fromMoment else { return day }
                if day == m || DayKey.add(day, days: 1) == m || DayKey.add(day, days: -1) == m { return day }
            }
            return fromMoment
        }
    }

    /// What Settings and the habit page show.
    enum Status: Equatable {
        case notRead
        case ok(figure: String, updated: Date)
        /// Read fine, but Stop Complaining has not written for more than a day.
        case old(figure: String, updated: Date)
        case problem(String)

        var line: String {
            switch self {
            case .notRead: return "Not read yet"
            case .ok(let figure, let updated):
                let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .short
                return (figure == "Not started" ? "Not started in Stop Complaining" : "Day \(figure)") + " · read \(f.string(from: updated))"
            case .old(_, let updated):
                let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .none
                return "Last count from Stop Complaining is from \(f.string(from: updated)). Open it to bring the count up to date."
            case .problem(let p): return p
            }
        }
        /// "7 of 21" for the Today card; nil when not started or not read.
        var run: String? {
            switch self {
            case .ok(let f, _): return f == "Not started" ? nil : f   // an old count is not shown as current
            default: return nil
            }
        }
        var isProblem: Bool { switch self { case .problem, .old: return true; default: return false } }
    }

    /// The count in "7 of 21"; "Not started" = 0; nil = a figure this app does not understand.
    static func count(_ figure: String) -> Int? {
        if figure == "Not started" { return 0 }
        guard let first = figure.split(separator: " ").first, let n = Int(first), n >= 0 else { return nil }
        return n
    }

    static func moment(_ text: String) -> Date? {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = f.date(from: text) { return d }
        f.formatOptions = [.withInternetDateTime]
        return f.date(from: text)
    }

    /// The day keys to tick on `habit` for this reading. Pure — the data test checks it.
    static func daysToTick(_ glance: Glance, habit: Habit, today: String) -> [String]? {
        guard let n = count(glance.figure), moment(glance.updated) != nil, let writtenDay = glance.countDay else { return nil }
        guard writtenDay <= today else { return [] }   // a clock ahead of ours: wait
        // Not limited by createdAt: a habit added mid-run gets the days already counted.
        var made = "0000-00-00"
        if case .string(let upTo)? = habit.extra[doneUpToKey] { made = DayKey.add(upTo, days: 1) }
        var out: [String] = []
        for back in 1...max(1, min(n, reach)) where n > 0 {
            let k = DayKey.add(writtenDay, days: -back)
            guard k >= made else { break }
            if habit.done[k] == nil, !habit.skip.contains(k), habit.isScheduled(k) { out.append(k) }
        }
        return out.sorted()
    }

    static func isLinked(_ h: Habit) -> Bool { h.extra[flagKey] == .string(flagValue) }

    static func newHabit() -> Habit {
        Habit(name: habitName, icon: "chat", color: "#0e9f8e", extra: [flagKey: .string(flagValue)])
    }

    /// Reads the file and ticks the linked habit. Called when the app comes to the front and from Settings.
    @MainActor static func refresh(_ store: Store) {
        guard let habit = store.data.habits.first(where: { !$0.isRemoved && isLinked($0) }) else { return }
        guard !habit.archived else { store.complaints = .problem("The habit is archived, so it is not ticked. Bring it back under Archived habits."); return }
        let id = habit.id
        Task.detached(priority: .utility) {
            let result = read()
            await MainActor.run {
                switch result {
                case .failure(let msg): store.complaints = .problem(msg)
                case .success(let g):
                    guard let h = store.data.habit(id) else { return }
                    guard let at = moment(g.updated), let days = daysToTick(g, habit: h, today: DayKey.today()) else {
                        store.complaints = .problem("Stop Complaining's file could not be understood (count \"\(g.figure)\", date \"\(g.updated)\").")
                        return
                    }
                    let writtenDay = g.countDay ?? DayKey.key(at), today = DayKey.today()
                    guard writtenDay <= today else {
                        store.complaints = .problem("Stop Complaining's count is dated later than this device's clock, so nothing was ticked.")
                        return
                    }
                    store.complaints = Date().timeIntervalSince(at) > 36 * 3600 ? .old(figure: g.figure, updated: at) : .ok(figure: g.figure, updated: at)
                    // Watermark = the day before the file's day, once handled, so a hand-untick is never re-ticked.
                    let handled = DayKey.add(writtenDay, days: -1)
                    var upTo = ""; if case .string(let u)? = h.extra[doneUpToKey] { upTo = u }
                    guard (count(g.figure) ?? 0) > 0, handled > upTo else { return }
                    let snapshot = h
                    store.update(id) { h in for k in days { h.done[k] = .all }; h.extra[doneUpToKey] = .string(handled) }
                    guard !days.isEmpty else { return }
                    store.showToast(days.count == 1 ? "No complaining: ticked \(dayWord(days[0]))" : "No complaining: \(days.count) days ticked") {
                        store.restore(snapshot)
                    }
                }
            }
        }
    }

    static func dayWord(_ k: String) -> String {
        if k == DayKey.add(DayKey.today(), days: -1) { return "yesterday" }
        guard let d = DayKey.date(k) else { return k }
        let f = DateFormatter(); f.dateFormat = "EEE d MMM"; return f.string(from: d)
    }

    private enum ReadResult { case success(Glance), failure(String) }

    private static func read() -> ReadResult {
        let fm = FileManager.default
        guard let root = fm.url(forUbiquityContainerIdentifier: container) else {
            return .failure("Cannot reach Walk Through's iCloud folder, where Stop Complaining leaves its count. Is iCloud on?")
        }
        let url = root.appendingPathComponent(path)
        try? fm.startDownloadingUbiquitousItem(at: url)
        if !fm.fileExists(atPath: url.path) {
            let cloudCopy = url.deletingLastPathComponent().appendingPathComponent("." + url.lastPathComponent + ".icloud")
            return .failure(fm.fileExists(atPath: cloudCopy.path)
                ? "Stop Complaining's count is still coming down from iCloud. Try again in a moment."
                : "No count from Stop Complaining yet. Open AMS Stop Complaining once, then come back.")
        }
        var raw: Data?
        var err: NSError?
        NSFileCoordinator().coordinate(readingItemAt: url, options: [], error: &err) { u in raw = try? Data(contentsOf: u) }
        guard let raw else {
            return .failure("Stop Complaining's count could not be opened" + (err.map { ": \($0.localizedDescription)" } ?? "."))
        }
        guard let g = try? JSONDecoder().decode(Glance.self, from: raw) else {
            return .failure("Stop Complaining's file could not be read.")
        }
        return .success(g)
    }
}
