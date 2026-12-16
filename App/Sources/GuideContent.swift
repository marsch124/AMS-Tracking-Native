import SwiftUI

/*
 * 2.6: the words of How it works — one part per screen: a title, one picture (by day and by night, from
 * tools/guide-pictures.py, invented sample data only) and a few one-sentence lines. A line with a number explains the
 * circle with that number, placed in points of the picture (GuideMark). Every detail that is not here is in
 * docs/spec/04-guide-details.md. Change a screen → retake its picture (tools/guide-pictures.py) and move its circles.
 */
enum GuideHue {
    static let today = Ink.accent
    static let habits = Ink.green
    static let fasting = Color(hex: "#ee8b2c")
    static let yesterday = Ink.yesterday
    static let page = Color(hex: "#3b70f0")
    static let look = Color(hex: "#e0447c")
    static let review = Color(hex: "#c9a227")
    static let settings = Color.dynamic(light: "#56627a", dark: "#9aa6bd")
}

enum GuideContent {
    static let sections: [GuideSection] = [
        GuideSection(id: "devices", title: "iPhone, iPad and Mac", hue: GuideHue.today, lines: [
            .plain("Tracking runs on iPhone, iPad and Mac, and iCloud Drive keeps them in step."),
            .plain("On the iPhone, Today is the home screen; a habit's page and Stats slide in from the right."),
            .plain("On the iPad and the Mac three columns stand side by side: the sidebar, the part you picked, and the habit you tapped."),
            .plain("The app follows the device's text size, icons and buttons included."),
            .plain("On the Mac, Escape is Cancel and ⌘N starts a new habit."),
        ]),
        GuideSection(id: "today", title: "Today", hue: GuideHue.today, picture: "today",
                     marks: [GuideMark(1, 194, 28), GuideMark(2, 57, 278), GuideMark(3, 305, 183), GuideMark(4, 255, 210),
                             GuideMark(5, 160, 534), GuideMark(6, 75, 738)], lines: [
            .n(1, "“Yesterday · 1 open” says how much of yesterday is still open; tap it to fill in yesterday."),
            .n(2, "Tap the big circle to tick a habit for today; tap again to undo."),
            .n(3, "The flame and number are your streak: days (or weeks) in a row."),
            .n(4, "The dots are this week, Monday first; tap one to open that day in the calendar."),
            .n(5, "Last week and Last month look back; they are always there."),
            .n(6, "Stats, Add and Settings float at the bottom, each with its word."),
            .plain("Tap anywhere else on a card to open the habit's page."),
        ]),
        GuideSection(id: "cards", title: "Weekly targets, notes, swipes", hue: GuideHue.habits, picture: "cards",
                     marks: [GuideMark(1, 282, 52), GuideMark(2, 240, 121)], lines: [
            .n(1, "A weekly habit counts ticks against its target, like 1/3 this week, and turns green when it is reached."),
            .n(2, "A small dot next to a name means today has a note; tap it to read it."),
            .plain("Press and hold the circle to mark yesterday done."),
            .plain("Swipe a card right for done today, left for a skip day; a ring turns green when it is far enough."),
            .plain("Every tick, swipe and skip has an Undo bar for a few seconds."),
            .plain("On the Mac, right-click a card for Done today, Skip today and Yesterday done."),
        ]),
        GuideSection(id: "parts", title: "Habits with several parts", hue: GuideHue.habits, picture: "parts",
                     marks: [GuideMark(1, 293, 35), GuideMark(2, 90, 18)], lines: [
            .plain("Name a habit with bars, like Medit | Brea | Cold, and each part is tracked on its own."),
            .n(1, "Done parts are written in the habit's colour; tap a word to toggle just that part."),
            .n(2, "One tap on the circle toggles the first part, two quick taps the second, three the third."),
            .plain("Any part done counts the day as done."),
            .plain("Press and hold the circle to tick yesterday's parts."),
        ]),
        GuideSection(id: "fasting", title: "Fasting", hue: GuideHue.fasting, picture: "fasting",
                     marks: [GuideMark(1, 22, 86), GuideMark(2, 160, 86), GuideMark(3, 322, 86)], lines: [
            .n(1, "The round button starts a fast and stops it; its ring goes red, yellow, then green towards the goal."),
            .n(2, "The middle opens the habit's page with stages and stats."),
            .n(3, "Tap the running time (edit) to fix when the fast started."),
            .plain("After a fast, the card counts the eating window and says when the next fast should start."),
            .plain("Past 24 hours the card turns amber and asks “still fasting?”."),
            .plain("A fast counts for the day it ends on."),
        ]),
        GuideSection(id: "fastpage", title: "A fasting habit's page", hue: GuideHue.fasting, picture: "fastpage",
                     marks: [GuideMark(1, 74, 178), GuideMark(2, 178, 178), GuideMark(3, 368, 393), GuideMark(4, 235, 542)], lines: [
            .n(1, "Green: that day's goal was met; the number is the hours fasted."),
            .n(2, "Red with a live count: today's fast is still running."),
            .n(3, "The key under the calendar: grey fell short, dashed is a skip day."),
            .n(4, "Fasting stages show where you are now; a popular approximation, not medical advice."),
            .plain("Tap an empty day to record a forgotten fast; tap a fast to edit it."),
            .plain("Further down, the last 30 fasts stand as bars against the goal; tap a bar to edit that fast."),
        ]),
        GuideSection(id: "yesterday", title: "Filling in yesterday", hue: GuideHue.yesterday, picture: "yesterday",
                     marks: [GuideMark(1, 190, 30), GuideMark(2, 310, 66), GuideMark(3, 90, 362)], lines: [
            .n(1, "The purple band says you are filling in yesterday, and how much is still open."),
            .n(2, "Back to today leaves early."),
            .n(3, "Every tap, part, swipe and note now works on yesterday; a purple outline marks the cards."),
            .plain("When yesterday's last open habit is done or skipped, you are back on today by itself."),
            .plain("Morning check and the icon menu's Fill in Yesterday open this too."),
            .plain("Days filled in afterwards never celebrate."),
        ]),
        GuideSection(id: "habitpage", title: "A habit's page", hue: GuideHue.page, picture: "habitpage",
                     marks: [GuideMark(1, 300, 24), GuideMark(2, 252, 153), GuideMark(3, 178, 272), GuideMark(4, 300, 489),
                             GuideMark(5, 330, 528)], lines: [
            .n(1, "Edit changes the name, icon, colour, type and days."),
            .n(2, "Note turns on note mode: tap a day to write a short note."),
            .n(3, "Tap a day to cycle it: done, skip day, empty."),
            .n(4, "The month's notes are listed under the calendar."),
            .n(5, "Skip several days marks a holiday or a sick week at once."),
            .plain("The arrows move through the months, up to a year ahead."),
        ]),
        GuideSection(id: "year", title: "The year in squares", hue: GuideHue.page, picture: "year",
                     marks: [GuideMark(1, 270, 34), GuideMark(2, 200, 200), GuideMark(3, 250, 438)], lines: [
            .n(1, "Poster turns the year into a picture to share."),
            .n(2, "One square a day: solid done, pale not done, dashed skip day, faint still to come; tap one for its date and note."),
            .n(3, "Current streak, longest streak and how often you did it."),
            .plain("Archive habit hides it from Today and keeps its history; Delete habit removes it for good."),
        ]),
        GuideSection(id: "add", title: "Adding a habit", hue: GuideHue.look, picture: "add",
                     marks: [GuideMark(1, 372, 95), GuideMark(2, 365, 211), GuideMark(3, 365, 313), GuideMark(4, 205, 447)], lines: [
            .n(1, "The preview shows the card exactly as it will look on Today."),
            .n(2, "A name with bars, like Morning | Evening, makes parts."),
            .n(3, "Search icons in English or German, for example “kaffee” or “sleep”."),
            .n(4, "Nothing is made until you tap Save; Cancel leaves everything as it was."),
            .plain("Further down: colour, type (daily, weekly target or start / stop), days and goal."),
            .plain("Changing the type later keeps every ticked day."),
        ]),
        GuideSection(id: "stats", title: "Stats", hue: GuideHue.review, picture: "stats",
                     marks: [GuideMark(1, 330, 132), GuideMark(2, 300, 309), GuideMark(3, 200, 382)], lines: [
            .n(1, "Last week, Last month and Aspirations open from the top."),
            .n(2, "Each habit: streak, best, this month and last month."),
            .n(3, "The dots are the last 30 days."),
            .plain("Close to your record, a card says so, like “2 days to your record”."),
            .plain("Round streaks (7, 14, 30 … days) and a best fast earn a short celebration, once each."),
            .plain("A fasting habit with five fasts or more gets a rhythm card."),
        ]),
        GuideSection(id: "lastweek", title: "Last week and Last month", hue: GuideHue.review, picture: "lastweek",
                     marks: [GuideMark(1, 290, 130), GuideMark(2, 240, 389), GuideMark(3, 330, 510)], lines: [
            .n(1, "How many habits you ticked each day, Monday first."),
            .n(2, "How many habits reached their target."),
            .n(3, "Each habit's week: solid done, plain missed, dashed excused, dim not asked; tap a row to open it."),
            .plain("Further down: the week in words, what to try next week, and three habit ideas."),
            .plain("Send the summary as text, or the week as a picture."),
            .plain("Last month does the same for the month; nothing is sent anywhere, it is arithmetic on your devices."),
        ]),
        GuideSection(id: "aspirations", title: "Aspirations", hue: GuideHue.look, picture: "aspirations",
                     marks: [GuideMark(1, 372, 130), GuideMark(2, 240, 178), GuideMark(3, 262, 237), GuideMark(4, 220, 395)], lines: [
            .n(1, "One sentence about who you are becoming, and how many of its habits ran last week."),
            .n(2, "The habits that serve it; attach them here, or with Serves when you edit a habit."),
            .n(3, "A habit attached to nothing works exactly as before."),
            .n(4, "Add an aspiration offers four sentences to start from."),
            .plain("One that stays silent for three weeks is asked about: “Is it still true?”"),
        ]),
        GuideSection(id: "settings", title: "Settings: your data and this device", hue: GuideHue.settings, picture: "settings",
                     marks: [GuideMark(1, 360, 93), GuideMark(2, 200, 263), GuideMark(3, 245, 360), GuideMark(4, 185, 589),
                             GuideMark(5, 190, 661), GuideMark(6, 305, 746)], lines: [
            .n(1, "Your habits live in one file in iCloud Drive; every device reads and writes it."),
            .n(2, "A safety copy is made each day, and the last 30 are kept."),
            .n(3, "Export backup shares everything as one file; Import backup restores it after asking."),
            .n(4, "Daily reminder names what is still open; nothing comes when all is done."),
            .n(5, "Morning check nudges you when yesterday still has something open."),
            .n(6, "The number on the app icon counts the habits still open today."),
            .plain("Reminder, morning check and icon number are set on each device on its own."),
        ]),
        GuideSection(id: "look", title: "Settings: habits and look", hue: GuideHue.settings, picture: "look",
                     marks: [GuideMark(1, 185, 50), GuideMark(2, 130, 93), GuideMark(3, 130, 136), GuideMark(4, 230, 179),
                             GuideMark(5, 262, 222), GuideMark(6, 275, 366)], lines: [
            .n(1, "Reorder habits has drag handles; on Today you can also hold a card and drag it."),
            .n(2, "Layout: a list or a two-column grid."),
            .n(3, "Theme: follow the device, always light or always dark."),
            .n(4, "Archived habits brings a habit back with its whole history."),
            .n(5, "Send last week's report opens Last week, ready to send."),
            .n(6, "The version you are on; new versions come through TestFlight."),
        ]),
        GuideSection(id: "moving", title: "Moving in and spreadsheets", hue: GuideHue.settings, lines: [
            .plain("A backup from the Safari web app imports here with Import backup, and the other way round."),
            .plain("Import fasting history takes pasted rows from another fasting app and leaves days that already have a fast."),
            .plain("Export CSV for Excel shares one file of days and one of fasts."),
        ]),
        GuideSection(id: "siri", title: "Siri, Shortcuts and the icon menu", hue: GuideHue.fasting, lines: [
            .plain("Say “Hey Siri, start fasting in Tracking” or “stop fasting in Tracking”; nothing to set up."),
            .plain("Start Fasting and Stop Fasting are in the Shortcuts app and Spotlight, on the Mac too."),
            .plain("Press and hold the app icon: Start or Stop Fasting, Next habit, Fill in Yesterday, Add Habit, Last Week."),
            .plain("iOS shows four entries, so with a fasting habit Add Habit is left out."),
            .plain("Only the two fasting entries change something at once; the others open a page."),
        ]),
        GuideSection(id: "walk", title: "With AMS Walk Through", hue: GuideHue.today, picture: "walk",
                     marks: [GuideMark(1, 232, 29)], lines: [
            .plain("Walk Through can open Tracking on Today or on yesterday."),
            .n(1, "For 10 minutes after, Back to Walk Through takes you back, and Walk Through ticks its step."),
            .plain("Tick the last open habit and it counts down 3, 2, 1 and goes back by itself; Stay stops it."),
            .plain("Walk Through's Habits tile shows your count, like “4 of 6” (iPhone and iPad)."),
        ]),
        GuideSection(id: "complaints", title: "No complaining, from AMS Stop Complaining", hue: GuideHue.habits, lines: [
            .plain("Settings › From other apps › Add the No complaining habit makes the habit once."),
            .plain("Each time Tracking opens, it reads Stop Complaining's count and ticks every complaint-free day it has not ticked yet."),
            .plain("A day counts once it is over, so yesterday is ticked the next morning, never today."),
            .plain("On Today its card shows “Stop Complaining: 7/21” under the streak: Stop Complaining's own count towards 21 days."),
            .plain("A complaint never unticks a day, and a day you untick by hand stays unticked."),
            .plain("If the count cannot be read, Settings and the habit's page say why, in amber."),
        ]),
    ]
}
