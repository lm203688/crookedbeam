#!/usr/bin/env python3
"""Build docs/contact_sheet.png from the 14 captures at 360x640."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_DIR = os.path.join(ROOT, "assets", "fonts")
F_BOLD = os.path.join(FONT_DIR, "Lato-Bold.ttf")
F_REG = os.path.join(FONT_DIR, "Lato-Regular.ttf")

BG = (10, 18, 32)
TEXT = (244, 236, 217)
GOLD = (242, 198, 109)
MUTED = (157, 177, 199)

SHOTS = [
    ("01_title.png", "01 / TITLE"),
    ("02_room_01_fresh.png", "02 / ROOM 01 FRESH"),
    ("03_room_04_mid.png", "03 / ROOM 04 AFTER ONE TURN"),
    ("04_room_04_solved.png", "04 / CLEAN BEAM"),
    ("05_room_16_gallery2.png", "05 / GALLERY II: ROOM 16"),
    ("06_room_46_gallery4.png", "06 / GALLERY IV: ROOM 46 7x7"),
    ("07_room_90_final.png", "07 / FINAL ROOM 90 8x8"),
    ("08_ledger_gallery2.png", "08 / THE PASS LEDGER"),
    ("09_codex_p1.png", "09 / OPTICS CODEX I"),
    ("10_codex_p2.png", "10 / OPTICS CODEX II"),
    ("11_optic_file.png", "11 / OPTIC FILE"),
    ("12_manual.png", "12 / HOW TO PLAY"),
    ("13_daily_lamp.png", "13 / DAILY LAMP 30 DEC"),
    ("14_settings.png", "14 / SETTINGS"),
]

COLS = 4
CELL_W, CELL_H = 360, 640
PAD = 26
CAP_H = 54


def main():
    rows = (len(SHOTS) + COLS - 1) // COLS
    head_h = 118
    W = PAD + COLS * (CELL_W + PAD)
    H = head_h + rows * (CELL_H + CAP_H + PAD) + PAD
    sheet = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    fb = ImageFont.truetype(F_BOLD, 34)
    fr = ImageFont.truetype(F_REG, 20)
    title = "COMPILE ERRORS: THE CROOKED BEAM  /  M2 CAPTURE SHEET"
    tw = d.textlength(title, font=fb)
    d.text(((W - tw) / 2, 32), title, font=fb, fill=TEXT)
    sub = "14 captures at 360x640  /  Godot 4.8  /  90 rooms + 365 daily lamps  /  English only"
    sw = d.textlength(sub, font=fr)
    d.text(((W - sw) / 2, 78), sub, font=fr, fill=GOLD)
    for i, (name, cap) in enumerate(SHOTS):
        r, c = divmod(i, COLS)
        x = PAD + c * (CELL_W + PAD)
        y = head_h + r * (CELL_H + CAP_H + PAD)
        im = Image.open(os.path.join(ROOT, "shots", name)).convert("RGB")
        sheet.paste(im, (x, y))
        d.rectangle([x - 1, y - 1, x + CELL_W, y + CELL_H], outline=(120, 96, 54))
        cw = d.textlength(cap, font=fr)
        d.text((x + (CELL_W - cw) / 2, y + CELL_H + 14), cap, font=fr, fill=MUTED)
    out = os.path.join(ROOT, "docs", "contact_sheet.png")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    sheet.save(out)
    print("wrote", out, sheet.size)


if __name__ == "__main__":
    main()