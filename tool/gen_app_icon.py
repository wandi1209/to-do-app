#!/usr/bin/env python3
"""Draw the app mark and write every Android launcher asset from it.

The mark is the same one the login screen draws: a white check on ink. It is
built here in code rather than stored as art so the geometry stays tied to the
palette in lib/theme.dart.

Run:  python3 tool/gen_app_icon.py
"""
import pathlib

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
RES = ROOT / "android/app/src/main/res"
MASTER = ROOT / "assets/icon"

INK = (17, 17, 17, 255)       # AppColors.ink
PAPER = (255, 255, 255, 255)  # AppColors.paper

# Supersample, then downscale: Pillow has no antialiased drawing.
SCALE = 8

# Legacy icons are full-bleed squares; the launcher applies its own mask.
LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}

# Adaptive icons are 108dp with only the middle 72dp guaranteed visible, so
# the check is drawn smaller inside a larger canvas.
ADAPTIVE = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324,
            "xxxhdpi": 432}


def draw_check(size, colour, mark_fraction):
    """A check mark centred on a transparent square of `size` pixels."""
    canvas = size * SCALE
    image = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)

    # The mark's bounding box, centred.
    span = canvas * mark_fraction
    left = (canvas - span) / 2
    top = (canvas - span) / 2

    # Three points: start, elbow, end — proportions of the bounding box.
    points = [
        (left + span * 0.06, top + span * 0.52),
        (left + span * 0.38, top + span * 0.83),
        (left + span * 0.94, top + span * 0.17),
    ]
    width = int(span * 0.17)

    draw.line(points, fill=colour, width=width, joint="curve")
    # Pillow draws square ends and a pinched join, so every vertex gets a disc.
    for x, y in points:
        r = width / 2
        draw.ellipse([x - r, y - r, x + r, y + r], fill=colour)

    return image.resize((size, size), Image.LANCZOS)


def legacy_icon(size):
    image = Image.new("RGBA", (size, size), INK)
    image.alpha_composite(draw_check(size, PAPER, 0.58))
    return image


def write(path, image):
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)
    print(f"  {path.relative_to(ROOT)}")


print("legacy launcher icons")
for density, size in LEGACY.items():
    icon = legacy_icon(size)
    write(RES / f"mipmap-{density}/ic_launcher.png", icon)
    write(RES / f"mipmap-{density}/ic_launcher_round.png", icon)

print("adaptive foreground and monochrome layers")
for density, size in ADAPTIVE.items():
    # 0.40 of a 108dp canvas keeps the mark inside the 72dp safe zone.
    write(
        RES / f"mipmap-{density}/ic_launcher_foreground.png",
        draw_check(size, PAPER, 0.40),
    )
    # The system tints the monochrome layer itself, so it is drawn opaque.
    write(
        RES / f"mipmap-{density}/ic_launcher_monochrome.png",
        draw_check(size, (0, 0, 0, 255), 0.40),
    )

print("master")
write(MASTER / "app_icon.png", legacy_icon(1024))
write(MASTER / "app_icon_foreground.png", draw_check(1024, PAPER, 0.40))
