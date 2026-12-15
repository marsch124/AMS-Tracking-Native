import Foundation

/// Test runs only (-uiTesting): open a part, a habit or a sheet straight away, so the Mac and iPad can be
/// photographed page by page without clicks (tools/mac-pictures.sh).  -section stats  -habit h_fast  -sheet add|settings
@MainActor
enum PictureArgs {
    /// 2.6: "-guidePage" shows How it works alone; "-guideViewer <part id>" opens that part bigger on top.
    static var guidePage: Bool { let a = ProcessInfo.processInfo.arguments; return a.contains("-uiTesting") && a.contains("-guidePage") }
    static var guideViewer: String? {
        let a = ProcessInfo.processInfo.arguments
        guard a.contains("-uiTesting"), let i = a.firstIndex(of: "-guideViewer"), i + 1 < a.count else { return nil }
        return a[i + 1]
    }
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
        #if os(iOS)
        PhonePictures.apply()
        #endif
    }
}

#if os(iOS)
import UIKit

/// 2.6 guide pictures (tools/guide-pictures.py): "-scrollDown 600" moves the page on show down by 600 points,
/// so every part of a long page can be photographed in the simulator without a screen test. Test runs only.
@MainActor
enum PhonePictures {
    static func apply() {
        let args = ProcessInfo.processInfo.arguments
        guard args.contains("-uiTesting"), let i = args.firstIndex(of: "-scrollDown"), i + 1 < args.count,
              let p = Double(args[i + 1]) else { return }
        tryScroll(CGFloat(p), left: 12)
    }

    /// The page may not be laid out yet right after launch: look for it every 0.4 s (up to 12 times), scroll once.
    private static func tryScroll(_ points: CGFloat, left: Int) {
        DispatchQueue.main.asyncAfter(deadline: .now() + (left == 12 ? 1.6 : 0.4)) {
            if !scrollDown(points), left > 1 { tryScroll(points, left: left - 1) }
        }
    }

    /// Moves the page on top (the last tall scrolling view in a window) down by `points`, never past its end.
    private static func scrollDown(_ points: CGFloat) -> Bool {
        var done = false
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for w in scene.windows {
                var found: [UIScrollView] = []
                func walk(_ v: UIView) {
                    if v.isHidden || v.alpha < 0.01 { return }
                    if let s = v as? UIScrollView, s.window != nil, s.bounds.height > 200 { found.append(s) }
                    v.subviews.forEach(walk)
                }
                walk(w)
                guard let page = found.last(where: { $0.contentSize.height > $0.bounds.height + 20 }) else { continue }
                let room = max(0, page.contentSize.height + page.adjustedContentInset.bottom - page.bounds.height)
                page.setContentOffset(CGPoint(x: page.contentOffset.x, y: min(room, page.contentOffset.y + points)), animated: false)
                done = true
            }
        }
        return done
    }
}
#endif
