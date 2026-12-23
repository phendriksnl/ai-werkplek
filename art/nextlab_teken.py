"""Genereer NextLAB-artwork: 4K-achtergrond + BIOS/EFI boot-splashes.

Uitvoeren:
    uv run --offline --with pillow python art/nextlab_teken.py
"""
from math import cos, hypot, pi, sin
from pathlib import Path
from random import Random
from PIL import Image, ImageDraw, ImageFont

HIER = Path(__file__).resolve().parent
FONT_BOLD_PATH = "/nix/store/71ypi9h92rrm0dnj3ag4vxpfmmrgxfaa-dejavu-fonts-2.37/share/fonts/truetype/DejaVuSans-Bold.ttf"
FONT_REG_PATH = "/nix/store/71ypi9h92rrm0dnj3ag4vxpfmmrgxfaa-dejavu-fonts-2.37/share/fonts/truetype/DejaVuSans.ttf"


def laad_font(pad, grootte):
    try:
        return ImageFont.truetype(pad, grootte)
    except OSError:
        return ImageFont.load_default()


def basis_gradiënt(w, h, cx_frac=0.68, cy_frac=0.46):
    # Snel via lage resolutie + bicubic opschalen
    lw, lh = max(160, w // 8), max(90, h // 8)
    img = Image.new("RGB", (lw, lh))
    cx, cy = lw * cx_frac, lh * cy_frac
    rmax = hypot(lw, lh) * 0.62
    for y in range(lh):
        for x in range(lw):
            d1 = max(0.0, 1.0 - hypot(x - cx, y - cy) / rmax) ** 2.1
            d2 = max(0.0, 1.0 - hypot(x - lw * 0.25, y - lh * 0.78) / (rmax * 0.85)) ** 2.4
            r = min(255, int(6 + d1 * 18 + d2 * 38))
            g = min(255, int(11 + d1 * 48 + d2 * 16))
            b = min(255, int(22 + d1 * 96 + d2 * 72))
            img.putpixel((x, y), (r, g, b))
    return img.resize((w, h), Image.Resampling.BICUBIC)


def teken_raster_en_golven(d, w, h, seed=42, schaal=1.0):
    rng = Random(seed)
    stap = max(40, int(120 * schaal))
    for x in range(0, w, stap):
        d.line([(x, 0), (x, h)], fill=(20, 44, 78), width=1)
    for y in range(0, h, stap):
        d.line([(0, y), (w, y)], fill=(20, 44, 78), width=1)

    # Subtiele ster-/knooppuntjes
    for _ in range(int(420 * schaal)):
        x, y = rng.randrange(w), rng.randrange(h)
        r = max(1, int(rng.choice([1, 2, 2.5]) * schaal))
        kl = rng.choice([(38, 72, 118), (20, 180, 210), (140, 100, 230)])
        d.ellipse((x - r, y - r, x + r, y + r), fill=kl)

    # Oscilloscoop / RF-golven
    for idx, (kl, amp, freq, phase, dikte) in enumerate([
        ((20, 231, 253), 0.085, 2.6, 0.0, max(2, int(4 * schaal))),
        ((167, 125, 255), 0.065, 1.9, 1.2, max(2, int(3 * schaal))),
        ((34, 106, 198), 0.045, 3.8, 2.4, max(1, int(2 * schaal))),
    ]):
        pts = []
        y0 = h * (0.50 + (idx - 1) * 0.03)
        for x in range(0, w + 12, max(8, int(14 * schaal))):
            nx = x / w
            # Omhullende sterker aan de rechterkant
            env = 0.25 + 0.75 * (nx ** 1.15)
            y = y0 + sin(nx * pi * 2 * freq + phase) * h * amp * env
            y += sin(nx * pi * 2 * (freq * 3.1) + idx) * h * 0.015 * env
            pts.append((x, y))
        d.line(pts, fill=kl, width=dikte)


def teken_embleem(d, cx, cy, R, dikte=10):
    hex_pts = []
    for i in range(6):
        a = -pi / 2 + i * (pi / 3)
        hex_pts.append((cx + cos(a) * R, cy + sin(a) * R))
    d.polygon(hex_pts, fill=(9, 19, 36), outline=(20, 231, 253), width=dikte)

    # Tweede binnen-zeshoek in violet
    inner = []
    for i in range(6):
        a = -pi / 2 + i * (pi / 3)
        inner.append((cx + cos(a) * R * 0.84, cy + sin(a) * R * 0.84))
    d.polygon(inner, outline=(167, 125, 255), width=max(2, dikte // 2))

    # Gestileerde 'N'
    nx0, nx1 = cx - R * 0.42, cx + R * 0.42
    ny0, ny1 = cy - R * 0.36, cy + R * 0.36
    n_pts = [(nx0, ny1), (nx0, ny0), (cx + R * 0.16, ny1), (nx1, ny0)]
    d.line(n_pts, fill=(20, 231, 253), width=max(4, int(dikte * 1.25)), joint="curve")

    # Oscilloscoop-puls dwars door de zeshoek
    p_pts = [
        (cx - R * 0.68, cy),
        (cx - R * 0.32, cy),
        (cx - R * 0.18, cy - R * 0.24),
        (cx + R * 0.04, cy + R * 0.26),
        (cx + R * 0.22, cy - R * 0.10),
        (cx + R * 0.36, cy),
        (cx + R * 0.68, cy),
    ]
    d.line(p_pts, fill=(186, 255, 255), width=max(2, int(dikte * 0.55)), joint="curve")
    for (px, py), kl in [((nx0, ny0), (186, 255, 255)), ((nx1, ny0), (229, 212, 255))]:
        pr = max(4, int(dikte * 0.85))
        d.ellipse((px - pr, py - pr, px + pr, py + pr), fill=kl)


def maak_wallpaper():
    w, h = 3840, 2160
    img = basis_gradiënt(w, h)
    d = ImageDraw.Draw(img)
    teken_raster_en_golven(d, w, h, seed=23, schaal=1.0)

    # Embleem rechts-midden, rustige ruimte links voor bureaubladpictogrammen
    cx, cy = int(w * 0.67), int(h * 0.45)
    teken_embleem(d, cx, cy, 370, dikte=12)

    # Strak woordmerk rechtsonder het embleem
    f_titel = laad_font(FONT_BOLD_PATH, 168)
    f_sub = laad_font(FONT_REG_PATH, 44)
    d.text((cx, cy + 470), "NextLAB", fill=(232, 244, 255), font=f_titel, anchor="mm")
    d.text((cx, cy + 585), "AI · Embedded · Radio · NixOS", fill=(140, 195, 232), font=f_sub, anchor="mm")

    uit = HIER / "NextLAB.jpg"
    img.save(uit, quality=94, subsampling=0)
    print(f"gemaakt: {uit} ({w}x{h})")


def maak_boot(naam, w, h):
    img = basis_gradiënt(w, h, cx_frac=0.5, cy_frac=0.16)
    d = ImageDraw.Draw(img)
    schaal = w / 3840
    # Subtiel raster
    stap = max(40, int(w / 18))
    for x in range(0, w, stap):
        d.line([(x, 0), (x, h)], fill=(18, 36, 64), width=1)
    for y in range(0, h, stap):
        d.line([(0, y), (w, y)], fill=(18, 36, 64), width=1)

    # Subtiele onderlijn in cyaan & violet
    d.line([(0, h - 6), (w // 2, h - 6)], fill=(20, 231, 253), width=6)
    d.line([(w // 2, h - 6), (w, h - 6)], fill=(167, 125, 255), width=6)

    # Klein embleem + titel bovenaan zodat het bootmenu middenin vrij blijft
    em_r = max(24, int(h * 0.055))
    cx = int(w * 0.5) - int(w * 0.09)
    cy = int(h * 0.11)
    teken_embleem(d, cx, cy, em_r, dikte=max(2, int(em_r * 0.11)))
    f_t = laad_font(FONT_BOLD_PATH, max(24, int(h * 0.068)))
    f_s = laad_font(FONT_REG_PATH, max(12, int(h * 0.025)))
    d.text((cx + em_r + 22, cy - int(h * 0.012)), "NextLAB", fill=(235, 246, 255), font=f_t, anchor="lm")
    d.text((cx + em_r + 24, cy + int(h * 0.036)), "AI-werkplek · NixOS Live", fill=(140, 195, 232), font=f_s, anchor="lm")

    uit = HIER / naam
    img.save(uit, optimize=True)
    print(f"gemaakt: {uit} ({w}x{h})")


if __name__ == "__main__":
    maak_wallpaper()
    maak_boot("nextlab-boot-bios.png", 800, 600)
    maak_boot("nextlab-boot-efi.png", 1280, 720)
