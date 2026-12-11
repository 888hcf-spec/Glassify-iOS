#!/usr/bin/env python3
"""Glassify app icon: an original liquid-glass crystal on a deep navy ground.

Rendered at 2048x2048 and downscaled to 1024x1024 for smooth edges.
No brand elements; pure PIL drawing.
"""
import math
from PIL import Image, ImageDraw, ImageFilter, ImageOps

S = 2048
OUT = "/home/hatch/workspace/glassify/Sources/Assets.xcassets/AppIcon.appiconset/icon-1024.png"

# ---------- background: vertical gradient + radial glow ----------
bg = Image.new("RGB", (S, S))
top = (10, 14, 38)
bottom = (26, 22, 66)
for y in range(S):
    t = y / (S - 1)
    bg.paste(tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)), (0, y, S, y + 1))

glow = Image.new("L", (S, S), 0)
gd = ImageDraw.Draw(glow)
gd.ellipse([S * 0.08, S * 0.02, S * 0.92, S * 0.86], fill=110)
glow = glow.filter(ImageFilter.GaussianBlur(260))
glow_color = Image.new("RGB", (S, S), (64, 92, 220))
bg = Image.composite(glow_color, bg, glow)

img = bg.convert("RGBA")
cx, cy = S // 2, int(S * 0.50)

# ---------- crystal geometry: rounded diamond (rotated square) ----------
R = int(S * 0.335)          # half diagonal
corner = int(S * 0.085)     # corner rounding radius along each vertex
verts = [(cx, cy - R), (cx + R, cy), (cx, cy + R), (cx - R, cy)]  # top right bottom left

def rounded_diamond_points(verts, corner, steps=24):
    """Points of a diamond whose vertices are rounded with quadratic curves."""
    pts = []
    n = len(verts)
    for i in range(n):
        vx, vy = verts[i]
        px, py = verts[i - 1]
        nx, ny = verts[(i + 1) % n]
        # unit vectors toward neighbours
        def unit(ax, ay, bx, by):
            dx, dy = bx - ax, by - ay
            d = math.hypot(dx, dy)
            return dx / d, dy / d
        ux1, uy1 = unit(vx, vy, px, py)
        ux2, uy2 = unit(vx, vy, nx, ny)
        p1 = (vx + ux1 * corner, vy + uy1 * corner)
        p2 = (vx + ux2 * corner, vy + uy2 * corner)
        for s in range(steps + 1):
            t = s / steps
            x = (1 - t) ** 2 * p1[0] + 2 * (1 - t) * t * vx + t ** 2 * p2[0]
            y = (1 - t) ** 2 * p1[1] + 2 * (1 - t) * t * vy + t ** 2 * p2[1]
            pts.append((x, y))
    return pts

diamond = rounded_diamond_points(verts, corner)

# ---------- soft shadow ----------
shadow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
sd = ImageDraw.Draw(shadow)
sd.polygon([(x, y + int(S * 0.035)) for x, y in diamond], fill=(2, 4, 18, 170))
shadow = shadow.filter(ImageFilter.GaussianBlur(46))
img.alpha_composite(shadow)

# ---------- crystal body: diagonal cyan -> blue -> violet gradient ----------
grad = Image.linear_gradient("L").resize((S, S)).rotate(45, resample=Image.BICUBIC, expand=False)
# three-stop colour ramp
def ramp(v):
    stops = [(0.0, (125, 225, 255)), (0.5, (77, 124, 254)), (1.0, (155, 92, 255))]
    for i in range(len(stops) - 1):
        a, ca = stops[i]
        b, cb = stops[i + 1]
        if a <= v <= b:
            t = (v - a) / (b - a)
            return tuple(int(ca[j] + (cb[j] - ca[j]) * t) for j in range(3))
    return stops[-1][1]

lut_r, lut_g, lut_b = [], [], []
for v in range(256):
    r, g, b = ramp(v / 255.0)
    lut_r.append(r); lut_g.append(g); lut_b.append(b)
crystal_rgb = Image.merge("RGB", (grad.point(lut_r), grad.point(lut_g), grad.point(lut_b)))

mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).polygon(diamond, fill=255)
crystal = crystal_rgb.convert("RGBA")
crystal.putalpha(mask.point(lambda a: int(a * 0.92)))
img.alpha_composite(crystal)

# ---------- facets: translucent white / dark planes clipped to the crystal ----------
facets = Image.new("RGBA", (S, S), (0, 0, 0, 0))
fd = ImageDraw.Draw(facets)
top_v, right_v, bottom_v, left_v = verts
center = (cx, cy)
# upper-left facet (bright), upper-right facet (mid), lower facets (darker)
fd.polygon([top_v, center, left_v], fill=(255, 255, 255, 74))
fd.polygon([top_v, right_v, center], fill=(255, 255, 255, 34))
fd.polygon([left_v, center, bottom_v], fill=(20, 30, 90, 52))
fd.polygon([center, right_v, bottom_v], fill=(30, 16, 80, 74))
# inner smaller diamond, lighter core
inner_R = int(R * 0.46)
inner = rounded_diamond_points(
    [(cx, cy - inner_R), (cx + inner_R, cy), (cx, cy + inner_R), (cx - inner_R, cy)],
    int(corner * 0.5))
fd.polygon(inner, fill=(255, 255, 255, 46))
# facet seams
for v in verts:
    fd.line([v, center], fill=(255, 255, 255, 90), width=5)
facets.putalpha(Image.composite(facets.split()[3], Image.new("L", (S, S), 0), mask))
img.alpha_composite(facets)

# ---------- specular highlight: soft white streak near top-left edge ----------
hl = Image.new("RGBA", (S, S), (0, 0, 0, 0))
hd = ImageDraw.Draw(hl)
hd.ellipse([cx - R * 0.72, cy - R * 0.95, cx - R * 0.05, cy - R * 0.30], fill=(255, 255, 255, 150))
hl = hl.filter(ImageFilter.GaussianBlur(52))
hl.putalpha(Image.composite(hl.split()[3], Image.new("L", (S, S), 0), mask))
img.alpha_composite(hl)

# ---------- refraction edge: bright rim, brighter at top ----------
rim = Image.new("RGBA", (S, S), (0, 0, 0, 0))
rd = ImageDraw.Draw(rim)
rd.line(diamond + [diamond[0]], fill=(210, 240, 255, 200), width=7, joint="curve")
rim = rim.filter(ImageFilter.GaussianBlur(3))
img.alpha_composite(rim)

# ---------- sparkles ----------
sp = Image.new("RGBA", (S, S), (0, 0, 0, 0))
spd = ImageDraw.Draw(sp)
for (sx, sy, sr, alpha) in [(0.78, 0.20, 26, 210), (0.16, 0.72, 18, 150), (0.84, 0.66, 14, 120)]:
    x, y = S * sx, S * sy
    spd.polygon([(x, y - sr), (x + sr * 0.28, y - sr * 0.28), (x + sr, y),
                 (x + sr * 0.28, y + sr * 0.28), (x, y + sr),
                 (x - sr * 0.28, y + sr * 0.28), (x - sr, y),
                 (x - sr * 0.28, y - sr * 0.28)], fill=(255, 255, 255, alpha))
sp = sp.filter(ImageFilter.GaussianBlur(2))
img.alpha_composite(sp)

# ---------- downscale + save opaque ----------
final = img.convert("RGB").resize((1024, 1024), Image.LANCZOS)
final.save(OUT, "PNG")
print("saved", OUT, final.size)
