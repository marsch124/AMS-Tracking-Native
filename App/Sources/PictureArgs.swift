import Foundation

/// Test runs only (-uiTesting): open a part, a habit or a sheet straight away, so the Mac and iPad can be
/// photographed page by page without clicks (tools/mac-pictures.sh).  -section stats  -habit h_fast  -sheet add|settings
@MainActor
enum PictureArgs {
    static func apply(_ nav: Nav) {
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-uiTesting") else { return }
        func value(_ key: String) -> String? {
            guard let i = args.firstIndex(of: key), i + 1 < args.count else { return nil }
            return args[i + 1]
        }
        if let s = value("-section"), let section = AppSection(rawValue: s) { nav.open(section) }
        if let h = value("-habit") { nav.open(habit: h) }
        // A Home Screen menu tap, as if it came from the icon (2.1): "next", "add", "lastWeek", "today".
        if let q = value("-quick") {
            #if os(iOS)
            let plan = QuickActions.plan(Store.shared.data)
            let type = q == "next" ? plan.first { $0.type.hasPrefix(QuickActions.nextPrefix) }?.type
                : ["add": QuickActions.addItem, "yesterday": QuickActions.yesterdayItem, "lastWeek": QuickActions.lastWeekItem, "today": QuickActions.todayItem][q]
            if let type { QuickActions.handle(type) }
            #endif
        }
        if args.contains("-yesterday") { nav.yesterday = true }   // 2.2: Today in Yesterday mode
        if args.contains("-walkBack") { WalkLinks.openedAt = Date(); nav.walkBack = true }     // 2.4: as if Walk Through opened Tracking
        if args.contains("-walkCountdown") { WalkLinks.openedAt = Date(); nav.walkBack = true; nav.walkCountdown = 30 }   // 2.5: the going-back count (held long for a picture)
        switch value("-sheet") {
        case "add": nav.sheet = .addHabit(prefill: nil)
        case "settings": nav.sheet = .settings
        case "edit": if let h = value("-habit") { nav.sheet = .editHabit(h) }
        default: break
        }
    }
}
