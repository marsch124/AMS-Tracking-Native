import SwiftUI

/// Where the user is. iPhone: one stack on Today, the floating bar (Stats · ＋ · Settings).
/// iPad and Mac (his pick 2, 26 Nov 2026): sidebar · the chosen part (Today, Stats …) · the tapped habit's page.
enum AppSection: String, CaseIterable, Identifiable, Hashable {
    case today, stats, lastWeek, lastMonth, aspirations, settings
    var id: String { rawValue }
    var title: String {
        switch self {
        case .today: "Today"
        case .stats: "Stats"
        case .lastWeek: "Last week"
        case .lastMonth: "Last month"
        case .aspirations: "Aspirations"
        case .settings: "Settings"
        }
    }
    var icon: String {
        switch self {
        case .today: "grid"
        case .stats: "chart"
        case .lastWeek, .lastMonth: "bulb"
        case .aspirations: "target"
        case .settings: "sliders"
        }
    }
}

enum Route: Hashable {
    case habit(String)
    case section(AppSection)
}

enum SheetKind: Identifiable, Hashable {
    case addHabit(prefill: HabitPrefill?)
    case editHabit(String)
    case settings
    var id: String {
        switch self {
        case .addHabit(let p): "add-\(p?.name ?? "")"
        case .editHabit(let id): "edit-\(id)"
        case .settings: "settings"
        }
    }
}

/// A suggestion from Last week ("Add this habit") fills the new-habit sheet; nothing is made until Save.
struct HabitPrefill: Hashable {
    var name: String
    var icon: String
    var type: HabitType
    var target: Int?
}

@MainActor
final class Nav: ObservableObject {
    @Published var path: [Route] = []
    @Published var section: AppSection? = .today
    @Published var selectedHabit: String?
    @Published var sheet: SheetKind?
    /// A week dot was tapped: the habit page opens on that day's month and flashes the day.
    @Published var focusDay: String?
    var wide = false
    /// The Today page works on yesterday (2.2). Ends with "Back to today", when yesterday is complete,
    /// or when the app goes to the background.
    @Published var yesterday = false
    /// 2.4: Tracking was opened by a Walk Through link → "Back to Walk Through" shows on Today for 10 minutes.
    @Published var walkBack = WalkLinks.showsBack(openedAt: WalkLinks.openedAt)
    /// 2.5: seconds left before Tracking goes back to Walk Through by itself (nil = not counting).
    @Published var walkCountdown: Int?

    func open(habit id: String, day: String? = nil) {
        focusDay = day
        if wide { selectedHabit = id } else {
            if case .habit(let current)? = path.last, current == id { return }
            path.append(.habit(id))
        }
    }
    func open(_ s: AppSection) {
        if s == .settings && !wide { sheet = .settings; return }
        if wide { section = s } else { path.append(.section(s)) }
    }
    func back() { if !path.isEmpty { path.removeLast() } }
}

