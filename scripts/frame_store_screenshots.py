#!/usr/bin/env python3
"""Adds a calm headline above each raw store screenshot.

Usage: python3 scripts/frame_store_screenshots.py store/screenshots store/screenshots-framed
Reads <locale>/<device>-*.jpg written by capture_store_screenshots.sh and writes framed
JPEGs with the same pixel size, which App Store Connect requires.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

SERIF = "/System/Library/Fonts/NewYork.ttf"
SANS = "/System/Library/Fonts/SFNS.ttf"

CAPTIONS = {
    "de-DE": {
        "home": ("Jeden Tag neu", "Ein Psalm, ein Impuls, ein Gebet – passend zum Kirchenjahr."),
        "02-journey": ("Hören statt nur lesen", "Jeder Schritt vorgelesen, das Wort ist markiert."),
        "03-stillness": ("Eine Minute Stille", "Ein Atemgebet für volle Tage."),
        "04-night": ("Ruhig, auch am Abend", "Vollständiger Dunkelmodus."),
        "05-reflect": ("Ohne Druck", "Keine Serien, die verloren gehen. Alles bleibt auf deinem Gerät."),
    },
    "en-US": {
        "home": ("New every day", "A Psalm, a reflection, a prayer – shaped by the Christian year."),
        "02-journey": ("Listen, don’t just read", "Every step read aloud, with the word highlighted."),
        "03-stillness": ("A minute of stillness", "A breath prayer for full days."),
        "04-night": ("Calm, even at night", "Full dark mode."),
        "05-reflect": ("No streaks to lose", "Gaps never count against you. Everything stays on your device."),
    },
}

TOP = (52, 40, 82)
BOTTOM = (16, 14, 26)


def gradient(size):
    width, height = size
    image = Image.new("RGB", size)
    draw = ImageDraw.Draw(image)
    for y in range(height):
        t = y / max(height - 1, 1)
        color = tuple(int(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
        draw.line([(0, y), (width, y)], fill=color)
    return image


def wrap(draw, text, font, max_width):
    words, lines, line = text.split(), [], ""
    for word in words:
        candidate = f"{line} {word}".strip()
        if draw.textlength(candidate, font=font) <= max_width:
            line = candidate
        else:
            lines.append(line)
            line = word
    if line:
        lines.append(line)
    return lines


def frame(source: Path, target: Path, headline: str, subline: str):
    shot = Image.open(source).convert("RGB")
    width, height = shot.size
    canvas = gradient((width, height))
    draw = ImageDraw.Draw(canvas)

    scale = width / 1320
    title_font = ImageFont.truetype(SERIF, int(118 * scale))
    body_font = ImageFont.truetype(SANS, int(50 * scale))
    margin = int(96 * scale)

    y = int(150 * scale)
    for line in wrap(draw, headline, title_font, width - 2 * margin):
        line_width = draw.textlength(line, font=title_font)
        draw.text(((width - line_width) / 2, y), line, font=title_font, fill=(255, 255, 255))
        y += int(136 * scale)
    y += int(14 * scale)
    for line in wrap(draw, subline, body_font, width - 2 * margin):
        line_width = draw.textlength(line, font=body_font)
        draw.text(((width - line_width) / 2, y), line, font=body_font, fill=(222, 218, 240))
        y += int(66 * scale)

    top = y + int(70 * scale)
    available = height - top
    shot_scale = min(available / height, (width - 2 * margin) / width)
    shot_size = (int(width * shot_scale), int(height * shot_scale))
    resized = shot.resize(shot_size, Image.LANCZOS)

    radius = int(70 * scale)
    mask = Image.new("L", shot_size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, *shot_size], radius=radius, fill=255)

    left = (width - shot_size[0]) // 2
    shadow = Image.new("L", (width, height), 0)
    ImageDraw.Draw(shadow).rounded_rectangle(
        [left, top + int(18 * scale), left + shot_size[0], top + shot_size[1] + int(18 * scale)],
        radius=radius,
        fill=140,
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(int(34 * scale)))
    canvas.paste(Image.new("RGB", (width, height), (6, 5, 12)), (0, 0), shadow)
    canvas.paste(resized, (left, top), mask)

    target.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(target, "JPEG", quality=94)


def main():
    source_root, target_root = Path(sys.argv[1]), Path(sys.argv[2])
    for locale, captions in CAPTIONS.items():
        for device in ("iphone", "ipad"):
            for key, (headline, subline) in captions.items():
                source = source_root / locale / f"{device}-{key}.jpg"
                if source.exists():
                    target = target_root / locale / source.name
                    frame(source, target, headline, subline)
                    print(f"framed {locale}/{source.name}")
                    if device == "iphone":
                        # App Store Connect requires the 6.3-inch size (1206 × 2622); 6.9-inch is optional.
                        medium = target.with_name(source.name.replace("iphone-", "iphone63-"))
                        Image.open(target).resize((1206, 2622), Image.LANCZOS).save(medium, "JPEG", quality=94)


if __name__ == "__main__":
    main()
