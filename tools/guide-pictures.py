#!/usr/bin/env python3
"""Makes the pictures of Settings > How it works (2.6).

Every picture is the real iPhone screen with the INVENTED sample data (-uiTesting -sample, App/Sources/SampleData.swift)
and the app's DEBUG picture switches (App/Sources/PictureArgs.swift) - never real data. Each look is a fresh start of the
app, by day and then by night; each is cut to the part the guide shows and saved as
App/Resources/Guide/guide-<name>-day.jpg / -night.jpg at 2 pixels a point (GuideImages.pixelsPerPoint).

    1. Use only YOUR OWN simulator (other conversations use theirs), booted, with a Debug build installed:
         xcrun simctl install <id> "<build>/AMS Tracking.app"
    2. python3 tools/guide-pictures.py shoot <simulator id> <raw folder> [raw name ...]
    3. python3 tools/guide-pictures.py cut <raw folder> [name ...]
    4. python3 tools/guide-pictures.py sheet <raw folder> <out.png>   (all cut pictures with their circles, to look at)
Look at every picture before you ship it; when a screen changed, move its circles (GuideMark in GuideContent.swift) too.
"""
import os, re, subprocess, sys, time
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..")
OUT = os.path.join(ROOT, "App", "Resources", "Guide")
BUNDLE = "io.github.marsch124.amstracking"
PPP = 2
WIDTH = 402          # an iPhone 17 screen is 402 x 874 points
NOW = "2026-12-09T20:30"   # a Wednesday evening, so the sample week has days behind and ahead
WAIT = float(os.environ.get("GUIDE_WAIT", "9"))

# raw name: the launch switches (on top of -uiTesting -sample -now NOW).
RAW = {
    "today":      "",
    "today2":     "-scrollDown 420",
    "yesterday":  "-yesterday",
    "walk":       "-walkBack",
    "read":       "-habit h_read",
    "read2":      "-habit h_read -scrollDown 560",
    "fast":       "-habit h_fast",
    "fast2":      "-habit h_fast -scrollDown 600",
    "stats":      "-section stats",
    "lastweek":   "-section lastWeek",
    "lastweek2":  "-section lastWeek -scrollDown 700",
    "lastmonth":  "-section lastMonth",
    "asp":        "-section aspirations",
    "add":        "-sheet add",
    "settings":   "-sheet settings",
    "settings2":  "-sheet settings -scrollDown 650",
    # To look at the guide itself (not cut): the page, further down, a part bigger, the signs.
    "guide":      "-guidePage",
    "guide2":     "-guidePage -scrollDown 1500",
    "viewer":     "-guidePage -guideViewer fastpage",
    "signs":      "-guidePage -signsOpen -scrollDown 99999",
}

# name: (raw name, cut-out in points of the whole screen: left, top, right, bottom).
CUTS = {
    "today":     ("today", (0, 60, 402, 874)),
    "cards":     ("today", (0, 295, 402, 470)),
    "parts":     ("today", (0, 205, 402, 295)),
    "fasting":   ("today", (0, 105, 402, 205)),
    "fastpage":  ("fast", (0, 250, 402, 874)),
    "yesterday": ("yesterday", (0, 60, 402, 600)),
    "walk":      ("walk", (0, 60, 402, 160)),
    "habitpage": ("read", (0, 60, 402, 620)),
    "year":      ("read2", (0, 170, 402, 700)),
    "add":       ("add", (0, 60, 402, 540)),
    "stats":     ("stats", (0, 100, 402, 874)),
    "lastweek":  ("lastweek", (0, 100, 402, 874)),
    "aspirations": ("asp", (0, 100, 402, 540)),
    "settings":  ("settings", (0, 80, 402, 874)),
    "look":      ("settings2", (0, 425, 402, 820)),
}


