import SwiftUI

/// Settings › How it works (2.6): the course line, then one card per part of `GuideContent.sections` (title, a picture
/// of the real screen by day and by night, short lines), then "Signs in this app". A tap on a picture opens it bigger:
/// a sheet on iPhone, the whole screen on iPad (a sheet there is only a small form), a large sheet on the Mac.
/// The old paragraphs are in docs/spec/04-guide-details.md.
struct GuideScreen: View {
    @State private var viewing: GuideSection?
    @State private var signsOpen = false
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var sizeClass
    #endif

    var body: some View {
        Page(id: "screen-guide") {
            PageTitle(title: "How it works", subtitle: "One picture per part; tap a picture to see it bigger")
            if let url = URL(string: "https://claude.ai/artifact/SnQp9wQLrdGd9eCYsJzADQ") {
                Link(destination: url) {
                    HStack(spacing: 10) {
                        Text("Course: learn it with a practice screen").font(.headline.weight(.bold)).foregroundStyle(Ink.accent)
                        Spacer(minLength: 0)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Ink.surface))
                }
                .accessibilityIdentifier("guide-course")
            }
            ForEach(GuideContent.sections) { s in
                GuidePartView(section: s) { viewing = $0 }
            }
            signsTopic
        }
        .onAppear {
            if let id = PictureArgs.guideViewer { viewing = GuideContent.sections.first { $0.id == id } }
            if PictureArgs.guidePage, ProcessInfo.processInfo.arguments.contains("-signsOpen") { signsOpen = true }
        }
        #if os(iOS)
        .sheet(item: sheetItem) { GuideViewerView(section: $0) }
        .fullScreenCover(item: coverItem) { GuideViewerView(section: $0) }
        #else
        .sheet(item: $viewing) { GuideViewerView(section: $0) }
        #endif
    }

    #if os(iOS)
    private var sheetItem: Binding<GuideSection?> {
        Binding(get: { sizeClass == .regular ? nil : viewing }, set: { viewing = $0 })
    }
    private var coverItem: Binding<GuideSection?> {
        Binding(get: { sizeClass == .regular ? viewing : nil }, set: { viewing = $0 })
    }
    #endif

    // MARK: Signs in this app

    private var signsTopic: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeOut(duration: 0.15)) { signsOpen.toggle() }
            } label: {
                HStack(spacing: 10) {
                    TrackIcon(name: "help", size: 22, color: Ink.accent)
                    Text("Signs in this app").font(.title3.weight(.bold)).foregroundStyle(Ink.text)
                    Spacer(minLength: 0)
                    Text(signsOpen ? "Hide" : "Show").font(.footnote.weight(.semibold)).foregroundStyle(Ink.accent)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("signs")
            if signsOpen {
                Text("Every mark and colour that means something. A mark or colour keeps the same meaning everywhere.")
                    .font(.subheadline).foregroundStyle(Ink.dim)
                ForEach(SignList.groups) { g in
                    Text(g.title).font(.footnote.weight(.heavy)).foregroundStyle(Ink.dim).textCase(.uppercase).padding(.top, 6)
                    ForEach(g.rows) { r in
                        HStack(alignment: .top, spacing: 12) {
                            r.mark.frame(width: 38, height: 26)
                            (Text(r.name).fontWeight(.bold) + Text(" — ") + Text(r.meaning))
                                .font(.subheadline).foregroundStyle(Ink.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Ink.surface))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("guide-signs")
    }
}

// MARK: - The marks

struct SignRow: Identifiable {
    let name: String
    let meaning: String
    let mark: AnyView
    var id: String { name }
}

struct SignGroup: Identifiable {
    let title: String
    let rows: [SignRow]
    var id: String { title }
}

private func icon(_ n: String, _ c: Color = Ink.text) -> AnyView { AnyView(TrackIcon(name: n, size: 22, color: c)) }
private func dot(_ c: Color, size: CGFloat = 14, filled: Bool = true, dashed: Bool = false) -> AnyView {
    AnyView(Group {
        if filled { Circle().fill(c) }
        else if dashed { Circle().strokeBorder(c, style: StrokeStyle(lineWidth: 1.6, dash: [3, 2.5])) }
        else { Circle().strokeBorder(c, lineWidth: 2) }
    }.frame(width: size, height: size))
}
private func ring(_ c: Color) -> AnyView { AnyView(Circle().strokeBorder(c, lineWidth: 3.5).frame(width: 22, height: 22)) }
private func word(_ t: String, _ c: Color = Ink.text) -> AnyView {
    AnyView(Text(t).font(.caption.weight(.bold)).foregroundStyle(c).lineLimit(1).minimumScaleFactor(0.6))
}
private func squares() -> AnyView {
    AnyView(HStack(spacing: 2) {
        RoundedRectangle(cornerRadius: 2).fill(Ink.accent).frame(width: 7, height: 7)
        RoundedRectangle(cornerRadius: 2).fill(Ink.accent.opacity(0.25)).frame(width: 7, height: 7)
        RoundedRectangle(cornerRadius: 2).strokeBorder(Ink.accent, style: StrokeStyle(lineWidth: 1, dash: [2, 1.5])).frame(width: 7, height: 7)
        RoundedRectangle(cornerRadius: 2).fill(Ink.dim.opacity(0.12)).frame(width: 7, height: 7)
    })
}
private func badge() -> AnyView {
    AnyView(Text("3").font(.caption2.weight(.heavy)).foregroundStyle(.white)
        .frame(minWidth: 18, minHeight: 18).background(Circle().fill(Ink.danger)))
}
private func tick() -> AnyView {
    AnyView(Circle().fill(Ink.accent).frame(width: 22, height: 22)
        .overlay(TrackIcon(name: "check", size: 14, color: .white, lineWidth: 2.2)))
}
private func forkAndKnife() -> AnyView {
    AnyView(Image("QuickStop").renderingMode(.template).resizable().scaledToFit().frame(width: 20, height: 20).foregroundStyle(Ink.text))
}
private func backArrow() -> AnyView {
    AnyView(Image("QuickYesterday").renderingMode(.template).resizable().scaledToFit().frame(width: 20, height: 20).foregroundStyle(Ink.text))
}
private func backToWalk() -> AnyView {
    AnyView(Image(systemName: "arrow.uturn.backward").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
        .frame(width: 34, height: 22).background(Capsule().fill(Ink.accent)))
}
private func yesterdayBand() -> AnyView {
    AnyView(RoundedRectangle(cornerRadius: 6).fill(Ink.yesterday).frame(width: 34, height: 14))
}
private func dropOutline() -> AnyView {
    AnyView(RoundedRectangle(cornerRadius: 6).strokeBorder(Ink.accent, lineWidth: 2.5).frame(width: 34, height: 20))
}

enum SignList {
    static let groups: [SignGroup] = [
        SignGroup(title: "Today", rows: [
            SignRow(name: "Big circle with a tick", meaning: "the habit is done today. Tap again to undo.", mark: tick()),
            SignRow(name: "Plus (＋)", meaning: "add a new habit.", mark: icon("plus", Ink.accent)),
            SignRow(name: "Flame and a number", meaning: "your streak: days (or weeks) in a row.", mark: icon("flame", Ink.accent)),
            SignRow(name: "Week dots, M to S", meaning: "this week, Monday first. Filled = done, dimmed = not scheduled that day, dashed outline = skip day. Tap a dot to open that day in the calendar.", mark: dot(Ink.accent)),
            SignRow(name: "Skip day (hollow, dashed outline)", meaning: "an excused day. It neither breaks nor extends a streak. In the fasting calendar it is a dashed circle with a dash (–).", mark: dot(Ink.accent, filled: false, dashed: true)),
            SignRow(name: "Small dot next to a name", meaning: "today has a note. Tap it to read it. In the calendar, a small dot under a day also means a note.", mark: dot(Ink.accent, size: 8)),
            SignRow(name: "Pencil", meaning: "edit a habit, or turn on note mode in the calendar.", mark: icon("pencil")),
            SignRow(name: "Purple band and outline", meaning: "Yesterday mode: you are filling in yesterday, not today. The purple band, outline and button always mean yesterday. “Yesterday · 2 open” in purple at the top of Today says how many habits of yesterday are still open.", mark: yesterdayBand()),
            SignRow(name: "Arrow turning back, “Back to Walk Through”", meaning: "a small full-colour button at the top of Today (iPhone and iPad). It shows for 10 minutes after Walk Through opened Tracking. A tap goes back to Walk Through, which ticks the step it was waiting for. With a number (“in 3”) it is counting down and goes back by itself; Stay stops it.", mark: backToWalk()),
            SignRow(name: "Words under the floating bar (iPhone)", meaning: "the three buttons at the bottom of Today carry their words: Stats, Add, Settings — so no mark is left to guess.", mark: word("Stats")),
        ]),
        SignGroup(title: "Moving things", rows: [
            SignRow(name: "Blue outline around a card", meaning: "while you drag a card, the blue outline shows the card it will land on. Let go and it takes that place.", mark: dropOutline()),
            SignRow(name: "Ring while swiping a card", meaning: "grey: not far enough yet, let go and nothing happens. Green: far enough, let go and it fires. Right = done today, left = skip today.", mark: ring(Ink.green)),
            SignRow(name: "Drag handle (Settings, Reorder habits)", meaning: "hold and drag a row up or down to put it in order.", mark: icon("reorder")),
        ]),
        SignGroup(title: "Calendar and pixels", rows: [
            SignRow(name: "Pixel grid", meaning: "solid is a day done, pale is a day not done, dashed is a skip day, very faint is a day still to come. Tap one to see its date and note.", mark: squares()),
        ]),
        SignGroup(title: "Fasting", rows: [
            SignRow(name: "Fasting ring, red", meaning: "a fast is running and is still in the first third of its goal.", mark: ring(Ink.red)),
            SignRow(name: "Fasting ring, yellow", meaning: "the middle third of the goal.", mark: ring(Ink.amber)),
            SignRow(name: "Fasting ring, green", meaning: "nearing or past the goal.", mark: ring(Ink.green)),
            SignRow(name: "Fasting calendar circles", meaning: "green: the day's goal was met. Grey: the fast fell short. Red with a live count: today's fast is still running. Dashed with a dash: skip day.", mark: dot(Ink.green, size: 16)),
            SignRow(name: "Fasting stage colours", meaning: "red: Digestion, yellow: Settling in, light green: Fat burning, deep green: Deep fast.", mark: dot(Ink.chart, size: 16)),
            SignRow(name: "Small capital words under the fasting card", meaning: "they name what a spot does: the one under the button starts or stops, the middle one opens the stats, “edit” under the running timer fixes the start.", mark: word("EDIT", Ink.dim)),
            SignRow(name: "Moon (icon menu)", meaning: "“Start Fasting”: no fast is running.", mark: icon("moon", Ink.accent)),
            SignRow(name: "Fork and knife (icon menu)", meaning: "“Stop Fasting”: a fast is running; the line under it says since when.", mark: forkAndKnife()),
        ]),
        SignGroup(title: "Home Screen icon menu", rows: [
            SignRow(name: "Check mark (icon menu)", meaning: "“Next: …” — the next habit still open today. It opens that habit's page.", mark: icon("check", Ink.accent)),
            SignRow(name: "Back-turn arrow (icon menu)", meaning: "“Fill in Yesterday” — opens Today in Yesterday mode, with the purple band. The same arrow turns back to yesterday only here.", mark: backArrow()),
            SignRow(name: "Plus (icon menu)", meaning: "“Add Habit” — add a new habit. Same plus as on Today.", mark: icon("plus", Ink.accent)),
            SignRow(name: "Light bulb (icon menu)", meaning: "“Last Week” — the written look back. Same bulb as Last week and Last month.", mark: icon("bulb", Ink.accent)),
        ]),
        SignGroup(title: "iPad and Mac sidebar", rows: [
            SignRow(name: "Grid", meaning: "Today — your habit cards.", mark: icon("grid", Ink.accent)),
            SignRow(name: "Chart", meaning: "Stats — streaks, months and achievements.", mark: icon("chart", Ink.accent)),
            SignRow(name: "Light bulb", meaning: "Last week and Last month — the written look back.", mark: icon("bulb", Ink.accent)),
            SignRow(name: "Target", meaning: "Aspirations — who you are becoming.", mark: icon("target", Ink.accent)),
            SignRow(name: "Sliders", meaning: "Settings.", mark: icon("sliders", Ink.accent)),
        ]),
        SignGroup(title: "Colours and warnings", rows: [
            SignRow(name: "Amber text", meaning: "something is out of date or needs a look: iCloud is not in step, a fast running past 24 hours (“still fasting? tap timer to fix”), or an aspiration with nothing running under it, or Stop Complaining's count could not be read.", mark: word("Amber", Ink.stale)),
            SignRow(name: "“Ticks itself from AMS Stop Complaining”", meaning: "on the No complaining habit's page: this habit is ticked for you, the morning after each complaint-free day. You can still tick or untick by hand.", mark: icon("chat", Color(hex: "#0e9f8e"))),
            SignRow(name: "“Stop Complaining: 7/21” on a card", meaning: "the No complaining habit only: Stop Complaining's run towards 21 complaint-free days. The streak above it counts ticks in Tracking.", mark: word("7/21", Ink.dim)),
            SignRow(name: "Number on the app icon", meaning: "scheduled habits still open today, if you switched it on in Settings. On this device only; on the Mac it is on the Dock icon.", mark: badge()),
            SignRow(name: "Red button text or red Delete", meaning: "it removes something for good. Undo bars and the blue word “Undo” take back the last step for a few seconds.", mark: word("Delete", Ink.danger)),
            SignRow(name: "Blue", meaning: "the colour of buttons and links. A habit's own colour always means that habit.", mark: dot(Ink.accent, size: 16)),
        ]),
        SignGroup(title: "This guide", rows: [
            SignRow(name: "Numbered circle on a picture", meaning: "the line with the same number explains that spot. Tap a picture to see it bigger; Done (or Escape on the Mac) closes it.", mark: AnyView(GuideNumber(n: 1, size: 20))),
        ]),
    ]
}