struct RootView: View {
    @EnvironmentObject var store: Store
    @StateObject private var nav = Nav()
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.scenePhase) private var phase

    private var wide: Bool {
        #if os(macOS)
        true
        #else
        sizeClass == .regular
        #endif
    }
    private var scheme: ColorScheme? {
        let args = ProcessInfo.processInfo.arguments
        if args.contains("-dark") { return .dark }
        if args.contains("-light") { return .light }
        switch store.data.settings.theme { case "light": return .light; case "dark": return .dark; default: return nil }
    }

    var body: some View {
        Group {
            // 2.6 pictures only (-uiTesting -guidePage): How it works on its own, to look at it without taps.
            if PictureArgs.guidePage { NavigationStack { GuideScreen() } }
            else if wide { WideRoot() } else { PhoneRoot() }
        }
        .environmentObject(nav)
        .onAppear { nav.wide = wide }
        .onChange(of: wide) { _, w in nav.wide = w }
        .overlay(alignment: .bottom) { ToastBar().padding(.bottom, wide ? 22 : 92) }
        .overlay { CelebrationOverlay() }
        .sheet(item: $nav.sheet) { kind in
            Group {
                switch kind {
                case .addHabit(let prefill): HabitFormSheet(editing: nil, prefill: prefill)
                case .editHabit(let id): HabitFormSheet(editing: id, prefill: nil)
                case .settings: NavigationStack { SettingsScreen() }
                }
            }
            .environmentObject(store)
            .environmentObject(nav)
            .preferredColorScheme(scheme)
        }
        .preferredColorScheme(scheme)
        .tint(Ink.accent)
        .onChange(of: phase) { _, p in
            if p == .active {
                store.syncNow(); applyPendingQuickAction()
                nav.walkBack = WalkLinks.showsBack(openedAt: WalkLinks.openedAt)
                ComplaintsLink.refresh(store)   // 2.7: No complaining ticks itself
            }
            if p == .background {
                nav.yesterday = false
                store.saveNow()
                #if os(iOS)
                QuickActions.refresh(store.data)   // "Next: …" stays right across midnight
                #endif
            }
        }
        .onOpenURL { url in
            // 2.4: amstracking://today and amstracking://yesterday (AMS Walk Through opens them).
            // On iPhone and iPad the scene delegate receives them instead (Fasting.swift); this serves the Mac.
            guard let type = WalkLinks.target(url) else { return }
            openFromMenu(type)
        }
        .onReceive(QuickNav.shared.$request) { r in
            guard let r else { return }
            QuickNav.shared.request = nil
            openFromMenu(r)
        }
        .onAppear {
            applyPendingQuickAction()
            QuickActions.takeShellSteps()
            DispatchQueue.main.async { PictureArgs.apply(nav) }
        }
    }

    /// The icon menu's page-opening entries (2.1).
    private func openFromMenu(_ type: String) {
        #if os(iOS)
        nav.walkBack = WalkLinks.showsBack(openedAt: WalkLinks.openedAt)
        #endif
        if type == QuickActions.addItem {
            if case .addHabit? = nav.sheet { return }
            if nav.sheet != nil {
                nav.sheet = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { nav.sheet = .addHabit(prefill: nil) }
            } else { nav.sheet = .addHabit(prefill: nil) }
            return
        }
        nav.sheet = nil
        if !nav.wide { nav.path = [] }
        if type == QuickActions.todayItem || type == QuickActions.yesterdayItem { nav.selectedHabit = nil }   // 2.5: iPad shows Today alone
        if type.hasPrefix(QuickActions.nextPrefix) {
            let id = String(type.dropFirst(QuickActions.nextPrefix.count))
            guard store.data.habit(id) != nil else { return }
            if nav.wide { nav.section = .today }
            nav.open(habit: id)
        } else if type == QuickActions.lastWeekItem {
            nav.open(.lastWeek)
        } else if type == QuickActions.todayItem {
            if nav.wide { nav.section = .today }
            nav.yesterday = false
        } else if type == QuickActions.yesterdayItem {
            if nav.wide { nav.section = .today }
            if SideEffects.openToday(store.data, day: DayKey.add(DayKey.now, days: -1)).isEmpty {
                nav.yesterday = false
                store.showToast("Yesterday is complete", action: "")   // 2.5: nothing to fill in, so Today stays
            } else { nav.yesterday = true }
        }
    }

    private func applyPendingQuickAction() {
        if let t = QuickActions.pending { QuickActions.pending = nil; QuickActions.handle(t) }
    }
}

// MARK: - iPhone

struct PhoneRoot: View {
    @EnvironmentObject var nav: Nav

    var body: some View {
        NavigationStack(path: $nav.path) {
            TodayScreen()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .habit(let id): HabitDetailScreen(habitID: id)
                    case .section(let s): SectionScreen(section: s)
                    }
                }
        }
    }
}

/// One part of the app by its section.
struct SectionScreen: View {
    let section: AppSection
    var body: some View {
        switch section {
        case .today: TodayScreen()
        case .stats: StatsScreen()
        case .lastWeek: LastWeekScreen()
        case .lastMonth: LastMonthScreen()
        case .aspirations: AspirationsScreen()
        case .settings: SettingsScreen()
        }
    }
}

// MARK: - iPad and Mac

struct WideRoot: View {
    @EnvironmentObject var nav: Nav
    @EnvironmentObject var store: Store
    @State private var columns = NavigationSplitViewVisibility.all

    var body: some View {
        NavigationSplitView(columnVisibility: $columns) {
            List(selection: $nav.section) {
                ForEach(AppSection.allCases) { s in
                    Label { Text(s.title) } icon: { TrackIcon(name: s.icon, size: 20, color: Ink.accent) }
                        .tag(s)
                        .accessibilityIdentifier("sidebar-\(s.rawValue)")
                }
            }
            .navigationTitle("Tracking")
            #if os(macOS)
            .navigationSplitViewColumnWidth(min: 170, ideal: 190)
            #endif
            .safeAreaInset(edge: .bottom) {
                Text("Version \(AppInfo.version)").font(.caption2).foregroundStyle(Ink.dim)
                    .padding(8).accessibilityIdentifier("sidebar-version")
            }
        } content: {
            NavigationStack {
                SectionScreen(section: nav.section ?? .today)
            }
            .navigationSplitViewColumnWidth(min: 340, ideal: 400, max: 520)
        } detail: {
            NavigationStack {
                if let id = nav.selectedHabit, store.data.habit(id) != nil {
                    HabitDetailScreen(habitID: id).id(id)
                } else {
                    PickAHabit()
                }
            }
        }
    }
}

private struct PickAHabit: View {
    var body: some View {
        VStack(spacing: 10) {
            TrackIcon(name: "grid", size: 44, color: Ink.dim)
            Text("Tap a habit to see its page here.").font(.subheadline).foregroundStyle(Ink.dim)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Ink.bg)
        .accessibilityIdentifier("detail-empty")
    }
}

enum AppInfo {
    static var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?" }
    static var build: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "?" }
}
