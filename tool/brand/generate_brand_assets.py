"""Generates launcher icons from the primary app and splash artwork.

The mark is a fingerprint whose central ridge is traced in white as the
letter ح, the first letter of حضور ("attendance"): presence proven by your
own print. Ridges are concentric and open to the right, the same way the
bowl of ح opens. Run from the project root:

    python tool/brand/generate_brand_assets.py
    dart run flutter_native_splash:create

"dour" in the wordmark is set in Dubai Bold, which ships with Windows.
"""

import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
FONT = "C:/Windows/Fonts/DUBAI-BOLD.TTF"

SS = 4      # supersampling factor for smooth edges
BASE = 1024  # design grid; all coordinates below are on a 1024 canvas

BLUE = (0x20, 0x54, 0xAE, 255)  # flat brand blue (splash, adaptive icon)
WHITE = (255, 255, 255, 255)
NAVY = (0x17, 0x26, 0x3D, 255)
SOFT_BLUE = (0x9C, 0xCA, 0xFF, 255)
OFF_WHITE = (0xE8, 0xEA, 0xED, 255)
CLEAR = (0, 0, 0, 0)

# Fingerprint geometry: the bowl of ح is the ridge at k = 0.
CX, CY, RX, RY = 560, 525, 250, 195
RIDGE_STEP = 58
LETTER_WIDTH, RIDGE_WIDTH, HALO = 62, 28, 24
RIDGE_ALPHA = 0.38


def bezier(p0, p1, p2, p3, n=300):
    pts = []
    for i in range(n + 1):
        t = i / n
        a, b, c, d = (1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3
        pts.append((a * p0[0] + b * p1[0] + c * p2[0] + d * p3[0],
                    a * p0[1] + b * p1[1] + c * p2[1] + d * p3[1]))
    return pts


def arc(rx, ry, start, end, n=600):
    return [(CX + rx * math.cos(math.radians(start + (end - start) * i / n)),
             CY + ry * math.sin(math.radians(start + (end - start) * i / n)))
            for i in range(n + 1)]


def segment(a, b, n=200):
    return [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n)
            for i in range(n + 1)]


def letter_paths():
    """The ح: a wavy top bar with its left tip, and the bowl hanging from it."""
    top = CY - 257
    bar = (bezier((300, top + 28), (390, top - 22), (500, top + 6), (620, top))
           + bezier((620, top), (690, top - 3), (745, top - 6), (790, top - 4))[1:])
    a = 222
    joint = (CX + RX * math.cos(math.radians(a)), CY + RY * math.sin(math.radians(a)))
    bowl = (bezier((530, top + 6), (480, top + 28), (420, top + 60), joint)
            + arc(RX, RY, a, 90)[1:]
            + bezier((CX, CY + RY), (660, CY + RY), (735, CY + RY - 16),
                     (790, CY + RY - 46))[1:])
    return [bar, bowl]


def ridge_paths():
    """Concentric ridges around the letter, open on the right, with a few breaks."""
    paths = []
    for k, start, end, gaps in [
        (-1, 305, 62, [(0.55, 0.60)]),
        (-2, 315, 48, []),
        (1, 322, 40, [(0.30, 0.35)]),
        (2, 330, 34, [(0.72, 0.76)]),
        (3, 338, 28, [(0.15, 0.19), (0.55, 0.59)]),
    ]:
        pts = arc(RX + RIDGE_STEP * k, RY + RIDGE_STEP * k, start, end)
        cuts = [0.0] + [c for gap in gaps for c in gap] + [1.0]
        for i in range(0, len(cuts), 2):
            paths.append(pts[int(cuts[i] * len(pts)):int(cuts[i + 1] * len(pts))])
    paths.append(segment((CX - 45, CY), (CX + 60, CY)))  # the core
    return paths


def stroke(draw, pts, width):
    r = width * SS / 2
    for x, y in pts:
        draw.ellipse((x * SS - r, y * SS - r, x * SS + r, y * SS + r), fill=255)


def masks():
    """Alpha masks for the letter and for the ridges (cut back around the letter)."""
    size = BASE * SS
    letter = Image.new("L", (size, size), 0)
    halo = Image.new("L", (size, size), 0)
    ridges = Image.new("L", (size, size), 0)
    ld, hd, rd = ImageDraw.Draw(letter), ImageDraw.Draw(halo), ImageDraw.Draw(ridges)
    for p in letter_paths():
        stroke(ld, p, LETTER_WIDTH)
        stroke(hd, p, LETTER_WIDTH + 2 * HALO)
    for p in ridge_paths():
        stroke(rd, p, RIDGE_WIDTH)
    ridges = ImageChops.subtract(ridges, halo)
    return letter, ridges


def mark(letter_color=WHITE, ridge_color=WHITE, ridge_alpha=RIDGE_ALPHA):
    """The fingerprint ح on a transparent 1024 canvas."""
    letter, ridges = masks()
    size = BASE * SS
    ridges = ridges.point(lambda v: int(v * ridge_alpha))
    image = Image.new("RGBA", (size, size), CLEAR)
    image.alpha_composite(Image.merge("RGBA", (*Image.new("RGB", (size, size), ridge_color[:3]).split(), ridges)))
    image.alpha_composite(Image.merge("RGBA", (*Image.new("RGB", (size, size), letter_color[:3]).split(), letter)))
    return image.resize((BASE, BASE), Image.LANCZOS)


