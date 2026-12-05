"""Frame raw simulator screenshots into App Store marketing screenshots.

Usage: python3 -I tools/frame_screenshots.py AppStore/raw AppStore/final
Output sizes match the raw captures: 1320x2868 (iPhone 6.9") and 2064x2752 (iPad 13").
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

FONT = "/System/Library/Fonts/SFNSRounded.ttf"

CAPTIONS = {
    "1_play": ("Tap, slide, make music!", "8 rainbow bars • 4 instruments"),
    "2_songs": ("Learn 8 favourite songs", "Earn stars as you play"),
    "3_playalong": ("Follow the glowing bar", "Play-along shows the next note"),
    "4_echo": ("Echo memory game", "Listen, then play it back"),
    "5_settings": ("Made for little hands", "No ads • No data collected"),
}

TOP = (120, 92, 250)      # matches the app icon gradient
BOTTOM = (84, 158, 255)


def font(size, weight="Heavy"):
    f = ImageFont.truetype(FONT, size)
    try:
        f.set_variation_by_name(weight)
    except Exception:
        pass
    return f


def gradient(w, h):
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / (h - 1)
        c = tuple(int(TOP[i] + (BOTTOM[i] - TOP[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = c
    return img


def rounded(img, radius):
    mask = Image.new("L", img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, img.width, img.height], radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(mask)
    return out


def sparkle(draw, cx, cy, r, alpha):
    import math
    pts = []
    for i in range(8):
        rad = r if i % 2 == 0 else r * 0.38
        a = i * math.pi / 4 - math.pi / 2
        pts.append((cx + math.cos(a) * rad, cy + math.sin(a) * rad))
    draw.polygon(pts, fill=(255, 255, 255, alpha))


def frame(raw_path: Path, out_path: Path, key: str):
    shot = Image.open(raw_path).convert("RGB")
    W, H = shot.size
    is_ipad = W / H > 0.6
    title, subtitle = CAPTIONS[key]

    canvas = gradient(W, H).convert("RGBA")
    deco = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(deco)
    for (fx, fy, fr, fa) in [(0.06, 0.018, 0.022, 200), (0.94, 0.018, 0.018, 160),
                             (0.06, 0.95, 0.02, 140), (0.94, 0.93, 0.03, 170)]:
        sparkle(d, fx * W, fy * H, fr * W, fa)
    canvas.alpha_composite(deco)

    # Caption.
    title_size = int(W * (0.068 if is_ipad else 0.085))
    sub_size = int(title_size * 0.52)
    draw = ImageDraw.Draw(canvas)
    # Shrink the title until it fits within 88% of the width.
    while draw.textlength(title, font=font(title_size, "Heavy")) > W * 0.88:
        title_size -= 4
    sub_size = min(sub_size, int(title_size * 0.62))
    tf, sf = font(title_size, "Heavy"), font(sub_size, "Semibold")
    top_pad = int(H * 0.055)
    tw = draw.textlength(title, font=tf)
    draw.text(((W - tw) / 2, top_pad), title, font=tf, fill="white")
    sw = draw.textlength(subtitle, font=sf)
    sub_y = top_pad + int(title_size * 1.25)
    draw.text(((W - sw) / 2, sub_y), subtitle, font=sf, fill=(255, 255, 255, 225))

    # Screenshot, scaled to fit below the caption, with rounded corners and shadow.
    area_top = sub_y + int(sub_size * 1.9)
    avail_h = H - area_top - int(H * 0.03)
    scale = min(avail_h / H, 0.86)
    sw_, sh_ = int(W * scale), int(H * scale)
    small = shot.resize((sw_, sh_), Image.LANCZOS)
    radius = int(sw_ * (0.045 if is_ipad else 0.11))
    small = rounded(small, radius)
    x, y = (W - sw_) // 2, area_top

    shadow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle([x, y + 30, x + sw_, y + sh_ + 30], radius, fill=(20, 10, 60, 120))
    shadow = shadow.filter(ImageFilter.GaussianBlur(40))
    canvas.alpha_composite(shadow)

    border = int(W * 0.012)
    bezel = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(bezel).rounded_rectangle([x - border, y - border, x + sw_ + border, y + sh_ + border],
                                            radius + border, fill=(255, 255, 255, 255))
    canvas.alpha_composite(bezel)
    canvas.alpha_composite(small, (x, y))

    canvas.convert("RGB").save(out_path, "PNG")
    print(f"{out_path.name}: {W}x{H}")


def main():
    raw, out = Path(sys.argv[1]), Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    for p in sorted(raw.glob("*.png")):
        device, rest = p.stem.split("_", 1)
        if rest in CAPTIONS:
            frame(p, out / f"{device}_{rest}.png", rest)


if __name__ == "__main__":
    main()
