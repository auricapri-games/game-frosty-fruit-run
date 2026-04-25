"""Generate sprites for Frosty Fruit Run.

Palette: oceano_profundo (deep ocean).
  primary       #00B4D8  (cyan)
  secondary     #90E0EF  (light cyan)
  background    #03045E  (deep navy)
  backgroundAlt #023E8A  (mid navy)
  text          #CAF0F8  (almost white cyan)
  accent        #FFB703  (warm yellow)

Output: assets/sprites/*.png
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "sprites"
OUT.mkdir(parents=True, exist_ok=True)

PRIMARY = (0, 180, 216, 255)
SECONDARY = (144, 224, 239, 255)
BG = (3, 4, 94, 255)
BG_ALT = (2, 62, 138, 255)
TEXT = (202, 240, 248, 255)
ACCENT = (255, 183, 3, 255)

APPLE_RED = (220, 60, 70, 255)
APPLE_DARK = (140, 30, 40, 255)
BANANA_YELLOW = (255, 200, 50, 255)
BANANA_DARK = (200, 140, 20, 255)
GRAPE_PURPLE = (140, 90, 200, 255)
GRAPE_DARK = (80, 40, 130, 255)


def _with_shadow(size, draw_fn, blur=4, offset=(2, 4), shadow_alpha=130):
    w, h = size
    pad = max(blur * 2, 8)
    canvas = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))
    sprite = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sprite)
    draw_fn(sd, sprite)
    alpha = sprite.split()[-1]
    shadow = Image.new("RGBA", sprite.size, (0, 0, 0, 0))
    shadow.putalpha(alpha.point(lambda v: int(v * shadow_alpha / 255)))
    shadow = shadow.filter(ImageFilter.GaussianBlur(blur))
    canvas.alpha_composite(shadow, (pad + offset[0], pad + offset[1]))
    canvas.alpha_composite(sprite, (pad, pad))
    return canvas.crop((pad, pad, pad + w, pad + h))


def _radial_highlight(img, center, radius, alpha=120):
    cx, cy = center
    hl = Image.new("RGBA", img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(hl)
    for i in range(radius, 0, -2):
        a = int(alpha * (1 - i / radius))
        d.ellipse([cx - i, cy - i, cx + i, cy + i], fill=(255, 255, 255, a))
    hl = hl.filter(ImageFilter.GaussianBlur(2))
    img.alpha_composite(hl)
    return img


def make_sorvete():
    W, H = 100, 120

    def draw(d, im):
        cone_top_y = 65
        d.polygon([(20, cone_top_y), (80, cone_top_y), (50, 115)], fill=(200, 140, 60, 255))
        for i in range(4):
            y = cone_top_y + 8 + i * 10
            offset = int((y - cone_top_y) * 0.45)
            d.line([(20 + offset, y), (80 - offset, y)], fill=(150, 100, 30, 200), width=2)
        scoop_cx, scoop_cy, r = 50, 45, 35
        d.ellipse([scoop_cx - r, scoop_cy - r, scoop_cx + r, scoop_cy + r], fill=PRIMARY)
        d.ellipse(
            [scoop_cx - r + 6, scoop_cy - r + 5, scoop_cx + r - 18, scoop_cy + r - 22],
            fill=SECONDARY,
        )
        for ex in (38, 62):
            d.ellipse([ex - 7, 38, ex + 7, 52], fill=(255, 255, 255, 255))
            d.ellipse([ex - 4, 41, ex + 4, 49], fill=BG)
            d.ellipse([ex - 2, 42, ex, 44], fill=(255, 255, 255, 255))
        d.arc([42, 50, 58, 62], start=0, end=180, fill=BG, width=3)
        d.ellipse([28, 50, 36, 56], fill=(255, 150, 180, 180))
        d.ellipse([64, 50, 72, 56], fill=(255, 150, 180, 180))

    img = _with_shadow((W, H), draw, blur=5, offset=(2, 4))
    _radial_highlight(img, (38, 32), 10)
    img = img.resize((50, 60), Image.LANCZOS)
    img.save(OUT / "sorvete.png")
    print(f"sorvete.png")


def make_fruit(name, color_main, color_dark, leaf=None):
    W, H = 60, 60

    def draw(d, im):
        cx, cy = 30, 32
        r = 20
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=color_dark)
        d.ellipse([cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2], fill=color_main)
        d.ellipse([cx - 12, cy - 14, cx - 4, cy - 6], fill=(255, 255, 255, 170))
        d.rectangle([cx - 1, cy - r - 6, cx + 2, cy - r + 1], fill=(80, 50, 20, 255))
        if leaf:
            d.polygon(
                [(cx + 2, cy - r - 2), (cx + 10, cy - r - 8), (cx + 4, cy - r + 2)],
                fill=leaf,
            )

    img = _with_shadow((W, H), draw, blur=4, offset=(1, 3))
    img = img.resize((30, 30), Image.LANCZOS)
    img.save(OUT / name)
    print(f"{name}")


def make_grape():
    W, H = 60, 60

    def draw(d, im):
        positions = [
            (30, 12, 6),
            (22, 22, 7), (38, 22, 7),
            (16, 32, 7), (30, 32, 7), (44, 32, 7),
            (22, 42, 7), (38, 42, 7),
            (30, 50, 6),
        ]
        for x, y, r in positions:
            d.ellipse([x - r - 1, y - r - 1, x + r + 1, y + r + 1], fill=GRAPE_DARK)
            d.ellipse([x - r, y - r, x + r, y + r], fill=GRAPE_PURPLE)
            d.ellipse([x - r + 1, y - r + 1, x - 1, y - 1], fill=(200, 170, 230, 200))
        d.line([(30, 6), (28, 12)], fill=(80, 50, 20, 255), width=2)
        d.polygon([(28, 8), (40, 4), (35, 12)], fill=(120, 200, 80, 255))

    img = _with_shadow((W, H), draw, blur=4, offset=(1, 3))
    img = img.resize((30, 30), Image.LANCZOS)
    img.save(OUT / "fruta_grape.png")
    print("fruta_grape.png")


def make_inimigo_blob():
    W, H = 80, 80

    def draw(d, im):
        cx, cy = 40, 42
        d.ellipse([cx - 30, cy - 24, cx + 30, cy + 30], fill=BG_ALT)
        d.ellipse([cx - 28, cy - 22, cx + 28, cy + 28], fill=PRIMARY)
        d.ellipse([cx - 28, cy + 20, cx - 16, cy + 36], fill=PRIMARY)
        d.ellipse([cx + 16, cy + 18, cx + 28, cy + 34], fill=PRIMARY)
        d.ellipse([cx - 22, cy - 16, cx - 6, cy - 4], fill=SECONDARY)
        for ex in (30, 50):
            d.ellipse([ex - 6, cy - 8, ex + 6, cy + 4], fill=(255, 230, 100, 255))
            d.ellipse([ex - 3, cy - 4, ex + 3, cy + 2], fill=(0, 0, 0, 255))
        d.line([(22, cy - 12), (32, cy - 8)], fill=(40, 0, 50, 255), width=3)
        d.line([(58, cy - 12), (48, cy - 8)], fill=(40, 0, 50, 255), width=3)
        d.polygon(
            [(32, cy + 8), (36, cy + 14), (40, cy + 8), (44, cy + 14), (48, cy + 8)],
            fill=(40, 0, 50, 255),
        )

    img = _with_shadow((W, H), draw, blur=5, offset=(2, 4))
    img = img.resize((40, 40), Image.LANCZOS)
    img.save(OUT / "inimigo_blob.png")
    print("inimigo_blob.png")


def make_ice_block():
    W, H = 120, 120

    def draw(d, im):
        d.rounded_rectangle([10, 10, 110, 110], radius=14, fill=(180, 230, 255, 200))
        d.rounded_rectangle([14, 14, 106, 106], radius=12, fill=(220, 245, 255, 160))
        d.line([(30, 18), (108, 96)], fill=(255, 255, 255, 120), width=2)
        d.line([(20, 50), (70, 100)], fill=(255, 255, 255, 80), width=2)
        d.line([(60, 14), (108, 60)], fill=(255, 255, 255, 80), width=2)
        d.polygon([(14, 14), (50, 14), (14, 50)], fill=(255, 255, 255, 180))

    img = _with_shadow((W, H), draw, blur=6, offset=(2, 4), shadow_alpha=100)
    img = img.resize((60, 60), Image.LANCZOS)
    img.save(OUT / "ice_block.png")
    print("ice_block.png")


def make_tile_floor():
    W, H = 120, 120
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / H
        r = int(BG[0] + (BG_ALT[0] - BG[0]) * t)
        g = int(BG[1] + (BG_ALT[1] - BG[1]) * t)
        b = int(BG[2] + (BG_ALT[2] - BG[2]) * t)
        d.line([(0, y), (W, y)], fill=(r, g, b, 255))
    d.rectangle([0, 0, W - 1, H - 1], outline=(20, 30, 110, 255), width=1)
    for sx, sy in [(30, 30), (90, 60), (60, 90), (20, 100)]:
        d.ellipse([sx - 1, sy - 1, sx + 1, sy + 1], fill=(180, 220, 255, 160))
    img = img.resize((60, 60), Image.LANCZOS)
    img.save(OUT / "tile_floor.png")
    print("tile_floor.png")


def make_tile_wall():
    W, H = 120, 120
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([2, 2, W - 2, H - 2], radius=8, fill=(40, 50, 90, 255))
    d.rounded_rectangle([6, 6, W - 6, H - 6], radius=6, fill=(70, 90, 140, 255))
    d.polygon([(6, 6), (W - 6, 6), (W - 12, 14), (12, 14)], fill=(110, 140, 190, 255))
    d.line([(20, 30), (45, 60)], fill=(30, 40, 80, 255), width=2)
    d.line([(70, 25), (90, 80)], fill=(30, 40, 80, 255), width=2)
    d.line([(40, 80), (75, 95)], fill=(30, 40, 80, 255), width=2)
    d.ellipse([20, 20, 28, 28], fill=(180, 200, 240, 100))
    d.ellipse([85, 50, 95, 60], fill=(180, 200, 240, 100))
    img = img.resize((60, 60), Image.LANCZOS)
    img.save(OUT / "tile_wall.png")
    print("tile_wall.png")


def main():
    make_sorvete()
    make_fruit("fruta_apple.png", APPLE_RED, APPLE_DARK, leaf=(120, 200, 80, 255))
    make_fruit("fruta_banana.png", BANANA_YELLOW, BANANA_DARK)
    make_grape()
    make_inimigo_blob()
    make_ice_block()
    make_tile_floor()
    make_tile_wall()
    print("All sprites written to", OUT)


if __name__ == "__main__":
    main()
