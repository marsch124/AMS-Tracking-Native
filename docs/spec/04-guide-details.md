# 04 — Guide details (the words of How it works before 2.6)

From 2.6 Settings › How it works shows one picture of the real screen per part and a few one-sentence lines
(App/Sources/GuideContent.swift, pictures by tools/guide-pictures.py). Every detail of the old written guide (2.0–2.5)
lives here, word for word, so nothing is lost. When the app changes, change this chapter too.

## Your devices and the screens

- **One app, three devices** — Tracking runs on iPhone, iPad and Mac with the same icon, and iCloud Drive keeps them in step.
- **iPhone** — Today is the home screen. It has no header: it starts with the first habit card, and each card shows its own state. The settings, stats and add buttons float at the bottom within thumb reach, each with its word under the mark (Stats, Add, Settings). Screens slide like native iOS: a habit's page and Stats push in from the right, going back slides home.
- **iPad and Mac** — Three columns side by side. Left, a sidebar with Today, Stats, Last week, Last month, Aspirations and Settings. In the middle, the part you picked. On the right, the page of the habit you tapped. Nothing needs a back button: tap another habit and the right column changes.
- **Text size** — The app follows the system's text size: make text larger or smaller there and every screen scales with it, icons and buttons included.
- **Gestures** — Swipe the month calendar left or right to change months, and drag any sheet downward to close it. On the Mac, Escape closes a sheet like Cancel, and ⌘N starts a new habit.

## Daily and weekly habits

- **Daily habits** — tap the big circle on a card to check the habit off for today; tap again to undo. The flame shows your current streak: consecutive scheduled days completed. Today doesn't break the streak until it's over. A daily habit can be limited to certain weekdays.
- **Weekly-target habits** — for things like working out, where it's the count that matters, not the day: set a target such as 3× per week and check days off whenever they happen. The card leads with this week's count, “4/6” with “this week” under it, and turns green the moment you reach the target. Under that the flame counts weeks in which you hit the target; the running week never breaks that streak until it's over.
- **Forgot yesterday?** — press and hold the check circle of a daily or weekly habit to mark yesterday done, without opening the calendar. A short Undo bar confirms it, or tells you yesterday was already done. A normal tap still checks off today. On the Mac you can also right-click the card: Done today, Skip today, Yesterday done. Days filled in afterwards never trigger a milestone celebration. For several habits at once, use “Yesterday” at the top of Today.
- **Filling in yesterday** — tap “Yesterday” at the top of Today. A purple band says you are on yesterday. Every tap now works on yesterday: tick, parts, swipe, note. When the last open habit is done or skipped, you are back on today by itself. Tap “Back to today” to leave sooner.
- **Week dots** — the M to S dots show this week, Monday first. Filled dots are completed days, dimmed dots are days the habit isn't scheduled. Each dot is also a shortcut: tap one and the habit's calendar opens on that day, briefly flashing it.
- **Swipe to act** — on iPhone and iPad swipe a card to the right to mark the habit done for today (for fasting: it stops a running fast, or opens the record-hours sheet when none is running), or swipe left to excuse today as a skip day. A ring shows when the swipe is far enough to fire: grey not yet, green yes. Every swipe has the usual Undo bar. Days already done or skipped just tell you so.
- **Undo** — starting or ending a fast, marking days, and removing entries can be taken back for a few seconds with the Undo bar at the bottom, so a stray tap never costs you anything.

## Habits with several parts

- **Several parts** — name a habit with vertical bars, like Medit | Brea | Cold, and the app tracks each part on its own. The number of taps on the big circle picks the part: one tap toggles the first part, two quick taps the second, three the third. While you tap, the part you're about to toggle lights up; a moment after your last tap it registers, and a bar confirms it (“Brea done”) with Undo. Two, three or four parts are supported.
- **Colours** — done parts are written in the habit's colour, the others stay grey, and the circle is checked as soon as any part is done — so streaks and week dots count the day as complete. You can also tap a part's word to toggle exactly that one, and swiping the card to the right marks all parts at once.
- **Parts on an earlier day** — press and hold the big circle of a multi-part habit and a small sheet opens for yesterday with one button per part: tick the ones you did and save. The same sheet opens when you tap any day in that habit's calendar; it opens with that day's parts already ticked. Saving with nothing ticked empties the day, and “Mark as skip day instead” excuses it. Every change shows an Undo bar.

## Fasting (start and stop habits)