def shoot(udid, raw, names):
    os.makedirs(raw, exist_ok=True)
    subprocess.run(["xcrun", "simctl", "status_bar", udid, "override", "--time", "20:30", "--batteryState", "charged",
                    "--batteryLevel", "100", "--cellularBars", "4", "--wifiBars", "3"], stderr=subprocess.DEVNULL)
    for look, tag in (("light", "day"), ("dark", "night")):
        subprocess.run(["xcrun", "simctl", "ui", udid, "appearance", look], check=True)
        time.sleep(3)
        for name in names or RAW:
            subprocess.run(["xcrun", "simctl", "terminate", udid, BUNDLE], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            time.sleep(1)
            subprocess.run(["xcrun", "simctl", "launch", udid, BUNDLE, "-uiTesting", "-sample", "-now", NOW]
                           + RAW[name].split() + [f"-{look}"]
                           # "Back to Walk Through" only on its own picture: an old link time would show it everywhere.
                           + ([] if name == "walk" else ["-walk.linkOpenedAt", "<date>2000-01-01T00:00:00Z</date>"]),
                           check=True, stdout=subprocess.DEVNULL)
            time.sleep(WAIT)
            subprocess.run(["xcrun", "simctl", "io", udid, "screenshot", "--type=png", os.path.join(raw, f"{name}-{tag}.png")],
                           check=True, stderr=subprocess.DEVNULL)
            print(name, tag, flush=True)
    subprocess.run(["xcrun", "simctl", "terminate", udid, BUNDLE], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def cut(raw, names):
    os.makedirs(OUT, exist_ok=True)
    for name in names or CUTS:
        src, box = CUTS[name]
        for tag in ("day", "night"):
            image = Image.open(os.path.join(raw, f"{src}-{tag}.png")).convert("RGB")
            scale = image.width / WIDTH
            image = image.crop(tuple(round(scale * v) for v in box))
            image = image.resize((round(image.width * PPP / scale), round(image.height * PPP / scale)), Image.LANCZOS)
            path = os.path.join(OUT, f"guide-{name}-{tag}.jpg")
            image.save(path, quality=80, optimize=True, progressive=True)
            print(f"{os.path.basename(path)}  {image.width // PPP} x {image.height // PPP} points  {os.path.getsize(path) // 1024} KB")


def marks():
    """The circles of each picture, read from App/Sources/GuideContent.swift: {picture: [(n, x, y)]}."""
    text = open(os.path.join(ROOT, "App", "Sources", "GuideContent.swift")).read()
    found = {}
    for m in re.finditer(r'picture: "(\w+)",\s*marks: \[(.*?)\]', text, re.S):
        found[m.group(1)] = [tuple(int(float(v)) for v in g) for g in re.findall(r"GuideMark\((\d+), ([\d.]+), ([\d.]+)\)", m.group(2))]
    return found


def sheet(raw, out):
    """All cut pictures, day beside night, at 1 px a point with their circles and a 50-point grid, to look at."""
    found = marks()
    tiles = []
    for name in CUTS:
        pair = []
        for tag in ("day", "night"):
            im = Image.open(os.path.join(OUT, f"guide-{name}-{tag}.jpg")).convert("RGB")
            im = im.resize((im.width // PPP, im.height // PPP))
            d = ImageDraw.Draw(im)
            for x in range(0, im.width, 50):
                d.line([(x, 0), (x, im.height)], fill=(255, 0, 255), width=1) if tag == "day" else None
            for y in range(0, im.height, 50):
                d.line([(0, y), (im.width, y)], fill=(255, 0, 255), width=1) if tag == "day" else None
            for n, x, y in found.get(name, []):
                d.ellipse([x - 10, y - 10, x + 10, y + 10], fill=(20, 20, 20) if tag == "day" else (255, 255, 255))
                d.text((x - 4, y - 7), str(n), fill=(255, 255, 255) if tag == "day" else (0, 0, 0))
            d.text((4, 2), name, fill=(255, 0, 0))
            pair.append(im)
        tiles.append(pair)
    w = 2 * WIDTH + 30
    h = sum(max(a.height, b.height) + 20 for a, b in tiles)
    canvas = Image.new("RGB", (w, h), (128, 128, 128))
    y = 0
    for a, b in tiles:
        canvas.paste(a, (0, y)); canvas.paste(b, (WIDTH + 30, y))
        y += max(a.height, b.height) + 20
    canvas.save(out)
    print(out, canvas.size)


if __name__ == "__main__":
    if len(sys.argv) >= 4 and sys.argv[1] == "shoot":
        shoot(sys.argv[2], sys.argv[3], sys.argv[4:])
    elif len(sys.argv) >= 3 and sys.argv[1] == "cut":
        cut(sys.argv[2], sys.argv[3:])
    elif len(sys.argv) == 4 and sys.argv[1] == "sheet":
        sheet(sys.argv[2], sys.argv[3])
    else:
        print(__doc__)
