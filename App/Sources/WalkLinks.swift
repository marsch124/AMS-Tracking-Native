import Foundation

/// Links other apps open (2.4), made for AMS Walk Through:
/// amstracking://today → Today, amstracking://yesterday → Today in Yesterday mode.
/// After such a link, Today shows "Back to Walk Through" for 10 minutes (iPhone and iPad);
/// a tap opens amswalk://done, which ticks Walk Through's waiting step.
enum WalkLinks {
    static let scheme = "amstracking"
    static let backURL = URL(string: "amswalk://done")!
    static let window: TimeInterval = 10 * 60
    static let key = "walk.linkOpenedAt"

    /// The menu entry a link stands for, or nil when the link is not ours.
    static func target(_ url: URL) -> String? {
        guard url.scheme?.lowercased() == scheme else { return nil }
        return url.host?.lowercased() == "yesterday" ? QuickActions.yesterdayItem : QuickActions.todayItem
    }

    /// Whether "Back to Walk Through" shows, given when the link came in.
    static func showsBack(openedAt: Date?, now: Date = Date()) -> Bool {
        guard let openedAt else { return false }
        let age = now.timeIntervalSince(openedAt)
        return age >= 0 && age < window
    }

    static var openedAt: Date? {
        get { UserDefaults.standard.object(forKey: key) as? Date }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}

/// 2.5: the Habits figure for AMS Walk Through's Board and its Tracking step. One small file,
/// `Documents/Glance/habits.json`, in Walk Through's iCloud container (contract: Walk Through's `GlanceFile`).
/// `doneToday` true = nothing open today → Walk Through's Tracking step ticks itself.
enum WalkGlance {
    static let container = "iCloud.com.schabbauer.AMSWalkThrough"

    struct File: Codable, Equatable {
        var tile = "habits"
        var figure: String
        var line: String
        var dots: [Int]
        var doneToday: Bool
        var updated: String
    }

    /// Today's figure: "4 of 6", line "Open: Workout, Reading" or "All done today". Nil with no habit due today.
    @MainActor static func make(_ data: TrackingData, day: Date = DayKey.now, now: Date = Date()) -> File? {
        let k = DayKey.key(day)
        let due = data.activeHabits.filter { $0.isScheduled(k) && $0.trackedFrom(today: k) <= k }
        guard !due.isEmpty else { return nil }
        let open = SideEffects.openToday(data, day: day)
        let done = due.count - open.count
        let line = open.isEmpty ? "All done today" : "Open: " + open.map(\.name).joined(separator: ", ")
        return File(figure: "\(done) of \(due.count)", line: line, dots: [due.count, done], doneToday: open.isEmpty,
                    updated: ISO8601DateFormatter().string(from: now))
    }

    private static var last: File?
    /// Writes the file when the figure changed (iPhone and iPad; quietly nothing without the container).
    @MainActor static func write(_ data: TrackingData) {
        #if os(iOS)
        guard let f = make(data) else { return }
        if var a = last { a.updated = f.updated; if a == f { return } }   // unchanged figure: not written again
        last = f
        Task.detached(priority: .utility) {
            guard let root = FileManager.default.url(forUbiquityContainerIdentifier: container),
                  let raw = try? JSONEncoder().encode(f) else { return }
            let dir = root.appendingPathComponent("Documents/Glance")
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            try? raw.write(to: dir.appendingPathComponent("habits.json"), options: .atomic)
        }
        #endif
    }
}
