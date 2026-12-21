#!/usr/bin/env python3
"""Draw the store's controls cheat sheet (hero image, 1440 x 720 px).

Usage: python3 make_cheat_sheet.py [output.png]
Needs Pillow and the Inter fonts (SIL Open Font License). Set INTER_DIR to
the folder holding Inter-*.otf when it is not /usr/share/fonts/opentype/inter.

Keep the text in line with the controls on master (UrbanFootballActivityDelegate):
the app never uses a BACK or DOWN hold.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

W, H = 1440, 720
SCALE = 2  # drawn at twice the size, then reduced, for smooth edges
INTER_DIR = os.environ.get("INTER_DIR", "/usr/share/fonts/opentype/inter")

WHITE = (255, 255, 255)
TEXT = (232, 242, 236)
MUTED = (160, 196, 176)
CARD = (0, 0, 0, 120)
BEZEL = (38, 42, 46)
BEZEL_EDGE = (120, 128, 134)
SCREEN = (10, 12, 14)
BUTTON = {"START": (222, 64, 52), "UP": (48, 126, 220), "DOWN": (48, 126, 220), "BACK": (245, 182, 52)}
CHIP_TEXT = {"BACK": (30, 26, 10)}


def font(weight, size):
    return ImageFont.truetype(os.path.join(INTER_DIR, f"Inter-{weight}.otf"), size * SCALE)


def s(v):
    return int(round(v * SCALE))


def background():
    img = Image.new("RGB", (s(W), s(H)))
    px = img.load()
    top, bottom = (16, 72, 44), (5, 30, 20)
    cx, cy = s(W) * 0.5, s(H) * 0.45
    maxd = math.hypot(s(W) * 0.6, s(H) * 0.7)
    for y in range(s(H)):
        for x in range(0, s(W)):
            t = min(1.0, math.hypot(x - cx, (y - cy) * 1.4) / maxd)
            px[x, y] = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
    return img


def text(draw, xy, value, f, fill=TEXT, anchor="la"):
    draw.text((s(xy[0]), s(xy[1])), value, font=f, fill=fill, anchor=anchor)


def chip(draw, x, y, label):
    f = font("Bold", 26)
    w = draw.textlength(label, font=f) / SCALE + 32
    draw.rounded_rectangle([s(x), s(y), s(x + w), s(y + 42)], radius=s(21), fill=BUTTON[label])
    text(draw, (x + w / 2, y + 21), label, f, fill=CHIP_TEXT.get(label, WHITE), anchor="mm")
    return w


def card(draw, x, y, w, label, lines):
    h = 66 + 34 * len(lines)
    draw.rounded_rectangle([s(x), s(y), s(x + w), s(y + h)], radius=s(16), fill=CARD)
    chip(draw, x + 16, y + 14, label)
    fb, fr = font("SemiBold", 24), font("Regular", 24)
    for i, (head, rest) in enumerate(lines):
        ty = y + 68 + 34 * i
        text(draw, (x + 18, ty), head, fb, fill=WHITE)
        hw = draw.textlength(head + " ", font=fb) / SCALE
        text(draw, (x + 18 + hw, ty), rest, fr)
    return h


def watch(draw, cx, cy, r):
    # Bezel, screen and the five buttons of a fenix-style watch (LIGHT is not used).
    draw.ellipse([s(cx - r - 22), s(cy - r - 22), s(cx + r + 22), s(cy + r + 22)], fill=BEZEL, outline=BEZEL_EDGE, width=s(3))
    draw.ellipse([s(cx - r), s(cy - r), s(cx + r), s(cy + r)], fill=SCREEN)
    buttons = {"LIGHT": 150, "UP": 180, "DOWN": 210, "START": 30, "BACK": -30}
    for name, deg in buttons.items():
        a = math.radians(deg)
        bx, by = cx + (r + 30) * math.cos(a), cy - (r + 30) * math.sin(a)
        col = BUTTON.get(name, (90, 96, 100))
        draw.rounded_rectangle([s(bx - 11), s(by - 11), s(bx + 11), s(by + 11)], radius=s(5), fill=col)
    fs = font("Bold", 64)
    fm = font("Medium", 22)
    text(draw, (cx - 52, cy - 18), "2", fs, fill=WHITE, anchor="mm")
    text(draw, (cx, cy - 18), "–", fs, fill=MUTED, anchor="mm")
    text(draw, (cx + 52, cy - 18), "1", fs, fill=WHITE, anchor="mm")
    text(draw, (cx, cy + 42), "Game 23:41", fm, fill=MUTED, anchor="mm")
    text(draw, (cx, cy + 74), "Goalie 04:12", fm, fill=(245, 180, 60), anchor="mm")
    return buttons


def touch_panel(draw, cx, cy, r):
    draw.ellipse([s(cx - r - 10), s(cy - r - 10), s(cx + r + 10), s(cy + r + 10)], fill=BEZEL, outline=BEZEL_EDGE, width=s(3))
    split = cy + r * 0.4  # bottom ~30 % of the screen height
    draw.pieslice([s(cx - r), s(cy - r), s(cx + r), s(cy + r)], 90, 270, fill=(36, 92, 150))
    draw.pieslice([s(cx - r), s(cy - r), s(cx + r), s(cy + r)], 270, 450, fill=(150, 60, 52))
    # Bottom band: the chord below `split`.
    band = Image.new("L", (s(2 * r), s(2 * r)), 0)
    bd = ImageDraw.Draw(band)
    bd.ellipse([0, 0, s(2 * r) - 1, s(2 * r) - 1], fill=255)
    bd.rectangle([0, 0, s(2 * r), s(split - (cy - r))], fill=0)
    draw._image.paste((170, 120, 30), (s(cx - r), s(cy - r)), band)
    draw.line([(s(cx), s(cy - r)), (s(cx), s(split))], fill=(255, 255, 255), width=s(2))
    dx = math.sqrt(r * r - (split - cy) ** 2)
    draw.line([(s(cx - dx), s(split)), (s(cx + dx), s(split))], fill=(255, 255, 255), width=s(2))
    fb = font("Bold", 30)
    fr = font("SemiBold", 19)
    text(draw, (cx - r * 0.47, cy - 30), "+1", fb, fill=WHITE, anchor="mm")
    text(draw, (cx - r * 0.47, cy + 6), "LEFT", fr, fill=WHITE, anchor="mm")
    text(draw, (cx + r * 0.47, cy - 30), "+1", fb, fill=WHITE, anchor="mm")
    text(draw, (cx + r * 0.47, cy + 6), "RIGHT", fr, fill=WHITE, anchor="mm")
    text(draw, (cx, split + (cy + r - split) * 0.42), "RESET GOALIE", fr, fill=WHITE, anchor="mm")


def main(out):
    base = background().convert("RGBA")
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)

    text(draw, (40, 30), "WATCH CONTROLS", font("ExtraBold", 52), fill=WHITE)
    text(draw, (42, 96), "Urban Football · buttons and touchscreen", font("Medium", 25), fill=MUTED)

    # Buttons: watch in the middle of the left part, one card per button.
    cx, cy, r = 506, 392, 116
    watch(draw, cx, cy, r)
    left_x, right_x = 32, 680
    card(draw, left_x, 244, 300, "UP", [("Press", "+1 left score"), ("Hold", "Score Adjust")])
    card(draw, left_x, 420, 300, "DOWN", [("Press", "+1 right score"), ("Hold", "not used")])
    card(draw, right_x, 150, 300, "START", [("Press", "start / pause"), ("Hold", "stop the clock*")])
    card(draw, right_x, 404, 300, "BACK", [("Press", "reset goalie"), ("Warm-up", "kick off"), ("Hold", "not used")])

    # Touchscreen.
    tx, ty, tr = 1200, 346, 140
    text(draw, (tx, 166), "TOUCHSCREEN", font("Bold", 28), fill=WHITE, anchor="mm")
    touch_panel(draw, tx, ty, tr)
    fr = font("Regular", 24)
    fb = font("SemiBold", 24)
    for i, (head, rest) in enumerate([("Swipe right", "= BACK"), ("Hold screen", "= foul / exclusion")]):
        y = ty + tr + 28 + 34 * i
        hw = draw.textlength(head + " ", font=fb) / SCALE
        total = hw + draw.textlength(rest, font=fr) / SCALE
        text(draw, (tx - total / 2, y), head, fb, fill=WHITE)
        text(draw, (tx - total / 2 + hw, y), rest, fr)

    # Footer: undo and Score Adjust.
    draw.rounded_rectangle([s(32), s(598), s(W - 32), s(H - 20)], radius=s(16), fill=CARD)
    fb, fr = font("Bold", 23), font("Regular", 23)
    rows = [
        [("UNDO", " repeat the same press within 3 s"), ("  •  SCORE ADJUST", " UP side · DOWN −1 · START foul / exclusion · BACK exit")],
        [("*", " match timer on, during a half"), ("  •  Fouls, exclusions:", " enable them in the settings")],
    ]
    for j, row in enumerate(rows):
        x = 54
        for head, rest in row:
            text(draw, (x, 614 + 38 * j), head, fb, fill=WHITE)
            x += draw.textlength(head, font=fb) / SCALE
            text(draw, (x, 614 + 38 * j), rest, fr)
            x += draw.textlength(rest, font=fr) / SCALE

    img = Image.alpha_composite(base, overlay).convert("RGB").resize((W, H), Image.LANCZOS)
    # A 256-colour palette keeps the file small for the store (forum reports a ~150 KB cap).
    img = img.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG)
    img.save(out, optimize=True)
    print(out, os.path.getsize(out), "bytes")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "cheat-sheet-controls-en.png")
