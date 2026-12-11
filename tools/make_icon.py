"""Draws thin-rivers/icon.png, the mod's 64x64 icon: a map sheet with one
broad river and one hairline river. Our own drawing, no Wonderdraft art.
Adapted from the same tool in our own Advanced Layers (MIT).

    python tools/make_icon.py
"""
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 64
SCALE = 4  # drawn large, then scaled down for smooth edges
OUT = Path(__file__).resolve().parent.parent / "thin-rivers" / "icon.png"

EDGE = (80, 60, 42, 255)
SHEET = (232, 220, 188, 255)
WATER = (58, 120, 178, 255)


def main():
    s = SCALE
    img = Image.new("RGBA", (SIZE * s, SIZE * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle((3 * s, 3 * s, 61 * s, 61 * s), radius=6 * s,
                        fill=SHEET, outline=EDGE, width=2 * s)
    broad = [(8 * s, 50 * s), (20 * s, 44 * s), (28 * s, 32 * s), (40 * s, 26 * s), (56 * s, 12 * s)]
    d.line(broad, fill=WATER, width=6 * s, joint="curve")
    thin = [(10 * s, 20 * s), (18 * s, 14 * s), (26 * s, 18 * s), (31 * s, 30 * s)]
    d.line(thin, fill=WATER, width=1 * s + 2, joint="curve")
    thin2 = [(54 * s, 54 * s), (46 * s, 48 * s), (44 * s, 38 * s), (36 * s, 29 * s)]
    d.line(thin2, fill=WATER, width=1 * s + 2, joint="curve")
    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    img.save(OUT, optimize=True)
    print(f"wrote {OUT} ({OUT.stat().st_size} bytes)")


if __name__ == "__main__":
    main()