- **Start and stop** — the same button does both: tap it in the evening to start the fast, and tap it when you eat again. While fasting, the card shows the live elapsed time; after stopping, it counts the eating window and shows when it closes — “6:22 eating, until 19:01” means 19:01 is the moment to start the next fast to keep a steady rhythm (the window is 24 h minus your goal). Once that time passes it says “time to fast”. A fast counts for the day it ends on.
- **Goal and ring** — set a fasting goal when editing the habit, and if you like a different goal for certain weekdays (the goal belongs to the day a fast ends on, so Friday's number is for the fast you start Thursday evening; empty fields use the main goal). A ring fills around the button like a traffic light — red for the first third of the goal, yellow for the middle third, green for the home stretch — while the card counts down how long is left and shows the clock time at which you'll hit the goal (“2:30 left, goal 11:30”). Everything turns green when you reach it.
- **Still fasting?** — a fast running past 24 hours turns amber and asks “still fasting?” — tap the timer to fix a forgotten stop.
- **Editing a fast** — forgot to press start or stop on time? While fasting, tap the running timer number to correct the start time. All fasts can also be edited from the detail page's list: start, end, or delete. Nothing changes until you save.
- **The tap areas** — faint dashed lines on the fasting card mark its separate touch zones, with a tiny word under each: start (or stop) under the round button, stats under the middle, which opens the habit's details, and edit under the timer number on the right. Between fasts, edit opens your most recent fast.
- **Fasting stages** — the detail page shows the commonly cited phases on a coloured track: Digestion (0–4 h), Settling in (4–12 h), Fat burning (12–16 h) and Deep fast (16 h+). While a fast runs, a marker sits at your elapsed time and a line names the stage (“Now: Fat burning”). A popular approximation, not medical advice.
- **Fasting calendar and chart** — each day shows the fasted hours in a circle: green when the goal was met, grey when short, red with a live count for today's fast, dashed with a dash for skip days. A line under the calendar explains the circles. The detail page also charts recent fasts as bars against the dashed goal line; tap a bar to edit that fast.
- **Old history** — switching from another fasting app? Settings, Import fasting history accepts pasted rows (day + hours, or start + end times, or this app's own CSV), previews what it found, and adds them as fasts — days that already have a fast are left untouched, and the import can be undone.

## Siri, Shortcuts and the icon menu

- **Which habit** — all of these act on your first fasting habit (the first start and stop habit in the list that is not archived).
- **Press and hold the icon** — on iPhone and iPad the Home Screen menu shows up to four entries, in this order: fasting, Next, Fill in Yesterday, Add Habit, Last Week. iOS shows only four, so with a fasting habit Add Habit is left out (use + Add in the app). It is renewed after every change and when you leave the app.
- **Start Fasting / Stop Fasting** — only if you have a fasting habit. A small moon means Start Fasting; a fork and knife means Stop Fasting, with the line “Since 20:13”. A tap changes the fast at once.
- **Next: a habit** — a check mark. The name is the first habit still open today, and the line under it says how many are open (“3 still open today”, or “The last one open today”). A tap opens that habit's page. Fasts that are running are skipped.
- **When all is done** — the entry reads “Today” with “All done today” and opens Today. With no habits at all, it is not shown.
- **Fill in Yesterday** — a small arrow that turns back, with “Tick off what you missed”. A tap opens Today in Yesterday mode, with the purple band. It is always in the menu; when nothing is open, the band simply shows nothing open.
- **Add Habit** — a plus. It opens the new-habit form. Nothing is made until you tap Save.
- **Last Week** — a light bulb. It opens the Last week page.
- **What acts at once** — only the two fasting entries. The others just open a page.
- **Opened from Walk Through** — the links amstracking://today and amstracking://yesterday open Tracking on Today, or on Today in Yesterday mode.
- **Back to Walk Through** — for 10 minutes after such a link, a small button at the top of Today (iPhone and iPad) takes you back.
- **What the button does** — a tap opens Walk Through, which ticks its waiting step, and the button goes away.
- **Goes back by itself** — tick the last open habit and the button counts down from 3, then Walk Through opens; Stay stops it.
- **Walk Through sees your count** — its Habits tile and Tracking step show e.g. “4 of 6” and what is still open; all done ticks its step.
- **Siri** — nothing to set up. Say “Hey Siri, start fasting in Tracking” or “stop fasting in Tracking” (“start a fast in Tracking” and “end my fast in Tracking” work too). Siri changes your data directly and answers out loud without opening the app, for example “Fast started at 20:13. Goal 16 h, until 12:13.” or “Fast ended after 16 h 5 min. Goal of 16 h met.” Start while a fast runs: “You are already fasting, since 20:13.” Stop with none running: “No fast is running.”
- **Shortcuts and Spotlight** — Start Fasting and Stop Fasting appear by themselves in the Shortcuts app under Tracking — put them in your own shortcuts, on the Action button, or find them in Spotlight. To say only “Hey Siri, start fasting”, add the Tracking action in Shortcuts and name the shortcut “Start Fasting” (the same for Stop Fasting).
- **On the Mac** — Siri and Shortcuts work too, with the same two actions.
- **Open the app once** — if Siri says “Open Tracking once, then try again”, open the app one time after installing, and it will work from then on.

## Calendar, notes and the past

- **Details** — tap anywhere else on a card for the habit's page: the year-by-year pixel grid, current and longest streak, and completion %. Small letters mark where each month begins, and tapping any pixel shows that day's date, status and note. Timer habits also list recent fasts with average and longest duration.
- **Fixing the past** — in a habit's page the month calendar is editable. For daily and weekly habits, tapping a day cycles it: done, then skip day, then empty. (For a habit with several parts it opens the part sheet.) A skip day (hollow with a dashed outline) is excused — it neither breaks nor extends a streak and leaves the completion count. For fasting, tapping an empty day opens a small sheet to pick or type the hours (or mark a skip day); tapping a day with a recorded fast opens it in the editor.
- **Moving through months** — use the arrows to move through months — up to a year ahead, so a planned vacation is visible; future days are locked except vacation-marked skip days, which a tap un-marks. Once you've wandered off the current month, a target button in the calendar header jumps straight back to today.
- **Vacations and sick weeks** — under the month calendar, “Skip several days” marks a whole date range as skip days at once: pick the first and last day (future dates included, up to 92 days), and tick “Apply to all habits” when the whole life pauses. Days already done stay done, and Undo takes back exactly the days the range added.
- **Day notes** — tap the pencil in the calendar header to enter note mode, then tap any day to write a short note. Days with notes get a mark, and the month's notes are listed under the calendar. When today has a note, a small dot in the habit's colour appears next to the name on its card — tap the dot to read it.
- **Year poster** — the share button next to a year heading turns that year into a poster picture: the habit's icon and name, all 365 days as a month-by-month pixel grid in the habit's colour, and the year's headline stats. It opens the system share sheet, so it can go to Messages, Photos or anywhere else.

## Last week and Last month

- **Two permanent buttons** — Last week and Last month sit under your habits on Today (and in the sidebar on iPad and Mac); neither can be dismissed or lost. They are pure summary — nothing about your data changes.
- **Last week** — opens the week that ended, dated to that week. It starts with a chart of how many habits you completed on each day, Monday first, naming the day that carried the most. Then the week drawn — the headline count of habits on target, and one row per habit with its figure, its streak change, and its seven days as coloured squares: solid done, plain missed, dashed excused, dim not asked for. Tap a row to open that habit.
- **The written summary** — paragraphs on what happened, whether that was any good measured against your recent normal, what the last eight weeks show underneath it and what to do next week, and one habit idea. Send this summary as text hands the words to the share sheet; Send the week as a picture hands over the drawn report.
- **How it went, and what to try** — cards in each habit's colour, tappable through to that habit, then Something new? with three habit ideas. Last week says whether the week was good against your normal; What to try next week ignores any single week and reads eight of them for a pattern.
- **Last month** — the same idea for the month: a chart of the ticks in each week of it, then each habit's figure and its change on the month before.
- **How the notes are worked out** — there is no intelligence behind them and nothing is sent anywhere: the app does arithmetic on what is already on your devices and picks the sentences that fit. Every note names the figure it came from, and thresholds are set high on purpose: most notes need several weeks before they speak. It never calls a weekly target's rest days a slip, and never tells the same story twice about one habit.
- **Habit suggestions** — three at a time, rotating each week; anything close to something you already track is left out. Add this habit opens the new-habit sheet with the name, icon and target filled in — nothing is created until you press Save.
- **Sending the report** — Settings, Send last week's report opens the Last week page. There, Send the week as a picture hands the drawn report to the share sheet on iPhone and iPad; on the Mac it saves as a PNG.

## Stats, milestones and aspirations

- **Stats** — an overview of all habits: current and best streak, this month vs last month, and the last 30 days as a pixel strip per habit. When your current streak comes within 3 days (1 week for weekly habits) of your best, the card adds a line like “2 days to your record”. A fasting habit with at least five recorded fasts also gets a rhythm card: usual start time, strongest weekday, average fast, and a Mon–Sun chart of average hours per weekday.
- **Achievements** — at the top of Stats: earned streak milestones per habit, your longest fast, best streak, and total days tracked.
- **Milestones** — hitting a round streak (7, 14, 30, 50, 100 … days, or 4, 10, 26, 52 weeks) or setting a personal-best fast earns a short celebration. Each milestone fires once.
- **Aspirations** — one sentence about who you are becoming, such as “Strong and durable into my seventies”. No date and no number — the habits carry those — and no colour of its own, because colour means which habit. Habits are attached from either side: the aspiration's sheet asks Which habits serve it?, and editing a habit gains a Serves row once an aspiration exists. A habit attached to nothing works exactly as it always has.
- **Answered every week** — each aspiration is answered weekly: how many of its habits ran, on its own screen and in Last week. One silent for three weeks is asked about — “Is it still true?” The app mentions once, and not again for a month, that an aspiration has no habits or some habits serve nothing.
- **Starting one** — the sheet offers four sentences to start from; whichever you pick is yours to rewrite. Archiving an aspiration never touches its habits — they become unattached — and Undo puts it back.

## Adding, editing, reordering

- **Adding and editing** — ＋ creates a habit with a name, icon, colour and type; the icon picker offers hand-drawn icons and a search field that understands English and German words (try “kaffee” or “sleep”). A live preview at the top shows the card exactly as it will look on Today. The pencil on a habit's page edits it. On the Mac, ⌘N starts a new habit and right-click on a card offers Edit.
- **Changing a habit's type later** — edit it and pick Daily check or Weekly target. Every day you have ticked stays as it is — both kinds record one mark per day and only read it differently. Going to a weekly target starts at the number of scheduled days; the streak then counts weeks that reached it. Start / Stop stays fixed: it keeps start and end times, which the other two have nowhere to put.
- **Drag to reorder** — press and hold a card (not the round button) until it lifts, then drag it onto another card; a blue outline shows where it lands. The new order is saved at once, with Undo, and reaches your other devices. Settings, Reorder habits has drag handles for precise moves. The press-and-hold shortcuts on the round button itself are untouched.
- **Layout and theme** — Settings, Layout switches between the list view and a two-column grid; Theme picks auto (follow the system), always light, or always dark.
- **Archiving** — done with a habit but want to keep its history? Archive it from its page: it disappears from Today but keeps everything, and can be restored any time from Settings, Archived habits. Deleting, by contrast, is for good.

## iCloud, safety copies and backups

- **One file in iCloud Drive** — all your habits live in one file in iCloud Drive, and every device reads and writes it. Changes are merged habit by habit: if two devices changed different habits, both changes stay; if both changed the same habit, the newest change wins. A habit you remove on one device is removed on the others too. The order of your habits is shared too. Turn on iCloud Drive for Tracking on every device; Settings shows where the data lives and whether it is in step.
- **Safety copies** — a safety copy is made by itself every day and the last 30 are kept. Each copy is read back and checked before it counts. A file the app cannot read is never written over: it is parked in the safety copies first. Because of this there is no “back up” reminder any more.
- **Export and Import backup** — Settings, Export backup (JSON) shares a file with everything; Import backup restores it, after asking before anything is replaced. The file has the same shape as the web app's, so a backup from the Safari web app imports here.
- **Moving in from the web app** — in the Safari web app: Settings, Export backup (JSON). Here: Settings, Import backup. If you had already imported into the TestFlight app 1.51, 2.0 takes those habits over by itself on its first start.
- **CSV for Excel** — “Export CSV for Excel” shares two spreadsheet-ready files (semicolon-separated, decimal commas): one row per logged day with status and note, and one row per fast with start, end and duration.
- **Updates** — new versions arrive through TestFlight; there is no Update button in the app. The version you are on is written in Settings.

## Reminder and icon number

- **Daily reminder** — Settings, Daily reminder: pick the time, allow notifications, done. The device plans a notification for the next 30 days at that hour, naming what is still open: “2 still open: Intermittent Fasting, Reading”. No server is involved. It is planned again whenever you open the app or tick something; when everything scheduled for today is done, no reminder comes. If the app is not opened for 30 days the reminders stop until you open it again.
- **Morning check** — Settings, Morning check: switch it on, pick the time (08:00 to begin with), allow notifications. At that time you get a note only when yesterday still has something open, for example “Yesterday 2 still open: Reading, Workout”. Nothing comes when yesterday was complete. A tap on the note opens yesterday, ready to fill in. It is planned for the next 30 days, again whenever you open the app or tick something. It works on the Mac too.
- **Per device** — the reminder and the icon number are set on each device on its own — a phone may remind you at 20:00 and the Mac not at all.
- **Icon number** — the app icon can show how many scheduled habits are still open today. It is off until you switch it on in Settings. It needs your yes to notifications, the same permission as the reminder. On the Mac the number is on the Dock icon.
