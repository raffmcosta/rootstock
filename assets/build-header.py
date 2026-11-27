#!/usr/bin/env python3
"""Builds the README header: an ASCII rootstock mark plus the wordmark, as light and dark SVGs.

Usage: python3 assets/build-header.py
Needs Pillow. Writes assets/header-light.svg, assets/header-dark.svg and assets/mark.txt.
"""
import math
import os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))

# --- 1. Draw the mark on a supersampled canvas --------------------------------
COLS, ROWS = 46, 21          # character grid
CW, CH = 12, 22              # supersampled pixels per character cell
W, H = COLS * CW, ROWS * CH
GROUND = int(12.6 * CH)      # y of the soil line
CX = W // 2

img = Image.new("L", (W, H), 0)
d = ImageDraw.Draw(img)


def bezier(p0, p1, p2, steps=90):
    for i in range(steps + 1):
        t = i / steps
        yield (
            (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t**2 * p2[0],
            (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t**2 * p2[1],
            t,
        )


def stroke(p0, p1, p2, r0, r1, tone=255):
    """A tapered curve drawn as overlapping discs."""
    for x, y, t in bezier(p0, p1, p2):
        r = r0 + (r1 - r0) * t
        d.ellipse((x - r, y - r, x + r, y + r), fill=tone)


def crown(cx, cy, rx, ry):
    """A leafy blob, denser toward the lower right so the characters vary."""
    for i in range(14, 0, -1):
        k = i / 14
        tone = int(255 - 105 * k ** 2)                 # outer rings lighter
        ox, oy = -rx * 0.16 * (1 - k), -ry * 0.16 * (1 - k)
        d.ellipse((cx - rx * k + ox + rx * 0.10, cy - ry * k + oy + ry * 0.10,
                   cx + rx * k + ox + rx * 0.10, cy + ry * k + oy + ry * 0.10), fill=tone)


graft = (CX, GROUND - 4.0 * CH)

# Scions: three branches grafted onto one trunk, one per agent.
stroke(graft, (CX - 70, GROUND - 5.2 * CH), (CX - 168, 4.2 * CH), 12, 8)
stroke(graft, (CX + 70, GROUND - 5.2 * CH), (CX + 168, 4.2 * CH), 12, 8)
stroke(graft, (CX, GROUND - 6.0 * CH), (CX, 3.4 * CH), 12, 8)
crown(CX - 176, 3.6 * CH, 86, 70)
crown(CX + 176, 3.6 * CH, 86, 70)
crown(CX, 2.7 * CH, 92, 62)

# Rootstock: the trunk below the graft and the roots under the soil line.
d.rectangle((CX - 19, graft[1] + 4, CX + 19, GROUND + 6), fill=255)
for dx, depth, bend in ((-196, 7.4, -60), (-104, 8.0, -30), (0, 8.4, 0), (104, 8.0, 30), (196, 7.4, 60)):
    stroke((CX, GROUND), (CX + bend, GROUND + 2.2 * CH), (CX + dx, GROUND + depth * CH), 15, 4)

# The graft cut: a diagonal gap where scion meets rootstock.
d.line((CX - 34, graft[1] + 40, CX + 34, graft[1] + 8), fill=0, width=11)

# --- 2. Sample to characters ---------------------------------------------------
RAMP = " .:~;=!*#$@"
small = img.resize((COLS, ROWS), Image.BOX)
rows = []
for y in range(ROWS):
    line = ""
    for x in range(COLS):
        v = small.getpixel((x, y)) / 255
        line += RAMP[min(len(RAMP) - 1, int(round(v * (len(RAMP) - 1))))]
    rows.append(line)

# Soil line: a sparse dashed row through the empty cells at ground level.
gy = GROUND // CH
soil = list(rows[gy])
for x in range(COLS):
    if soil[x] == " " and x % 2 == 0 and 2 <= x <= COLS - 3:
        soil[x] = "~"
rows[gy] = "".join(soil)

with open(os.path.join(HERE, "mark.txt"), "w", encoding="utf-8") as f:
    f.write("\n".join(r.rstrip() for r in rows) + "\n")

# --- 3. Compose the SVG ----------------------------------------------------------
FS, STEP, LEAD = 11, 6.6, 11.6     # mark font size, column step, line height
MARK_W, MARK_H = COLS * STEP, ROWS * LEAD
GAP = 44
WORD_FS = 76
WORD_W = 392                       # reserved width for the wordmark
TOTAL_W = 960
PAD_Y = 22
TOTAL_H = int(MARK_H + PAD_Y * 2)
X0 = (TOTAL_W - (MARK_W + GAP + WORD_W)) / 2
SPARSE = set(".:~;=")
MONO = "ui-monospace, SFMono-Regular, 'SF Mono', Menlo, Consolas, 'Liberation Mono', 'DejaVu Sans Mono', monospace"
SANS = "-apple-system, BlinkMacSystemFont, 'Segoe UI', 'Noto Sans', Helvetica, Arial, sans-serif"


def esc(c):
    return {"&": "&amp;", "<": "&lt;", ">": "&gt;"}.get(c, c)


def build(ink, muted, accent):
    out = [
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {TOTAL_W} {TOTAL_H}" width="{TOTAL_W}" height="{TOTAL_H}" role="img" aria-labelledby="t d">',
        '<title id="t">rootstock</title>',
        '<desc id="d">ASCII drawing of one rooted trunk with three grafted branches, beside the word rootstock and the line: one root, every agent.</desc>',
        f'<g font-family="{MONO}" font-size="{FS}" font-weight="700">',
    ]
    gy_row = GROUND // CH
    for y, line in enumerate(rows):
        base = PAD_Y + (y + 0.82) * LEAD
        groups = {"ink": ([], []), "muted": ([], []), "accent": ([], [])}
        for x, c in enumerate(line):
            if c == " ":
                continue
            if y == gy_row and c == "~":
                key = "accent"
            elif c in SPARSE:
                key = "muted"
            else:
                key = "ink"
            groups[key][0].append(f"{X0 + x * STEP:.1f}")
            groups[key][1].append(esc(c))
        for key, color in (("ink", ink), ("muted", muted), ("accent", accent)):
            xs, cs = groups[key]
            if xs:
                out.append(f'<text y="{base:.1f}" x="{" ".join(xs)}" fill="{color}">{"".join(cs)}</text>')
    out.append("</g>")
    wx = X0 + MARK_W + GAP
    wy = TOTAL_H / 2 + 14
    out.append(f'<text x="{wx:.1f}" y="{wy:.1f}" font-family="{SANS}" font-size="{WORD_FS}" font-weight="600" letter-spacing="-2.5" fill="{ink}">rootstock</text>')
    out.append(f'<text x="{wx + 3:.1f}" y="{wy + 36:.1f}" font-family="{MONO}" font-size="15" fill="{muted}">one root, every agent</text>')
    out.append("</svg>")
    return "\n".join(out) + "\n"


for name, colors in (("light", ("#1f2328", "#8c959f", "#2da44e")), ("dark", ("#e6edf3", "#6e7681", "#3fb950"))):
    with open(os.path.join(HERE, f"header-{name}.svg"), "w", encoding="utf-8") as f:
        f.write(build(*colors))

print("\n".join(rows))
