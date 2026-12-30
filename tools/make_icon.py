"""Draw the 1024x1024 opaque app icon for Compile Errors: The Crooked Beam."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "icon.png"
FONTS = ROOT / "assets" / "fonts"
W = H = 1024

BG_TOP = (8, 15, 28)
BG_BOT = (18, 36, 60)
img = Image.new("RGB", (W, H), BG_TOP)
d = ImageDraw.Draw(img)
for y in range(H):
    t = y / (H - 1)
    d.line([(0, y), (W, y)], fill=(
        int(BG_TOP[0] + (BG_BOT[0] - BG_TOP[0]) * t),
        int(BG_TOP[1] + (BG_BOT[1] - BG_TOP[1]) * t),
        int(BG_TOP[2] + (BG_BOT[2] - BG_TOP[2]) * t),
    ))

# Warm glow behind the lamp room.
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
gd.ellipse([W // 2 - 460, 30, W // 2 + 460, 950], fill=(255, 211, 122, 46))
glow = glow.filter(ImageFilter.GaussianBlur(95))
img = Image.alpha_composite(img.convert("RGBA"), glow).convert("RGB")
d = ImageDraw.Draw(img)

# Blueprint grid.
for x in range(0, W, 64):
    d.line([(x, 0), (x, H)], fill=(45, 78, 112), width=2)
for y in range(0, H, 64):
    d.line([(0, y), (W, y)], fill=(45, 78, 112), width=2)

# Brass porthole bezel with shadow.
cx, cy, R = 512, 445, 360
sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
sd = ImageDraw.Draw(sh)
sd.ellipse([cx - R - 14, cy - R + 30, cx + R + 14, cy + R + 44], fill=(0, 0, 0, 190))
sh = sh.filter(ImageFilter.GaussianBlur(28))
img = Image.alpha_composite(img.convert("RGBA"), sh).convert("RGB")
d = ImageDraw.Draw(img)
# Bezel rings.
d.ellipse([cx - R - 10, cy - R - 10, cx + R + 10, cy + R + 10], fill=(90, 56, 24))
d.ellipse([cx - R, cy - R, cx + R, cy + R], fill=(200, 135, 58))
d.ellipse([cx - R + 12, cy - R + 12, cx + R - 12, cy + R - 12], fill=(255, 227, 164))
d.ellipse([cx - R + 22, cy - R + 22, cx + R - 22, cy + R - 22], fill=(200, 135, 58))
d.ellipse([cx - R + 38, cy - R + 38, cx + R - 38, cy + R - 38], fill=(10, 22, 40))
d.ellipse([cx - R + 48, cy - R + 48, cx + R - 48, cy + R - 48], outline=(78, 166, 176), width=4)
# Bezel ticks.
import math
for k in range(24):
    ang = k * math.tau / 24.0
    r1 = R - 4
    r2 = R + 8
    x1 = cx + math.cos(ang) * r1
    y1 = cy + math.sin(ang) * r1
    x2 = cx + math.cos(ang) * r2
    y2 = cy + math.sin(ang) * r2
    d.line([(x1, y1), (x2, y2)], fill=(70, 42, 16), width=3 if k % 3 else 5)

# 5x5 room inside the porthole.
n = 5
cell = 112
gap = 4
total = n * cell
ox = cx - total // 2
oy = cy - total // 2
WALLS = {(4, 0), (3, 3), (4, 4)}
for r in range(n):
    for c in range(n):
        x0 = ox + c * cell + gap
        y0 = oy + r * cell + gap
        x1 = x0 + cell - gap * 2
        y1 = y0 + cell - gap * 2
        if (r, c) in WALLS:
            d.rectangle([x0, y0, x1, y1], fill=(38, 55, 77), outline=(20, 33, 51), width=4)
            d.line([(x0 + 20, y1 - 20), (x1 - 20, y0 + 20)], fill=(64, 89, 122), width=7)
            d.ellipse([x0 + 20, y0 + 20, x0 + 30, y0 + 30], fill=(64, 89, 122))
            d.ellipse([x1 - 30, y1 - 30, x1 - 20, y1 - 20], fill=(64, 89, 122))
        else:
            d.rectangle([x0, y0, x1, y1], fill=(242, 231, 204), outline=(185, 169, 136), width=3)
            d.line([(x0 + 8, y0 + 2), (x1 - 8, y0 + 2)], fill=(255, 248, 230), width=2)

def center(r, c):
    return (ox + c * cell + cell // 2, oy + r * cell + cell // 2)

# Beam path: source (2,0) E, lamp (2,1), mirror (2,2) '/', mirror (0,2) '\', lamp (0,0).
PATH = [(2, 0), (2, 1), (2, 2), (1, 2), (0, 2), (0, 1), (0, 0)]
pts = [center(r, c) for r, c in PATH]
# Glow layer for the beam.
beam = Image.new("RGBA", (W, H), (0, 0, 0, 0))
bd = ImageDraw.Draw(beam)
for a, wdt in [(60, 78), (110, 46), (200, 22), (255, 8)]:
    bd.line(pts, fill=(255, 211, 122, a), width=wdt, joint="curve")
    for p in pts:
        bd.ellipse([p[0] - wdt // 2, p[1] - wdt // 2, p[0] + wdt // 2, p[1] + wdt // 2], fill=(255, 211, 122, a))
beam = beam.filter(ImageFilter.GaussianBlur(6))
img = Image.alpha_composite(img.convert("RGBA"), beam).convert("RGB")
d = ImageDraw.Draw(img)
d.line(pts, fill=(255, 227, 150), width=14, joint="curve")
for p in pts:
    d.ellipse([p[0] - 7, p[1] - 7, p[0] + 7, p[1] + 7], fill=(255, 243, 204))

# Lamps.
def draw_lamp(r, c, rad=38):
    mx, my = center(r, c)
    d.ellipse([mx - rad - 16, my - rad - 16, mx + rad + 16, my + rad + 16], fill=(255, 220, 120, 90))
    d.ellipse([mx - rad, my - rad, mx + rad, my + rad], fill=(90, 56, 24))
    d.ellipse([mx - rad + 5, my - rad + 5, mx + rad - 5, my + rad - 5], fill=(200, 135, 58))
    d.ellipse([mx - rad + 13, my - rad + 13, mx + rad - 13, my + rad - 13], fill=(255, 217, 107))
    d.ellipse([mx - rad + 20, my - rad + 20, mx + rad - 20, my + rad - 20], fill=(255, 241, 189))
    d.ellipse([mx - 11, my - 11, mx + 1, my + 1], fill=(255, 255, 245))
    for k in range(4):
        ang = k * math.pi / 2 + math.pi / 4
        d.line([(mx + math.cos(ang) * (rad + 5), my + math.sin(ang) * (rad + 5)),
                (mx + math.cos(ang) * (rad + 20), my + math.sin(ang) * (rad + 20))], fill=(255, 217, 107), width=4)

draw_lamp(2, 1, 34)
draw_lamp(0, 0, 40)

# Mirrors.
def draw_mirror(r, c, ch, span=88):
    mx, my = center(r, c)
    s = span // 2
    if ch == "/":
        p1, p2 = (mx - s, my + s), (mx + s, my - s)
    else:
        p1, p2 = (mx - s, my - s), (mx + s, my + s)
    d.line([(p1[0] + 4, p1[1] + 5), (p2[0] + 4, p2[1] + 5)], fill=(0, 0, 0, 110), width=20)
    d.line([p1, p2], fill=(125, 83, 38), width=22)
    d.line([p1, p2], fill=(200, 135, 58), width=15)
    d.line([(p1[0] - 1, p1[1] - 1), (p2[0] - 1, p2[1] - 1)], fill=(255, 227, 164), width=5)
    d.ellipse([mx - 10, my - 10, mx + 10, my + 10], fill=(43, 26, 11))
    d.ellipse([mx - 6, my - 6, mx + 6, my + 6], fill=(255, 227, 164))

draw_mirror(2, 2, "/")
draw_mirror(0, 2, "\\")

# Emitter at (2,0), nozzle pointing east.
mx, my = center(2, 0)
d.ellipse([mx - 36, my - 36, mx + 36, my + 36], fill=(90, 56, 24))
d.ellipse([mx - 31, my - 31, mx + 31, my + 31], fill=(58, 42, 22))
d.ellipse([mx - 29, my - 29, mx + 29, my + 29], outline=(200, 135, 58), width=5)
d.rectangle([mx + 6, my - 10, mx + 44, my + 10], fill=(200, 135, 58))
d.ellipse([mx + 38, my - 9, mx + 54, my + 9], fill=(255, 227, 164))
d.polygon([(mx - 2, my - 16), (mx + 24, my), (mx - 2, my + 16)], fill=(255, 227, 164))

# Corner bolts.
for k in range(4):
    ang = k * math.pi / 2 + math.pi / 4
    bx = cx + math.cos(ang) * (R - 24)
    by = cy + math.sin(ang) * (R - 24)
    d.ellipse([bx - 10, by - 10, bx + 10, by + 10], fill=(90, 56, 24))
    d.ellipse([bx - 6, by - 6, bx + 6, by + 6], fill=(255, 227, 164))

# Title.
font_title = ImageFont.truetype(str(FONTS / "Lato-Black.ttf"), 88)
font_kick = ImageFont.truetype(str(FONTS / "ShareTechMono-Regular.ttf"), 38)
d.text((W // 2, 906), "THE CROOKED BEAM", font=font_title, fill=(242, 198, 109), anchor="mm")
d.rectangle([W // 2 - 200, 962, W // 2 + 200, 970], fill=(200, 135, 58))
d.text((W // 2, 54), "COMPILE ERRORS  /  VOLUME II", font=font_kick, fill=(143, 212, 216), anchor="mm")

img.save(OUT, "PNG")
print("wrote", OUT, img.size, img.mode)