def placed(m: Image.Image, canvas: int, scale: float, bg=CLEAR) -> Image.Image:
    """Centers the 1024 mark on a canvas, scaled by `scale` of the canvas."""
    side = round(canvas * scale)
    image = Image.new("RGBA", (canvas, canvas), bg)
    image.alpha_composite(m.resize((side, side), Image.LANCZOS),
                          ((canvas - side) // 2, (canvas - side) // 2))
    return image


def wordmark(letter_color, text_color, bg, size=400, pad=90):
    """حdour: ح drawn to the height of the "d" and sat on the baseline."""
    font = ImageFont.truetype(FONT, size)

    def glyph(text, color, bold=0.0, fsize=size):
        f = ImageFont.truetype(FONT, fsize)
        sw = round(fsize * bold)
        box = f.getbbox(text, stroke_width=sw)
        img = Image.new("RGBA", (box[2] - box[0], box[3] - box[1]), CLEAR)
        ImageDraw.Draw(img).text((-box[0], -box[1]), text, font=f, fill=color,
                                 stroke_width=sw, stroke_fill=color)
        return img

    dour = glyph("dour", text_color)
    ascent = -font.getbbox("d", anchor="ls")[1]
    big = glyph("ح", letter_color, bold=0.018, fsize=2400)
    hah = big.resize((round(big.width * ascent / big.height), ascent), Image.LANCZOS)
    gap = round(size * 0.05)
    image = Image.new("RGBA", (pad * 2 + hah.width + gap + dour.width, pad * 2 + ascent), bg)
    image.alpha_composite(hah, (pad, pad))
    top = font.getbbox("dour", anchor="ls")[1]
    image.alpha_composite(dour, (pad + hah.width + gap, pad + ascent + top))
    return image


def lockup(icon: Image.Image, word: Image.Image, bg):
    """Rounded icon beside the wordmark."""
    h = word.height
    side = round(h * 0.82)
    radius = round(side * 0.225)
    mask = Image.new("L", (side, side), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, side - 1, side - 1), radius, fill=255)
    small = icon.resize((side, side), Image.LANCZOS)
    small.putalpha(mask)
    icon_x = (h - side) // 2
    word_x = icon_x + side - round(h * 0.06)  # the wordmark carries its own padding
    image = Image.new("RGBA", (word_x + word.width, h), bg)
    image.alpha_composite(small, (icon_x, (h - side) // 2))
    image.alpha_composite(word, (word_x, 0))
    return image


def save(image, path: Path, size=None, rgb=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    if size:
        image = image.resize((size, size), Image.LANCZOS)
    if rgb:  # App Store rejects icons with an alpha channel.
        image = image.convert("RGB")
    image.save(path, optimize=True)


def main():
    icon = Image.open(ROOT / "assets/images/app_logo.png").convert("RGBA")
    splash = Image.open(ROOT / "assets/images/splash_logo.png").convert("RGBA")

    # iOS
    ios = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    for name, px in {
        "20x20@1x": 20, "20x20@2x": 40, "20x20@3x": 60,
        "29x29@1x": 29, "29x29@2x": 58, "29x29@3x": 87,
        "40x40@1x": 40, "40x40@2x": 80, "40x40@3x": 120,
        "60x60@2x": 120, "60x60@3x": 180,
        "76x76@1x": 76, "76x76@2x": 152, "83.5x83.5@2x": 167,
        "1024x1024@1x": 1024,
    }.items():
        save(icon, ios / f"Icon-App-{name}.png", px, rgb=True)

    # Android: legacy square icons plus an adaptive icon (API 26+). The
    # adaptive foreground fits the complete artwork inside the 66dp safe zone.
    res = ROOT / "android/app/src/main/res"
    foreground = placed(splash, 432, 0.88)
    for density, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96,
                        "xxhdpi": 144, "xxxhdpi": 192}.items():
        save(icon, res / f"mipmap-{density}/ic_launcher.png", px)
        save(foreground, res / f"mipmap-{density}/ic_launcher_foreground.png",
             px * 108 // 48)

    # Store / marketing
    out = ROOT / "store_assets/brand"
    save(icon, out / "hdour_icon_1024.png")
    save(icon, out / "hdour_icon_512_play.png", 512)
    save(mark(BLUE, BLUE, 0.45), out / "hdour_mark_blue.png")
    light = wordmark(BLUE, NAVY, CLEAR)
    dark = wordmark(SOFT_BLUE, OFF_WHITE, CLEAR)
    light.save(out / "hdour_wordmark_light.png")
    dark.save(out / "hdour_wordmark_dark.png")
    wordmark(SOFT_BLUE, WHITE, BLUE).save(out / "hdour_wordmark_on_blue.png")
    lockup(icon, light, CLEAR).save(out / "hdour_lockup_light.png")
    lockup(icon, dark, CLEAR).save(out / "hdour_lockup_dark.png")


if __name__ == "__main__":
    main()
