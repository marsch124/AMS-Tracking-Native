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
