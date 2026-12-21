#!/usr/bin/env python3
"""Put simulator captures into the fenix 7 Pro case for the store (500 x 500 px).

Usage:
  python3 make_watch_shots.py FRAME.png OUT_DIR NAME=CAPTURE.png [NAME=CAPTURE.png ...]

FRAME.png is the simulator's device image (fenix7pro.png, RGBA). Its screen is
found automatically: the transparent, or else black, round area around the
centre of the screen hole. Each capture is scaled to that circle, masked round
and drawn under the case, then the watch is centred on a dark green gradient.
OUT_DIR/watch-NAME.png is written for each NAME. The Connect IQ brand
guidelines ask for 500 x 500 px sRGB store assets.
"""
import math
import os
import sys
from collections import deque

from PIL import Image, ImageDraw

SIZE = 500
MARGIN = 14  # space kept between the watch and the image edge


def find_screen(frame):
    """Return (cx, cy, diameter) of the screen hole of the device image."""
    w, h = frame.size
    px = frame.load()
    # The screen sits in the upper middle of the strap-less image, around the
    # centre of the case: start from the middle and look for the hole there.
    start = (w // 2, h // 2)
    a0 = px[start][3]
    if a0 < 200:
        inside = lambda p: p[3] < 200
    else:
        inside = lambda p: p[3] >= 200 and (p[0] + p[1] + p[2]) < 60
    if not inside(px[start]):
        raise SystemExit("screen not found at the centre of the frame: pass a frame whose screen is transparent or black")
    seen = {start}
    queue = deque([start])
    xs, ys = [], []
    while queue:
        x, y = queue.popleft()
        xs.append(x)
        ys.append(y)
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen and inside(px[nx, ny]):
                seen.add((nx, ny))
                queue.append((nx, ny))
    x0, x1, y0, y1 = min(xs), max(xs), min(ys), max(ys)
    d = min(x1 - x0 + 1, y1 - y0 + 1)
    return (x0 + x1 + 1) / 2, (y0 + y1 + 1) / 2, d


def background():
    img = Image.new("RGB", (SIZE, SIZE))
    px = img.load()
    inner, outer = (18, 78, 48), (5, 30, 20)
    c = SIZE / 2
    maxd = math.hypot(c, c)
    for y in range(SIZE):
        for x in range(SIZE):
            t = min(1.0, math.hypot(x - c, y - c) / maxd)
            px[x, y] = tuple(int(inner[i] + (outer[i] - inner[i]) * t) for i in range(3))
    return img


def compose(frame, screen, capture):
    cx, cy, d = screen
    watch = Image.new("RGBA", frame.size, (0, 0, 0, 0))
    shot = capture.convert("RGBA").resize((round(d), round(d)), Image.LANCZOS)
    mask = Image.new("L", (round(d) * 4, round(d) * 4), 0)
    ImageDraw.Draw(mask).ellipse([0, 0, mask.size[0] - 1, mask.size[1] - 1], fill=255)
    mask = mask.resize(shot.size, Image.LANCZOS)
    watch.paste(shot, (round(cx - d / 2), round(cy - d / 2)), mask)
    hole_transparent = frame.getpixel((round(cx), round(cy)))[3] < 200
    if hole_transparent:
        watch = Image.alpha_composite(watch, frame)
    else:
        under = frame.copy()
        under.paste(shot, (round(cx - d / 2), round(cy - d / 2)), mask)
        watch = under
    scale = (SIZE - 2 * MARGIN) / max(frame.size)
    watch = watch.resize((round(frame.width * scale), round(frame.height * scale)), Image.LANCZOS)
    out = background().convert("RGBA")
    out.alpha_composite(watch, ((SIZE - watch.width) // 2, (SIZE - watch.height) // 2))
    return out.convert("RGB")


def main(argv):
    if len(argv) < 4:
        raise SystemExit(__doc__)
    frame = Image.open(argv[1]).convert("RGBA")
    out_dir = argv[2]
    os.makedirs(out_dir, exist_ok=True)
    screen = find_screen(frame)
    print("screen centre (%.1f, %.1f), diameter %d" % screen)
    for item in argv[3:]:
        name, path = item.split("=", 1)
        img = compose(frame, screen, Image.open(path))
        # A 256-colour palette keeps each file small (forum reports a ~150 KB cap).
        img = img.quantize(colors=256, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.FLOYDSTEINBERG)
        out = os.path.join(out_dir, f"watch-{name}.png")
        img.save(out, optimize=True)
        print(out, os.path.getsize(out), "bytes")


if __name__ == "__main__":
    main(sys.argv)
