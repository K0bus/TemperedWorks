#!/usr/bin/env python3
"""Generate every TemperedWorks texture (Art/*.tga) plus a preview sheet.

Original artwork, drawn procedurally with Pillow (no game assets). Run from anywhere:

    python3 -I Tools/build_art.py [--out Art] [--preview Tools/art/preview.png]

TGA is written uncompressed 32-bit; sizes are powers of two where the client needs it
(9-slice frames, tiles). Banners/wordmark are 256x64 / 512x64 which the client accepts.
"""
import argparse
import math
import os

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

SS = 4  # supersampling factor
AMBER = (255, 176, 0)       # color-amber-primary
GOLD_HI = (255, 196, 64)
GOLD = (200, 142, 35)       # color-gold-muted
GOLD_LO = (120, 84, 20)
SAND = (238, 214, 165)
SLATE = (18, 19, 23)
EMBER = (255, 128, 64)

FONT_BOLD = "/usr/share/fonts/stix-fonts/STIXTwoText-Bold.otf"


# Steel theme: every texture is derived from the Forge one by moving the amber/orange hues to blue and calming the
# saturation; greys, greens and reds are left alone. (Banners, glyphs and icons are shared by both themes.)
def to_steel(img):
    rgb = img.convert("RGB").convert("HSV")
    h, sat, v = (np.asarray(ch, dtype=np.int16) for ch in rgb.split())
    band = (h >= 4) & (h <= 40) & (sat > 40)
    h = np.where(band, (h + 122) % 256, h)
    sat = np.where(band, sat * 0.62, sat)
    out = Image.merge("HSV", [Image.fromarray(x.astype(np.uint8)) for x in (h, sat, v)]).convert("RGB")
    out.putalpha(img.getchannel("A"))
    return out


# Textures that follow the accent colour: grey copies in Art/mono/, tinted with SetVertexColor at runtime (Theme.Slice / Theme.Tint).
ACCENT_ART = ("frame", "panel", "panel_hover", "button", "button_hover", "button_primary", "button_primary_hover",
              "side_tab", "side_tab_hover", "side_tab_active", "card_frame", "card_frame_hover", "hud_border",
              "divider", "logo", "logo_small", "wordmark", "minimap", "tab_glow", "skin_forge_ring", "hearth_badge",
              "skin_forge_unit", "skin_forge_bar", "skin_forge_chat", "unit_ring", "unit_ring_elite", "unit_level", "recap_ring")


def to_mono(img):
    """Grey copy for runtime tinting: luminance with a gain so the Forge gold (~0.58) lands near 0.85 and highlights clamp to 1."""
    a = np.asarray(img.convert("RGBA"), dtype=np.float32)
    lum = (a[..., 0] * 0.299 + a[..., 1] * 0.587 + a[..., 2] * 0.114) * 1.45
    g = np.clip(lum, 0, 255).astype(np.uint8)
    return Image.fromarray(np.dstack([g, g, g, a[..., 3].astype(np.uint8)]), "RGBA")


THEME_ART = ("bg_slate", "vignette", "glow", "frame", "window_bg", "hud_bg", "hud_border", "side_tab", "side_tab_hover",
             "side_tab_active", "panel", "panel_hover", "button", "button_hover", "button_primary", "button_primary_hover",
             "bar_bg", "bar_fill", "divider", "zone_sep", "bag_ring", "hearth_badge", "logo", "logo_small", "wordmark",
             "minimap", "card_frame", "card_frame_hover", "tab_glow", "book_medallion",
             "skin_forge_bar", "skin_forge_unit", "skin_forge_chat", "skin_forge_ring",
             "unit_bar", "unit_mask", "unit_mask_inv", "unit_ring", "unit_ring_elite", "unit_ring_rare", "unit_level", "unit_dragon", "recap_ring",
             "bar_smooth", "bar_glass", "bar_stripe", "bar_brushed", "die20",
             "feather_disc", "feather_square", "feather_ink", "feather_side", "feather_octagon", "feather_soft")


# ---------------------------------------------------------------- helpers
def vgrad(w, h, top, bot, alpha=255):
    t = np.linspace(0, 1, h)[:, None, None]
    arr = np.array(top, float) * (1 - t) + np.array(bot, float) * t
    arr = np.repeat(arr, w, axis=1)
    a = np.full((h, w, 1), alpha, float)
    return Image.fromarray(np.concatenate([arr, a], 2).astype(np.uint8), "RGBA")


def hgrad(w, h, left, right):
    return vgrad(h, w, left, right).rotate(90, expand=True).transpose(Image.FLIP_TOP_BOTTOM) \
        if False else Image.fromarray(
            np.concatenate([
                (np.array(left, float) * (1 - np.linspace(0, 1, w)[None, :, None])
                 + np.array(right, float) * np.linspace(0, 1, w)[None, :, None]).repeat(h, 0),
                np.full((h, w, 1), 255, float)], 2).astype(np.uint8), "RGBA")


def vgrad_a(w, h, top, bot):
    """Vertical gradient between two RGBA tuples (alpha interpolated too)."""
    t = np.linspace(0, 1, h)[:, None, None]
    arr = np.array(top, float) * (1 - t) + np.array(bot, float) * t
    arr = np.repeat(arr, w, axis=1)
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def rrect(size, inset, radius, fill=255):
    """Mask of a rounded rectangle inset by `inset` px (all in supersampled pixels)."""
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle((inset, inset, size[0] - inset - 1, size[1] - inset - 1), radius=radius, fill=fill)
    return m


def ring(size, inset, radius, width):
    """Rounded-rect outline mask (outer edge at `inset`, `width` thick)."""
    return ImageChops.subtract(rrect(size, inset, radius), rrect(size, inset + width, max(0, radius - width)))


def through(mask, fill):
    """Fill image visible only where mask is set (keeps colour at the edges: no dark fringe)."""
    out = fill.copy()
    out.putalpha(ImageChops.multiply(fill.getchannel("A"), mask))
    return out


def mask_of(size):
    m = Image.new("L", size, 0)
    return m, ImageDraw.Draw(m)


def down(img, size):
    return img.resize(size, Image.LANCZOS)


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, format="TGA")


def radial(w, h, cx, cy, r, inner, outer):
    ys, xs = np.mgrid[0:h, 0:w]
    d = np.clip(np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) / r, 0, 1)[..., None]
    arr = np.array(inner, float) * (1 - d) + np.array(outer, float) * d
    return Image.fromarray(arr.astype(np.uint8), "RGBA")


def rot(px, py, ang):
    a = math.radians(ang)
    return px * math.cos(a) - py * math.sin(a), px * math.sin(a) + py * math.cos(a)


def rect_poly(cx, cy, w, h, ang=0, off=(0, 0)):
    ox, oy = rot(off[0], off[1], ang)
    pts = []
    for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
        x, y = rot(sx * w / 2, sy * h / 2, ang)
        pts.append((cx + ox + x, cy + oy + y))
    return pts


def wrap_blur(arr, k):
    out = arr.copy()
    for ax in (0, 1):
        acc = np.zeros_like(out)
        for s in range(-k, k + 1):
            acc += np.roll(out, s, axis=ax)
        out = acc / (2 * k + 1)
    return out


def nine_slice(tex, w, h, m):
    tw, th = tex.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    xs_src = [0, m, tw - m, tw]
    ys_src = [0, m, th - m, th]
    xs_dst = [0, m, w - m, w]
    ys_dst = [0, m, h - m, h]
    for j in range(3):
        for i in range(3):
            part = tex.crop((xs_src[i], ys_src[j], xs_src[i + 1], ys_src[j + 1]))
            size = (xs_dst[i + 1] - xs_dst[i], ys_dst[j + 1] - ys_dst[j])
            if size[0] > 0 and size[1] > 0:
                out.paste(part.resize(size, Image.BILINEAR), (xs_dst[i], ys_dst[j]))
    return out


# ---------------------------------------------------------------- backgrounds
def make_slate(size=256):
    rng = np.random.default_rng(7)
    fine = rng.normal(0, 3.2, (size, size))
    low = wrap_blur(rng.normal(0, 14, (size, size)), 9)
    brush = wrap_blur(rng.normal(0, 22, (size, size)), 1)
    streak = np.zeros((size, size))
    for s in range(-22, 23):  # long horizontal brushing
        streak += np.roll(brush, s, axis=1)
    streak /= 45
    lum = fine + low * 0.5 + streak * 0.9
    base = np.array([19, 20, 25], float)
    arr = base[None, None, :] + lum[..., None] * np.array([1.0, 1.0, 1.1])
    arr = np.clip(arr, 0, 255)
    a = np.full((size, size, 1), 255.0)
    return Image.fromarray(np.concatenate([arr, a], 2).astype(np.uint8), "RGBA")


def make_vignette(size=256):
    ys, xs = np.mgrid[0:size, 0:size]
    d = np.sqrt(((xs - size / 2) / (size / 2)) ** 2 + ((ys - size / 2) / (size / 2)) ** 2) / 1.2
    a = np.clip((d - 0.45) / 0.55, 0, 1) ** 1.6 * 200
    arr = np.zeros((size, size, 4), np.uint8)
    arr[..., 3] = a.astype(np.uint8)
    return Image.fromarray(arr, "RGBA")


def make_glow(size=64):
    ys, xs = np.mgrid[0:size, 0:size]
    d = np.sqrt((xs - size / 2 + .5) ** 2 + (ys - size / 2 + .5) ** 2) / (size / 2)
    a = np.clip(1 - d, 0, 1) ** 2 * 255
    arr = np.zeros((size, size, 4), np.uint8)
    arr[..., 0], arr[..., 1], arr[..., 2], arr[..., 3] = 240, 200, 100, a.astype(np.uint8)
    return Image.fromarray(arr, "RGBA")


def make_die20(size=48):
    """A d20 seen from the front: a hexagon outline with the inner triangle and the edges joining them, lit from the top. White-grey so
    the runtime colour tints it; the number is a text drawn over it."""
    S = size * SS
    layer = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    cx = cy = S / 2
    R = S * 0.46
    outer = [(cx + R * math.sin(math.radians(a)), cy - R * math.cos(math.radians(a))) for a in range(0, 360, 60)]
    r = R * 0.52
    inner = [(cx + r * math.sin(math.radians(a)), cy - r * math.cos(math.radians(a))) for a in (0, 120, 240)]
    body = vgrad(S, S, (255, 255, 255), (150, 150, 150))
    mask = Image.new("L", (S, S), 0)
    ImageDraw.Draw(mask).polygon(outer, fill=255)
    layer.paste(body, (0, 0), mask)
    d = ImageDraw.Draw(layer)
    for i, (x, y) in enumerate(inner):                       # edges: each inner corner to the two nearest outer corners
        for o in (outer[(2 * i) % 6], outer[(2 * i + 1) % 6], outer[(2 * i - 1) % 6]):
            d.line((x, y, o[0], o[1]), fill=(60, 60, 70, 150), width=max(1, SS))
    d.polygon(inner, outline=(40, 40, 50, 200), width=max(1, SS))
    d.line(outer + [outer[0]], fill=(30, 30, 40, 230), width=max(2, int(1.5 * SS)))
    return down(layer, (size, size))


# ---------------------------------------------------------------- frames
def make_window_bg():
    """128x128 window fill (opaque; the addon applies the user's opacity at runtime), 9-slice margin 32."""
    W = 128 * SS
    R = 22 * SS
    fill = vgrad(W, W, (30, 27, 24), (13, 13, 15))
    return down(through(rrect((W, W), 4 * SS, R - SS), fill), (128, 128))


def make_hud_bg():
    """64x64 opaque fill for on-screen widgets (margin 12, radius 10); the addon sets its opacity at runtime."""
    W = 64 * SS
    return down(through(rrect((W, W), SS, 9 * SS), vgrad(W, W, (31, 27, 23), (20, 18, 16))), (64, 64))


def make_hud_border():
    """64x64 matching hairline border (margin 12): amber, with a faint top highlight."""
    W = 64 * SS
    layer = through(ring((W, W), 0, 10 * SS, SS), vgrad_a(W, W, (170, 122, 34, 255), (110, 80, 24, 255)))
    layer.alpha_composite(through(ring((W, W), SS, 9 * SS, SS), vgrad_a(W, W, (255, 220, 140, 40), (255, 220, 140, 0))))
    return down(layer, (64, 64))


def make_bar_fill():
    """White-ish so the runtime vertex colour tints it."""
    W, H = 64 * SS, 16 * SS
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    m, d = mask_of((W, H))
    d.rounded_rectangle((0, 0, W - 1, H - 1), radius=3 * SS, fill=255)
    layer.alpha_composite(through(m, vgrad(W, H, (255, 255, 255), (150, 150, 150))))
    hl = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ImageDraw.Draw(hl).line((3 * SS, 2 * SS, W - 3 * SS, 2 * SS), fill=(255, 255, 255, 110), width=SS)
    layer.alpha_composite(hl)
    return down(layer, (64, 16))


DIVIDER_W = 1024


def make_divider():
    """Thin amber line fading out at both ends."""
    W, H = DIVIDER_W * SS, 16 * SS
    t = np.linspace(-1, 1, W)
    fade = np.clip(1 - np.abs(t) ** 2.2, 0, 1)
    line = np.zeros((H, W), float)
    line[H // 2 - SS // 2: H // 2 + SS // 2 + 1, :] = 255
    a = (line * fade[None, :] * 0.8).astype(np.uint8)
    return down(through(Image.fromarray(a, "L"), Image.new("RGBA", (W, H), GOLD + (255,))), (DIVIDER_W, 16))


ZONE_SEP = (768, 24)


def make_zone_sep():
    """Separator under the zone name: amber hairline fading out at both ends, a gap and a small diamond in the middle."""
    w, h = ZONE_SEP
    W, H = w * SS, h * SS
    t = np.linspace(-1, 1, W)
    fade = np.clip(1 - np.abs(t) ** 1.8, 0, 1)
    line = np.zeros((H, W), float)
    line[H // 2 - SS: H // 2 + SS, :] = 255
    gap = 20 * SS / (W / 2)          # 20 px each side of the centre stays empty
    line[:, np.abs(t) < gap] = 0
    a = Image.fromarray((line * fade[None, :] * 0.85).astype(np.uint8), "L")
    d = ImageDraw.Draw(a)
    cx, cy, r = W // 2, H // 2, 8 * SS
    d.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=255)
    r2 = 3 * SS                        # a darker core so the diamond reads as an ornament, not a blob
    core = Image.new("L", (W, H), 0)
    ImageDraw.Draw(core).polygon([(cx, cy - r2), (cx + r2, cy), (cx, cy + r2), (cx - r2, cy)], fill=110)
    a = Image.fromarray(np.clip(np.asarray(a, float) - np.asarray(core, float), 0, 255).astype(np.uint8), "L")
    return down(through(a, Image.new("RGBA", (W, H), GOLD + (255,))), (w, h))


def make_bag_ring(size=128):
    """Round ring around a bag icon: light (tinted in game per bag type), thin dark inner edge so the icon sits in a socket."""
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S]
    d = np.hypot(xs - S / 2 + 0.5, ys - S / 2 + 0.5) / (S / 2)
    ring = ((d <= 0.97) & (d >= 0.86)).astype(float)
    inner = ((d < 0.86) & (d >= 0.80)).astype(float) * 0.55       # dark lip inside the ring
    light = 235 - 55 * (ys / S)                                      # lit from the top
    rgb = np.where(ring > 0, light, 0)
    a = np.clip(ring * 255 + inner * 255, 0, 255)
    img = np.dstack([rgb, rgb, rgb, a]).astype(np.uint8)
    return down(Image.fromarray(img, "RGBA"), (size, size))


def make_hearth_badge(size=64):
    """Round badge for the minimap's hearthstone button: dark disc with a lit bronze-to-gold ring, like the minimap's own
    ornaments. The glyph (Icon/hearth) is drawn on top in game."""
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S]
    d = np.hypot(xs - S / 2 + 0.5, ys - S / 2 + 0.5) / (S / 2)
    t = ys / S                                                       # lit from the top
    ring = ((d <= 0.98) & (d >= 0.80)).astype(float)
    disc = (d < 0.80).astype(float)
    r = np.where(ring > 0, 255 - 115 * t, 30 - 14 * d)
    g = np.where(ring > 0, 196 - 96 * t, 26 - 12 * d)
    b = np.where(ring > 0, 64 - 38 * t, 22 - 10 * d)
    rim = ((d < 0.80) & (d >= 0.74)).astype(float) * 0.35           # soft inner shadow under the ring
    a = np.clip((ring + disc) * 255, 0, 255)
    r, g, b = r * (1 - rim * 0.5), g * (1 - rim * 0.5), b * (1 - rim * 0.5)
    img = np.dstack([r, g, b, a]).clip(0, 255).astype(np.uint8)
    return down(Image.fromarray(img, "RGBA"), (size, size))


def make_book_medallion(size=72):
    """Round embossed medallion for the spell book's corner: bevelled bronze-to-gold ring (lit from the top left), eight rivets,
    a dark domed disc and an open gilded book with a spark above it."""
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S].astype(float)
    dx, dy = xs - S / 2 + 0.5, ys - S / 2 + 0.5
    d = np.hypot(dx, dy) / (S / 2)
    ang = np.arctan2(dy, dx)
    light = np.cos(ang + 2.356)                       # +1 towards the top left
    outer = (d >= 0.88) & (d <= 0.98)
    inner = (d >= 0.78) & (d < 0.88)
    t = ys / S
    base = np.stack([255 - 95 * t, 200 - 100 * t, 78 - 44 * t], -1)
    k = np.where(outer, 1 + 0.30 * light, np.where(inner, 1 - 0.38 * light, 1))   # convex outside, hollow inside
    ring_rgb = np.clip(base * k[..., None], 0, 255)
    edge = ((d > 0.955) & (d <= 0.98))[..., None] * 0.55                           # dark outer edge
    ring_rgb = ring_rgb * (1 - edge)
    dome = np.clip(d / 0.78, 0, 1)
    disc_rgb = np.stack([58 - 40 * dome ** 2, 46 - 32 * dome ** 2, 36 - 26 * dome ** 2], -1) + 18 * np.clip(-light, 0, 1)[..., None] * (dome[..., None] ** 3)
    rgb = np.where((d < 0.78)[..., None], disc_rgb, ring_rgb)
    a = (d <= 0.98).astype(float) * 255
    img = Image.fromarray(np.dstack([rgb, a]).clip(0, 255).astype(np.uint8), "RGBA")
    dr = ImageDraw.Draw(img)
    for i in range(8):                                  # rivets on the ring
        th = i * np.pi / 4 + np.pi / 8
        cx, cy, rr = S / 2 + np.cos(th) * 0.93 * S / 2, S / 2 + np.sin(th) * 0.93 * S / 2, 0.028 * S
        dr.ellipse((cx - rr, cy - rr, cx + rr, cy + rr), fill=(255, 226, 140, 255))
        dr.ellipse((cx - rr * 0.5, cy - rr * 0.5 + rr * 0.3, cx + rr * 0.6, cy + rr * 0.6 + rr * 0.3), fill=(120, 80, 30, 120))
    P = lambda pts: [(x * S, y * S) for x, y in pts]
    dr.polygon(P([(0.50, 0.44), (0.22, 0.37), (0.22, 0.71), (0.50, 0.78), (0.78, 0.71), (0.78, 0.37)]), fill=(96, 62, 24, 255))      # cover
    dr.polygon(P([(0.50, 0.41), (0.25, 0.34), (0.25, 0.66), (0.50, 0.73)]), fill=(238, 210, 150, 255))                                # left page
    dr.polygon(P([(0.50, 0.41), (0.75, 0.34), (0.75, 0.66), (0.50, 0.73)]), fill=(214, 178, 108, 255))                                # right page
    for j in range(4):                                  # text lines
        y0 = 0.42 + j * 0.055
        dr.line(P([(0.30, y0 - 0.06 + 0.012 * j), (0.46, y0 + 0.001)]), fill=(120, 84, 40, 255), width=int(0.012 * S))
        dr.line(P([(0.54, y0 + 0.001), (0.70, y0 - 0.06 + 0.012 * j)]), fill=(110, 76, 34, 255), width=int(0.012 * S))
    dr.line(P([(0.50, 0.41), (0.50, 0.73)]), fill=(90, 58, 22, 255), width=int(0.018 * S))                                                # spine
    sx, sy, r1, r2 = 0.5 * S, 0.25 * S, 0.075 * S, 0.02 * S                                                                              # spark
    dr.polygon([(sx, sy - r1), (sx + r2, sy - r2), (sx + r1, sy), (sx + r2, sy + r2), (sx, sy + r1), (sx - r2, sy + r2), (sx - r1, sy), (sx - r2, sy - r2)], fill=(255, 222, 120, 255))
    return down(img, (size, size))


def make_tab_glow():
    w, h = 128, 32
    ys = np.linspace(1, 0, h)[:, None]
    xs = np.clip(1 - np.abs(np.linspace(-1, 1, w))[None, :] ** 3, 0, 1)
    a = (ys ** 2 * xs * 120).astype(np.uint8)
    arr = np.zeros((h, w, 4), np.uint8)
    arr[..., 0], arr[..., 1], arr[..., 2], arr[..., 3] = 255, 176, 0, a
    return Image.fromarray(arr, "RGBA")


# ---------------------------------------------------------------- logo
ANVIL = [(215, 455), (330, 425), (790, 425), (790, 490), (690, 500), (640, 540), (640, 640),
         (720, 680), (720, 745), (300, 745), (300, 680), (380, 640), (380, 540), (330, 500), (250, 490)]


def star4(cx, cy, r1, r2, n=4, rot0=-90):
    pts = []
    for i in range(n * 2):
        r = r1 if i % 2 == 0 else r2
        a = math.radians(rot0 + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def make_logo(out=256):
    """TW monogram: dark disc, gold ring with studs, serif T and W sharing a stroke, a tempering spark above."""
    W = 1024
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    c = W // 2
    disc = radial(W, W, c, 700, 520, (86, 42, 24, 255), (16, 17, 22, 255))
    m, d = mask_of((W, W))
    d.ellipse((c - 436, c - 436, c + 436, c + 436), fill=255)
    img.alpha_composite(through(m, disc))
    # letters: T and W side by side, overlapped by a few px so they read as one mark
    font = ImageFont.truetype(FONT_BOLD, 450)
    lm, ld = mask_of((W, W))
    wT, wW = font.getlength("T"), font.getlength("W")
    overlap = 34
    x0 = c - (wT + wW - overlap) / 2
    ld.text((x0, 560), "T", font=font, fill=255, anchor="ls")
    ld.text((x0 + wT - overlap, 560), "W", font=font, fill=255, anchor="ls")
    # centre the ink (not the font box) on the disc: the glyph metrics leave it off-centre
    x1, y1, x2, y2 = lm.getbbox()
    lm = ImageChops.offset(lm, c - (x1 + x2) // 2, c + 25 - (y1 + y2) // 2)
    x1, y1, x2, y2 = lm.getbbox()
    outline = lm.filter(ImageFilter.MaxFilter(21))
    img.alpha_composite(through(ImageChops.multiply(outline, m), Image.new("RGBA", (W, W), (14, 14, 18, 255))))
    img.alpha_composite(through(ImageChops.multiply(lm, m), vgrad(W, W, GOLD_HI, GOLD_LO)))
    # top highlight on the letters
    hm = ImageChops.multiply(lm, Image.fromarray((np.arange(W)[:, None] < y1 + (y2 - y1) * 0.3).astype(np.uint8).repeat(W, 1) * 255))
    img.alpha_composite(through(ImageChops.multiply(hm, m), Image.new("RGBA", (W, W), (255, 240, 190, 90))))
    # quench line under the letters
    qm, qd = mask_of((W, W))
    qd.polygon([(c - 270, y2 + 20), (c + 270, y2 + 20), (c + 230, y2 + 40), (c - 230, y2 + 40)], fill=255)
    img.alpha_composite(through(ImageChops.multiply(qm, m), vgrad(W, W, GOLD_HI, GOLD_LO)))
    # spark
    glow = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    gm, gd = mask_of((W, W))
    gd.polygon(star4(c, 262, 96, 15), fill=255)
    glow.alpha_composite(through(gm.filter(ImageFilter.GaussianBlur(22)), Image.new("RGBA", (W, W), EMBER + (255,))))
    img.alpha_composite(glow)
    sm, sd = mask_of((W, W))
    sd.polygon(star4(c, 262, 90, 13), fill=255)
    sd.polygon(star4(c + 120, 300, 26, 5), fill=255)
    img.alpha_composite(through(sm, vgrad(W, W, (255, 236, 170), (255, 140, 60))))
    # rings
    rm, rd = mask_of((W, W))
    rd.ellipse((c - 480, c - 480, c + 480, c + 480), fill=255)
    rd.ellipse((c - 440, c - 440, c + 440, c + 440), fill=0)
    rd.ellipse((c - 424, c - 424, c + 424, c + 424), outline=255, width=7)
    img.alpha_composite(through(rm, vgrad(W, W, GOLD_HI, GOLD_LO)))
    sm, sd = mask_of((W, W))
    for k in range(8):
        a = math.radians(k * 45 + 22.5)
        x, y = c + 460 * math.cos(a), c + 460 * math.sin(a)
        sd.ellipse((x - 12, y - 12, x + 12, y + 12), fill=255)
    img.alpha_composite(through(sm, Image.new("RGBA", (W, W), (30, 24, 12, 255))))
    return down(img, (out, out))


def make_wordmark(text="TEMPEREDWORKS", out=(256, 32)):
    W, H = 512 * SS, 64 * SS
    font = ImageFont.truetype(FONT_BOLD, 44 * SS)
    track = 7 * SS
    widths = [font.getlength(ch) for ch in text]
    total = sum(widths) + track * (len(text) - 1)
    scale = min(1.0, (W * 0.94) / total)
    if scale < 1.0:
        font = ImageFont.truetype(FONT_BOLD, int(44 * SS * scale))
        widths = [font.getlength(ch) for ch in text]
        total = sum(widths) + track * scale * (len(text) - 1)
        track *= scale
    m, d = mask_of((W, H))
    x = (W - total) / 2
    for ch, w in zip(text, widths):
        d.text((x, H / 2), ch, font=font, fill=255, anchor="lm")
        x += w + track
    shadow = through(m.filter(ImageFilter.GaussianBlur(3 * SS)), Image.new("RGBA", (W, H), (0, 0, 0, 255)))
    shadow = ImageChops.offset(shadow, 0, 2 * SS)
    out_img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    out_img.alpha_composite(shadow)
    out_img.alpha_composite(through(m, vgrad(W, H, GOLD_HI, GOLD_LO)))
    return down(out_img, out)


# ---------------------------------------------------------------- banners
BANNERS = {
    164: ("anvil", (232, 112, 52)), 165: ("hide", (176, 112, 62)), 171: ("flask", (64, 176, 124)),
    185: ("flame", (226, 160, 52)), 186: ("pick", (172, 152, 112)), 197: ("needle", (152, 104, 204)),
    202: ("gear", (84, 152, 214)), 333: ("rune", (182, 94, 224)), 129: ("cross", (206, 74, 74)),
    182: ("leaf", (96, 184, 74)), 393: ("claw", (164, 94, 74)), 356: ("fish", (72, 172, 204)),
}


def U(cx, cy, s):
    """Unit (-50..50) -> pixel mapper."""
    k = s / 100.0
    return lambda x, y: (cx + x * k, cy + y * k)




def glyph(name, d, cx, cy, s):
    p = U(cx, cy, s)
    k = s / 100.0

    def poly(pts, ang=0):
        d.polygon([p(*rot(x, y, ang)) for x, y in pts], fill=255)

    def circ(x, y, r, fill=255):
        a, b = p(x, y)
        d.ellipse((a - r * k, b - r * k, a + r * k, b + r * k), fill=fill)

    if name == "anvil":
        poly([((x - 502) / 5.8, (y - 585) / 5.8) for x, y in ANVIL])
    elif name == "flask":
        circ(0, 14, 30)
        poly([(-9, -44), (9, -44), (9, -6), (-9, -6)])
        poly([(-15, -48), (15, -48), (15, -40), (-15, -40)])
        circ(-8, 20, 5, 0); circ(8, 8, 3.5, 0); circ(6, 28, 4, 0)
    elif name == "needle":
        poly([(-5, -46), (5, -46), (5, 44), (-5, 44)], 35)
        a, b = p(*rot(0, -34, 35))
        d.ellipse((a - 4 * k, b - 8 * k, a + 4 * k, b + 8 * k), fill=0)
        x0, y0 = p(-42, 8)
        d.arc((x0, y0 - 30 * k, x0 + 64 * k, y0 + 40 * k), 150, 330, fill=255, width=max(2, int(6 * k)))
    elif name == "hide":
        poly([(-20, -35), (20, -35), (42, -20), (30, -4), (42, 22), (28, 42), (10, 28), (-10, 28),
              (-28, 42), (-42, 22), (-30, -4), (-42, -20)])
    elif name == "gear":
        circ(0, 0, 30)
        for i in range(8):
            poly([(-8, -42), (8, -42), (8, -26), (-8, -26)], i * 45)
        circ(0, 0, 12, 0)
    elif name == "rune":
        poly([(0, -48), (9, -9), (48, 0), (9, 9), (0, 48), (-9, 9), (-48, 0), (-9, -9)])
        a, b = p(0, 0)
        d.ellipse((a - 36 * k, b - 36 * k, a + 36 * k, b + 36 * k), outline=255, width=max(2, int(3 * k)))
        circ(0, 0, 6, 0)
    elif name == "flame":
        poly([(0, -46), (18, -18), (28, 8), (20, 34), (0, 44), (-20, 34), (-28, 8), (-14, -10), (-8, -24)])
        poly([(0, 2), (9, 18), (0, 36), (-9, 18)], 0)
        d.polygon([p(0, 2), p(9, 18), p(0, 36), p(-9, 18)], fill=0)
    elif name == "cross":
        poly([(-13, -44), (13, -44), (13, -13), (44, -13), (44, 13), (13, 13), (13, 44), (-13, 44), (-13, 13),
              (-44, 13), (-44, -13), (-13, -13)])
    elif name == "fish":
        a, b = p(-6, 0)
        d.ellipse((a - 34 * k, b - 20 * k, a + 34 * k, b + 20 * k), fill=255)
        poly([(24, 0), (48, -20), (48, 20)])
        circ(-24, -4, 4, 0)
    elif name == "pick":
        poly([(-4, -34), (4, -34), (4, 46), (-4, 46)], 30)
        poly([(-46, -8), (-30, -34), (0, -42), (30, -34), (46, -8), (32, -16), (0, -28), (-32, -16)], 30)
    elif name == "leaf":
        pts = []
        for i in range(0, 21):
            t = i / 20
            pts.append((-34 + 68 * t, -math.sin(t * math.pi) * 28))
        for i in range(20, -1, -1):
            t = i / 20
            pts.append((-34 + 68 * t, math.sin(t * math.pi) * 28))
        poly(pts, -35)
        poly([(-44, 36), (-40, 32), (4, -4), (0, 2)], 0)
    elif name == "claw":
        a, b = p(0, 0)
        d.ellipse((a - 40 * k, b - 40 * k, a + 40 * k, b + 40 * k), fill=255)
        a2, b2 = p(14, -6)
        d.ellipse((a2 - 38 * k, b2 - 38 * k, a2 + 38 * k, b2 + 38 * k), fill=0)




def make_tab_glyph(key, size=64):
    """Bevelled amber profession icon: light top edge, darker body and underside. Dimmed at runtime when inactive."""
    name, _ = BANNERS[key]
    W = size * SS
    gm, gd = mask_of((W, W))
    glyph(name, gd, W // 2, W // 2, W * 0.86)
    m = np.array(gm, float) / 255
    blur = np.array(gm.filter(ImageFilter.GaussianBlur(1.6 * SS)), float) / 255
    off = int(1.6 * SS)
    shifted = np.roll(np.roll(blur, off, axis=0), off, axis=1)
    bevel = np.clip((blur - shifted) * 3.0, -1, 1)          # + on lit top-left edges, - on the far side
    t = np.linspace(0, 1, W)[:, None]
    base = np.array((255, 205, 98), float)[None, None, :] * (1 - t[..., None]) + np.array((222, 150, 34), float)[None, None, :] * t[..., None]
    base = np.repeat(base, W, axis=1)
    lit = np.clip(bevel, 0, 1)[..., None]
    dark = np.clip(-bevel, 0, 1)[..., None]
    rgb = base * (1 - 0.45 * dark) + (np.array((255, 244, 200), float) - base) * 0.7 * lit
    rgb = np.clip(rgb, 0, 255)
    out = np.concatenate([rgb, (m * 255)[..., None]], 2).astype(np.uint8)
    return down(Image.fromarray(out, "RGBA"), (size, size))




# Profession art: icons from the design sheets (repo root assets/professions/white/, transparent gold), one per skill line.
# The tint is the hub banner colour; Theme.lua BannerTint must hold the same values.
PROFESSION_TINT = {
    164: (232, 112, 52), 165: (168, 112, 66), 171: (64, 176, 124), 185: (240, 196, 56), 186: (150, 160, 176),
    197: (226, 100, 160), 202: (84, 152, 214), 333: (140, 100, 236), 129: (206, 74, 74), 182: (110, 190, 64),
    393: (150, 56, 76), 356: (72, 172, 204),
    773: (232, 206, 140), 755: (110, 220, 200), 794: (206, 164, 104),
}


def fit_square(im, size):
    """Crop an asset to its ink, scale it into a size x size transparent canvas (centred)."""
    im = im.convert("RGBA")
    im = im.crop(im.getbbox())
    scale = size / max(im.size)
    im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(im, ((size - im.width) // 2, (size - im.height) // 2))
    return canvas


# Settings page icons (module entries, page entries, sub-pages): design sheet icons, gold as drawn, written to Art/Icon.
# key (Theme.IconPath name, see UI/Settings.lua) -> (sheet folder, asset name in its white/ variant).
SETTINGS_ICONS = {
    "fantasy_settings_gear_sliders": ("fantasy", "settings_gear_sliders"), "fantasy_quest_scroll": ("fantasy", "quest_scroll"),
    "fantasy_spellbook_star": ("fantasy", "spellbook_star"), "fantasy_skull_tome": ("fantasy", "skull_tome"),
    "fantasy_winged_chest": ("fantasy", "winged_chest"), "fantasy_swords_crest": ("fantasy", "swords_crest"),
    "fantasy_banner_guild": ("fantasy", "banner_guild"), "fantasy_talent_tree": ("fantasy", "talent_tree"),
    "nav_advisor_hood": ("nav", "advisor_hood"), "nav_treasure_map": ("nav", "treasure_map"), "nav_chat_wing": ("nav", "chat_wing"),
    "nav_clock": ("nav", "clock"), "nav_money_bag": ("nav", "money_bag"),
    "widgets_sparkle_ring": ("widgets", "sparkle_ring"), "widgets_backpack": ("widgets", "backpack"),
    "widgets_button_grid": ("widgets", "button_grid"), "widgets_timer_dial": ("widgets", "timer_dial"),
    "widgets_progress_sparkle": ("widgets", "progress_sparkle"), "widgets_anvil_timer": ("widgets", "anvil_timer"),
    "widgets_broom": ("widgets", "broom"), "widgets_gate_key": ("widgets", "gate_key"), "widgets_armor": ("widgets", "armor"),
    "widgets_checklist_scroll": ("widgets", "checklist_scroll"), "widgets_bars_list": ("widgets", "bars_list"),
    "widgets_compass": ("widgets", "compass"), "widgets_nav_arrow": ("widgets", "nav_arrow"),
    "widgets_hammer_book": ("widgets", "hammer_book"), "widgets_corner_frame": ("widgets", "corner_frame"),
    "widgets_grid_sparkle": ("widgets", "grid_sparkle"), "widgets_cooking_potion": ("widgets", "cooking_potion"),
    "widgets_compass_rose": ("widgets", "compass_rose"), "widgets_roster_bars": ("widgets", "roster_bars"),
    "widgets_map_signpost": ("widgets", "map_signpost"), "widgets_slider_toggle": ("widgets", "slider_toggle"),
    "widgets_bell_shield": ("widgets", "bell_shield"), "widgets_book_compass": ("widgets", "book_compass"),
    "status_notify_bell": ("status", "notify_bell"), "status_info": ("status", "info"), "status_eye_show": ("status", "eye_show"),
    "status_check": ("status", "check"),
    "actions_codex_book": ("actions", "codex_book"), "actions_sliders": ("actions", "sliders"),
    "actions_save_disk": ("actions", "save_disk"), "actions_grid_layout": ("actions", "grid_layout"),
}


# Solid (single-colour) icons from the sheets 21-26, used for module entries in Settings.
SOLID_ICONS = {
    "solid_nav_money_bag": ("nav", "money_bag"), "solid_nav_advisor_hood": ("nav", "advisor_hood"),
    "solid_status_favorite_star": ("status", "favorite_star"), "solid_fantasy_winged_chest": ("fantasy", "winged_chest"),
    "solid_status_warning": ("status", "warning"), "solid_actions_grid_layout": ("actions", "grid_layout"),
    "solid_ui_refresh": ("ui", "refresh"), "solid_nav_chat_wing": ("nav", "chat_wing"),
    "solid_fantasy_knight_helm": ("fantasy", "knight_helm"), "solid_status_heart": ("status", "heart"),
    "solid_nav_clock": ("nav", "clock"), "solid_actions_duplicate": ("actions", "duplicate"),
    "solid_fantasy_skull_tome": ("fantasy", "skull_tome"), "solid_fantasy_shield_wings": ("fantasy", "shield_wings"),
    "solid_ui_settings_gear": ("ui", "settings_gear"), "solid_nav_treasure_map": ("nav", "treasure_map"),
    "solid_nav_notebook_tag": ("nav", "notebook_tag"), "solid_ui_menu_sliders": ("ui", "menu_sliders"),
    "solid_actions_codex_book": ("actions", "codex_book"), "solid_nav_download": ("nav", "download"),
    "solid_ui_chevron_up": ("ui", "chevron_up"), "solid_fantasy_horse_mount": ("fantasy", "horse_mount"),
    "solid_fantasy_swords_crest": ("fantasy", "swords_crest"), "solid_ui_arrow_forward": ("ui", "arrow_forward"),
    "solid_status_notify_bell": ("status", "notify_bell"), "solid_nav_calendar": ("nav", "calendar"),
    "solid_fantasy_spellbook_star": ("fantasy", "spellbook_star"), "solid_fantasy_quest_scroll": ("fantasy", "quest_scroll"),
    "solid_fantasy_banner_guild": ("fantasy", "banner_guild"), "solid_actions_edit_pencil": ("actions", "edit_pencil"),
    "solid_fantasy_talent_tree": ("fantasy", "talent_tree"), "solid_nav_funnel_drop": ("nav", "funnel_drop"),
    "solid_status_info": ("status", "info"), "solid_ui_home": ("ui", "home"), "solid_ui_search": ("ui", "search"),
    "solid_actions_image": ("actions", "image"), "solid_status_eye_show": ("status", "eye_show"),
    "solid_actions_link_chain": ("actions", "link_chain"),
    "solid_actions_sliders": ("actions", "sliders"), "solid_status_check": ("status", "check"),
}


def make_sheet_icon(folder, name, size=64, variant="white"):
    path = os.path.join(ASSET_ROOT, folder, variant, name + ".png")
    return fit_square(Image.open(path), size)


# Control textures (assets/controls). Fields have a fixed height (CONTROL_HEIGHT): they are cut into a left cap,
# a right cap and a 1 px centre column, drawn by Theme.Slice3. Hover / focus / primary states are the same asset brightened.
CONTROL_CORNER_SRC = 14
CONTROL_CORNER = 6
CONTROL_HEIGHT = 22
CONTROL_THREE = {
    # buttons use assets/controls/button_simple.png; the primary one is the same button, brighter (gold text on top)
    "button": ("button_simple", 1.0, False), "button_hover": ("button_simple", 1.2, False),
    "button_primary": ("button_simple", 1.45, False), "button_primary_hover": ("button_simple", 1.7, False),
    "input": ("input_text", 1.0, False), "input_focus": ("input_text", 1.35, False),
    # the design's chevron is removed: Theme draws its own chevron icon over the dropdown
    "dropdown": ("dropdown", 1.0, True), "dropdown_hover": ("dropdown", 1.35, True),
}
CONTROL_SINGLE = {"check_off": ("checkbox_off", 1.0), "check_off_hover": ("checkbox_off", 1.35), "check_on": ("checkbox_on", 1.0)}


def brighten_asset(name, factor, clear_chevron=False):
    im = Image.open(os.path.join(ASSET_ROOT, "controls", name + ".png")).convert("RGBA")
    arr = np.asarray(im).astype(np.float32)
    if clear_chevron:
        h, w = arr.shape[:2]
        arr[h // 4:3 * h // 4, w - 50:w - 10] = arr[h // 2, w - 70].copy()
    arr[..., :3] = np.clip(arr[..., :3] * factor, 0, 255)
    return Image.fromarray(arr.round().astype(np.uint8), "RGBA")


def pool_gold(region, out_w, out_h):
    """Shrink a small RGBA region without blurring its thin gold border: each output pixel takes the most
    golden (R+G) source pixel of its block, so a 1-2 px line survives instead of being averaged into the fill."""
    arr = np.asarray(region.convert("RGBA"))
    H, W = arr.shape[:2]
    score = arr[..., 0].astype(int) + arr[..., 1].astype(int) + arr[..., 3].astype(int) // 4
    out = np.zeros((out_h, out_w, 4), np.uint8)
    for j in range(out_h):
        ys, ye = j * H // out_h, max(j * H // out_h + 1, (j + 1) * H // out_h)
        for i in range(out_w):
            xs, xe = i * W // out_w, max(i * W // out_w + 1, (i + 1) * W // out_w)
            block = score[ys:ye, xs:xe]
            by, bx = np.unravel_index(np.argmax(block), block.shape)
            out[j, i] = arr[ys + by, xs + bx]
    return Image.fromarray(out, "RGBA")


def three_slice_pieces(im, src=CONTROL_CORNER_SRC, out=CONTROL_CORNER, height=CONTROL_HEIGHT):
    """Left cap, right cap (both full height) and a 1 px centre column, for Theme.Slice3."""
    w, h = im.size
    c = src
    return {
        "l": pool_gold(im.crop((0, 0, c, h)), out, height),
        "r": pool_gold(im.crop((w - c, 0, w, h)), out, height),
        "m": pool_gold(im.crop((w // 2, 0, w // 2 + 1, h)), 1, height),
    }


def stepper_cells(im):
    # three display cells (22 px each side) + a stretched middle; the +/- glyphs are baked into the outer cells
    w, h = im.size
    return {
        "l": im.crop((0, 0, 57, h)).resize((22, 22), Image.LANCZOS),
        "m": im.crop((w // 2 + 20, 0, w // 2 + 21, h)).resize((1, 22), Image.LANCZOS),
        "r": im.crop((w - 57, 0, w, h)).resize((22, 22), Image.LANCZOS),
    }


def make_profession_icon(key, size, grey):
    """Profession icon (assets/professions/white). grey=True: grey silhouette, tinted at runtime (hub banners);
    grey=False: the gold icon as drawn (profession tabs). Centred on a square canvas."""
    # the solid sheet (25) is preferred; the white sheet is the fallback for any profession not on it
    for variant in ("solid", "white"):
        folder = os.path.join(ASSET_ROOT, "professions", variant)
        names = [n for n in sorted(os.listdir(folder)) if n.startswith("%d_" % key) and n.endswith(".png")]
        if names:
            break
    canvas = fit_square(Image.open(os.path.join(folder, names[0])), size)
    return to_mono(canvas) if grey else canvas


def tab_art(key):
    """Profession tab icon for the infobar and the profession tabs: the drawn amber icon for the 12 original
    professions, the sheet icon for the newer ones (no drawn version)."""
    return make_tab_glyph(key) if key in BANNERS else make_profession_icon(key, 64, grey=False)


def make_banner_preview(key, size=(256, 64)):
    """Hub card banner, preview only: tinted gradient with the grey icon tinted to the same colour on the right."""
    w, h = size
    tint = np.array(PROFESSION_TINT[key], float)
    t = np.linspace(0, 1, w)[None, :, None]
    left = np.clip(tint * 0.5 + 10, 0, 255)
    rgb = np.broadcast_to(left * (1 - t) + np.array((20, 21, 26), float) * t, (h, w, 3))
    base = Image.fromarray(np.dstack([rgb, np.full((h, w), 255.0)]).astype(np.uint8), "RGBA")
    icon = make_profession_icon(key, h - 8, grey=True)
    tinted = ImageChops.multiply(icon, Image.new("RGBA", icon.size, tuple(int(c) for c in tint) + (255,)))
    base.alpha_composite(tinted, (w - icon.width - 8, 4))
    return base


# ---------------------------------------------------------------- icons
def draw_icon(name, S=32):
    K = 8
    W = S * K
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    m, d = mask_of((W, W))
    u = lambda v: v * K
    white = Image.new("RGBA", (W, W), (255, 255, 255, 255))
    lw = int(3 * K)

    def pl(pts, width=lw, fill=255):
        d.line([(u(x), u(y)) for x, y in pts], fill=fill, width=width, joint="curve")
        for x, y in (pts[0], pts[-1]):
            d.ellipse((u(x) - width / 2, u(y) - width / 2, u(x) + width / 2, u(y) + width / 2), fill=fill)

    P = lambda pts, f=255: d.polygon([(u(x), u(y)) for x, y in pts], fill=f)
    E = lambda b, f=255: d.ellipse(tuple(u(v) for v in b), fill=f)
    R = lambda b, f=255, r=0: d.rounded_rectangle(tuple(u(v) for v in b), radius=u(r), fill=f)

    def L(pts, w, f=255):
        d.line([(u(x), u(y)) for x, y in pts], fill=f, width=int(w * K), joint="curve")
        for x, y in (pts[0], pts[-1]):
            E((x - w / 2, y - w / 2, x + w / 2, y + w / 2), f)

    if name in ("star", "star_empty"):
        pts = [(16 + 14 * math.cos(math.radians(-90 + i * 36)) * (1 if i % 2 == 0 else 0.45),
                17 + 14 * math.sin(math.radians(-90 + i * 36)) * (1 if i % 2 == 0 else 0.45)) for i in range(10)]
        d.polygon([(u(x), u(y)) for x, y in pts], fill=255)
        if name == "star_empty":
            pts2 = [(16 + 8.4 * math.cos(math.radians(-90 + i * 36)) * (1 if i % 2 == 0 else 0.45),
                     17.6 + 8.4 * math.sin(math.radians(-90 + i * 36)) * (1 if i % 2 == 0 else 0.45)) for i in range(10)]
            d.polygon([(u(x), u(y)) for x, y in pts2], fill=0)
    elif name == "filter":
        d.polygon([(u(4), u(6)), (u(28), u(6)), (u(19), u(16)), (u(19), u(27)), (u(13), u(24)), (u(13), u(16))], fill=255)
    elif name == "search":
        d.ellipse((u(4), u(4), u(22), u(22)), outline=255, width=int(3 * K))
        pl([(20, 20), (28, 28)], int(4 * K))
    elif name == "list":
        for y in (8, 16, 24):
            d.ellipse((u(4), u(y - 2), u(8), u(y + 2)), fill=255)
            d.rounded_rectangle((u(11), u(y - 1.6), u(28), u(y + 1.6)), radius=u(1.6), fill=255)
    elif name == "pin":
        d.ellipse((u(8), u(3), u(24), u(19)), fill=255)
        d.polygon([(u(12), u(17)), (u(20), u(17)), (u(16), u(29))], fill=255)
        d.ellipse((u(13), u(8), u(19), u(14)), fill=0)
    elif name == "arrow":
        pl([(5, 16), (26, 16)]); pl([(18, 8), (26, 16), (18, 24)])
    elif name == "back":
        pl([(27, 16), (6, 16)]); pl([(14, 8), (6, 16), (14, 24)])
    elif name == "chevron_right":
        pl([(11, 6), (21, 16), (11, 26)], int(3.4 * K))
    elif name == "chevron_down":
        pl([(6, 11), (16, 21), (26, 11)], int(3.4 * K))
    elif name == "check":
        pl([(6, 17), (13, 24), (27, 8)], int(3.6 * K))
    elif name == "cross":
        pl([(8, 8), (24, 24)], int(3.4 * K)); pl([(24, 8), (8, 24)], int(3.4 * K))
    elif name == "plus":
        pl([(16, 6), (16, 26)], int(3.6 * K)); pl([(6, 16), (26, 16)], int(3.6 * K))
    elif name == "minus":
        pl([(6, 16), (26, 16)], int(3.6 * K))
    elif name == "chat":
        d.rounded_rectangle((u(3), u(5), u(29), u(21)), radius=u(5), fill=255)
        d.polygon([(u(9), u(19)), (u(17), u(19)), (u(8), u(28))], fill=255)
        for x in (10, 16, 22):
            d.ellipse((u(x - 1.7), u(13 - 1.7), u(x + 1.7), u(13 + 1.7)), fill=0)
    elif name == "micro_char":
        d.ellipse((u(10.5), u(3), u(21.5), u(14)), fill=255)
        d.ellipse((u(4), u(17), u(28), u(37)), fill=255)
    elif name == "micro_book":
        d.polygon([(u(3), u(7)), (u(15), u(9.5)), (u(15), u(28)), (u(3), u(25.5))], fill=255)
        d.polygon([(u(29), u(7)), (u(17), u(9.5)), (u(17), u(28)), (u(29), u(25.5))], fill=255)
    elif name == "micro_talents":
        pl([(6, 14), (16, 5), (26, 14)], int(3.4 * K)); pl([(6, 26), (16, 17), (26, 26)], int(3.4 * K))
    elif name == "micro_quest":
        d.rounded_rectangle((u(13), u(3), u(19), u(20)), radius=u(3), fill=255)
        d.ellipse((u(12.5), u(23), u(19.5), u(30)), fill=255)
    elif name == "quest_take":  # "!": the pick-up marker of the dungeon guide
        d.rounded_rectangle((u(12.3), u(3), u(19.7), u(20.5)), radius=u(3.6), fill=255)
        d.ellipse((u(13.4), u(24), u(18.6), u(29.2)), fill=255)
    elif name == "quest_turn":  # "?": the hand-in marker of the dungeon guide (shown 1:1 at 32 px)
        arc = [(16 + 6.5 * math.cos(math.radians(t)), 10.5 + 6.5 * math.sin(math.radians(t))) for t in range(170, 431, 10)]
        L(arc + [(16, 19.5)], 4.2)
        d.ellipse((u(13.6), u(24), u(18.4), u(28.8)), fill=255)
    elif name == "micro_map":
        d.polygon([(u(3), u(8)), (u(11), u(5.5)), (u(11), u(25)), (u(3), u(27.5))], fill=255)
        d.polygon([(u(12.5), u(5.5)), (u(19.5), u(8)), (u(19.5), u(27.5)), (u(12.5), u(25))], fill=255)
        d.polygon([(u(21), u(8)), (u(29), u(5.5)), (u(29), u(25)), (u(21), u(27.5))], fill=255)
    elif name == "micro_social":
        for cx in (9, 23):
            d.ellipse((u(cx - 4.5), u(5), u(cx + 4.5), u(14)), fill=255)
            d.ellipse((u(cx - 7), u(16.5), u(cx + 7), u(37)), fill=255)
    elif name == "micro_guild":
        d.polygon([(u(5), u(5)), (u(16), u(3)), (u(27), u(5)), (u(27), u(16)), (u(16), u(29.5)), (u(5), u(16))], fill=255)
        pl([(16, 8.5), (16, 21)], int(1.6 * K), fill=0)
    elif name == "micro_prof":  # hammer
        pl([(8, 26), (21, 13)], int(3.6 * K))
        d.rounded_rectangle((u(15), u(4), u(28), u(13)), radius=u(2), fill=255)
    elif name == "micro_heritage":  # crown
        d.polygon([(u(4), u(24)), (u(4), u(9)), (u(11), u(16)), (u(16), u(5)), (u(21), u(16)), (u(28), u(9)), (u(28), u(24))], fill=255)
        d.rounded_rectangle((u(4), u(25.5), u(28), u(29)), radius=u(1.2), fill=255)
    elif name == "micro_lfg":  # eye
        d.ellipse((u(2), u(8), u(30), u(24)), fill=255)
        d.ellipse((u(10), u(9.5), u(22), u(22.5)), fill=0)
        d.ellipse((u(13), u(13), u(19), u(19)), fill=255)
    elif name == "micro_collect":  # chest
        d.pieslice((u(4), u(5), u(28), u(21)), 180, 360, fill=255)
        d.rounded_rectangle((u(4), u(13), u(28), u(27)), radius=u(2), fill=255)
        d.rectangle((u(14), u(15), u(18), u(21)), fill=0)
    elif name == "trash":
        d.rounded_rectangle((u(4.5), u(7), u(27.5), u(10.5)), radius=u(1.4), fill=255)
        d.rounded_rectangle((u(12), u(3.5), u(20), u(8)), radius=u(1.6), fill=255)
        d.rounded_rectangle((u(13.4), u(5), u(18.6), u(8.2)), radius=u(0.8), fill=0)
        d.polygon([(u(7.5), u(12.5)), (u(24.5), u(12.5)), (u(23), u(28)), (u(9), u(28))], fill=255)
        for x in (12.6, 16, 19.4):
            pl([(x, 15.5), (x, 25)], int(1.5 * K), fill=0)
    elif name == "micro_store":  # shopping bag
        d.arc((u(10), u(3), u(22), u(17)), 180, 360, fill=255, width=int(2.4 * K))
        d.rounded_rectangle((u(5), u(11), u(27), u(29)), radius=u(2.5), fill=255)
    elif name == "bag":  # satchel: rounded body, flap line, top handle
        d.arc((u(11), u(2), u(21), u(12)), 180, 360, fill=255, width=int(2.4 * K))
        d.rounded_rectangle((u(5), u(8), u(27), u(29)), radius=u(5), fill=255)
        pl([(7, 16), (25, 16)], int(1.6 * K), fill=0)
        d.rounded_rectangle((u(12.5), u(15), u(19.5), u(21)), radius=u(1.5), fill=0)
    elif name == "key":  # old key: ring bow at the top left, shaft down to the right, two bits
        d.ellipse((u(3), u(3), u(15), u(15)), outline=255, width=int(3.2 * K))
        pl([(13, 13), (27, 27)], int(3.4 * K))
        pl([(20, 20), (16, 24)], int(3 * K))
        pl([(24.5, 24.5), (21, 28)], int(3 * K))
    elif name == "hearth":  # the spiral of a hearthstone
        tmax = 4.6 * math.pi
        pts = []
        for i in range(0, 121):
            t = tmax * i / 120
            r = 1.0 + 13.0 * t / tmax
            pts.append((16 + r * math.cos(t - math.pi / 2), 16 + r * math.sin(t - math.pi / 2)))
        pl(pts, int(2.6 * K))
    elif name == "teleport":  # four-point spark
        d.polygon([(u(16), u(2)), (u(19.5), u(12.5)), (u(30), u(16)), (u(19.5), u(19.5)), (u(16), u(30)), (u(12.5), u(19.5)),
                   (u(2), u(16)), (u(12.5), u(12.5))], fill=255)
    elif name == "portal":  # standing ring with a lit core
        d.ellipse((u(7), u(3), u(25), u(29)), outline=255, width=int(3.2 * K))
        d.ellipse((u(13), u(11), u(19), u(21)), fill=255)
    # per-destination teleport/portal emblems (drawn at 16 px: shown at ~16)
    elif name == "tp_stormwind":  # keep with battlements and a gate
        P([(6, 29), (6, 12), (9, 12), (9, 9), (12, 9), (12, 12), (14, 12), (14, 9), (18, 9), (18, 12), (20, 12), (20, 9), (23, 9), (23, 12), (26, 12), (26, 29)])
        P([(14, 4), (16, 1.5), (18, 4)]); R((15.4, 3, 16.6, 9))
        P([(12.5, 29), (12.5, 21), (16, 17.5), (19.5, 21), (19.5, 29)], 0)
    elif name == "tp_ironforge":  # anvil
        P([(3, 9), (29, 9), (29, 12), (23, 16), (20, 16), (21.5, 22), (25, 26), (25, 29), (7, 29), (7, 26), (10.5, 22), (12, 16), (9, 16), (3, 12)])
    elif name == "tp_darnassus":  # crescent moon over a leaf
        E((4, 3, 24, 23)); E((10, 0, 30, 20), 0); P([(9, 29), (16, 12), (23, 29), (16, 24)])
    elif name == "tp_exodar":  # faceted crystal
        P([(16, 2), (27, 12), (22, 29), (10, 29), (5, 12)])
        L([(5, 12), (27, 12)], 1.4, 0); L([(16, 2), (12, 12), (16, 29)], 1.4, 0); L([(16, 2), (20, 12), (16, 29)], 1.4, 0)
    elif name == "tp_orgrimmar":  # three spikes on a bar
        P([(4, 28), (8, 6), (12, 20), (16, 2), (20, 20), (24, 6), (28, 28)]); R((4, 24, 28, 30), 255, 1.5)
    elif name == "tp_undercity":  # skull
        E((5, 3, 27, 22)); R((10, 18, 22, 29), 255, 2)
        E((8.5, 10, 14, 16), 0); E((18, 10, 23.5, 16), 0); P([(16, 16.5), (14.4, 20), (17.6, 20)], 0)
        L([(13, 29), (13, 24)], 1.2, 0); L([(16, 29), (16, 24)], 1.2, 0); L([(19, 29), (19, 24)], 1.2, 0)
    elif name == "tp_thunderbluff":  # horns over a mesa
        d.arc((u(1), u(2), u(17), u(22)), 90, 250, fill=255, width=int(3.2 * K)); d.arc((u(15), u(2), u(31), u(22)), 290, 90, fill=255, width=int(3.2 * K))
        P([(8, 29), (11, 20), (21, 20), (24, 29)])
    elif name == "tp_silvermoon":  # flame
        P([(16, 1), (24, 12), (26, 21), (21, 29), (11, 29), (6, 21), (9, 13), (13, 17), (14, 9)])
        P([(16, 29), (12, 24), (16, 15), (20, 24)], 0)
    elif name == "tp_shattrath":  # ring with a four-point star
        E((3, 3, 29, 29)); E((6, 6, 26, 26), 0)
        P([(16, 8), (18, 14), (24, 16), (18, 18), (16, 24), (14, 18), (8, 16), (14, 14)])
    elif name == "tp_dalaran":  # spire with a floating shard
        P([(16, 1), (21, 14), (11, 14)]); R((12.5, 14, 19.5, 22)); P([(16, 24), (19, 27.5), (16, 31), (13, 27.5)])
    elif name == "tp_theramore":  # sail and hull
        P([(16, 3), (16, 21), (5, 21)]); P([(18, 8), (18, 21), (26, 21)]); P([(3, 23), (29, 23), (24, 29), (8, 29)])
    elif name == "tp_stonard":  # tusks
        d.arc((u(2), u(2), u(18), u(34)), 270, 40, fill=255, width=int(4 * K)); d.arc((u(14), u(2), u(30), u(34)), 140, 270, fill=255, width=int(4 * K))
    elif name == "tp_tolbarad":  # round tower with an arrow slit
        R((8, 8, 24, 29), 255, 1); P([(6, 8), (6, 3), (9, 3), (9, 6), (12, 6), (12, 3), (14.5, 3), (14.5, 6), (17.5, 6), (17.5, 3), (20, 3), (20, 6), (23, 6), (23, 3), (26, 3), (26, 8)])
        R((14.7, 13, 17.3, 21), 0, 1.2)
    elif name == "tp_boralus":  # ship's wheel
        E((7, 7, 25, 25)); E((11, 11, 21, 21), 0); E((14, 14, 18, 18))
        for i in range(8):
            a = i * math.pi / 4; L([(16 + 7 * math.cos(a), 16 + 7 * math.sin(a)), (16 + 14 * math.cos(a), 16 + 14 * math.sin(a))], 2.6)
    elif name == "tp_dazaralor":  # stepped pyramid
        P([(16, 2), (20, 8), (24, 8), (27, 14), (30, 14), (30, 29), (2, 29), (2, 14), (5, 14), (8, 8), (12, 8)]); P([(16, 29), (16, 21), (21, 29)], 0)
    elif name == "tp_oribos":  # concentric rings, a gap in each
        d.arc((u(2), u(2), u(30), u(30)), 20, 340, fill=255, width=int(2.6 * K)); d.arc((u(8), u(8), u(24), u(24)), 200, 160 + 360, fill=255, width=int(2.6 * K)); E((13.5, 13.5, 18.5, 18.5))
    elif name == "tp_vale":  # blossom
        for i in range(5):
            a = math.radians(-90 + i * 72); cx, cy = 16 + 8.5 * math.cos(a), 16 + 8.5 * math.sin(a); E((cx - 6, cy - 6, cx + 6, cy + 6))
        E((12.5, 12.5, 19.5, 19.5), 0)
    elif name == "tp_guardian":  # arcane eye
        P([(1, 16), (8, 8), (16, 5), (24, 8), (31, 16), (24, 24), (16, 27), (8, 24)]); E((10, 10, 22, 22), 0); E((13, 13, 19, 19))
    elif name == "sun":  # disc and eight rays
        d.ellipse((u(9), u(9), u(23), u(23)), fill=255)
        for i in range(8):
            a = i * math.pi / 4
            pl([(16 + 9.5 * math.cos(a), 16 + 9.5 * math.sin(a)), (16 + 14 * math.cos(a), 16 + 14 * math.sin(a))], int(2.4 * K))
    elif name == "moon":  # crescent: a disc with a bite taken off the upper right
        d.ellipse((u(4), u(4), u(28), u(28)), fill=255)
        d.ellipse((u(11), u(0), u(35), u(24)), fill=0)
    elif name == "fish":  # fish facing left: an almond body, a forked tail and an eye cut out
        d.ellipse((u(3), u(9), u(23), u(23)), fill=255)
        d.polygon([(u(20), u(16)), (u(30), u(8)), (u(28), u(16)), (u(30), u(24))], fill=255)
        E((7.5, 13, 10.5, 16), 0)
    elif name == "navarrow":  # waypoint arrow pointing up: a kite with a notch at the tail (rotated at runtime)
        d.polygon([(u(16), u(2)), (u(27), u(29)), (u(16), u(22)), (u(5), u(29))], fill=255)
    elif name == "mm_bag":  # four tiles: the bag of addon buttons
        for x, y in ((4, 4), (17, 4), (4, 17), (17, 17)):
            d.rounded_rectangle((u(x), u(y), u(x + 11), u(y + 11)), radius=u(2.6), fill=255)
    elif name == "mm_track":  # radar: ring, centre dot and a sweep line
        d.ellipse((u(3), u(3), u(29), u(29)), outline=255, width=int(2.4 * K))
        d.ellipse((u(13), u(13), u(19), u(19)), fill=255)
        pl([(16, 16), (24, 8)], int(2.2 * K))
    elif name == "micro_menu":
        for y in (8, 16, 24):
            d.rounded_rectangle((u(5), u(y - 1.8), u(27), u(y + 1.8)), radius=u(1.8), fill=255)
    elif name == "mail":  # envelope: body with the flap drawn as a gap
        d.rounded_rectangle((u(3), u(7), u(29), u(25)), radius=u(3), fill=255)
        pl([(4.5, 9), (16, 18.5), (27.5, 9)], int(2.2 * K), fill=0)
    elif name == "flight":  # bird in flight, facing right: two raised wings, body, head and beak
        d.polygon([(u(3), u(9)), (u(12), u(13)), (u(19), u(17)), (u(15), u(20)), (u(9), u(17))], fill=255)       # near wing sweeping up/back
        d.polygon([(u(10), u(3)), (u(14), u(11)), (u(20), u(17)), (u(14), u(18))], fill=255)                  # far wing raised
        d.ellipse((u(10), u(15), u(26), u(24)), fill=255)                                                       # body
        d.ellipse((u(21), u(12), u(28), u(19)), fill=255)                                                       # head
        d.polygon([(u(27), u(14)), (u(31), u(16)), (u(27), u(17.5))], fill=255)                                 # beak
        d.polygon([(u(11), u(20)), (u(2), u(25)), (u(4), u(28)), (u(13), u(23))], fill=255)                     # tail
    elif name == "boat":  # sailing ship, facing right: hull, mast, two sails
        d.polygon([(u(2), u(19)), (u(30), u(19)), (u(25), u(27)), (u(7), u(27))], fill=255)                     # hull
        d.rounded_rectangle((u(15), u(3), u(17.4), u(20)), radius=u(1), fill=255)                               # mast
        d.polygon([(u(18.5), u(5)), (u(28), u(17)), (u(18.5), u(17))], fill=255)                                # big sail
        d.polygon([(u(13.5), u(8)), (u(13.5), u(17)), (u(5), u(17))], fill=255)                                 # small sail
    elif name == "walk":  # two footprints, one behind the other: sole and heel
        for cx, cy in ((10.5, 21), (21.5, 10)):
            d.ellipse((u(cx - 3.8), u(cy - 7), u(cx + 3.8), u(cy + 3)), fill=255)
            d.ellipse((u(cx - 2.8), u(cy + 4.5), u(cx + 2.8), u(cy + 10)), fill=255)
    elif name == "tram":  # tram car: body, windows, pantograph, two wheels
        pl([(16, 2.5), (16, 7)], int(1.8 * K))
        pl([(10, 2.5), (22, 2.5)], int(1.8 * K))
        d.rounded_rectangle((u(4.5), u(7), u(27.5), u(24)), radius=u(3), fill=255)
        for x in (7.5, 17):
            d.rounded_rectangle((u(x), u(10), u(x + 7.5), u(16.5)), radius=u(1.2), fill=0)
        d.ellipse((u(8), u(22), u(14), u(28.5)), fill=255)
        d.ellipse((u(18), u(22), u(24), u(28.5)), fill=255)
    elif name == "zzz":  # three rising Z's (resting)
        for x0, y0, sz, w in ((2.5, 23, 5, 2.2), (10.5, 14, 7, 2.6), (19.5, 3, 9, 3.0)):
            pl([(x0, y0), (x0 + sz, y0), (x0, y0 + sz), (x0 + sz, y0 + sz)], int(w * K))
    elif name == "meal_off":  # fork + goblet, struck through (empty food/drink slot)
        for x in (6.8, 10, 13.2):
            d.rounded_rectangle((u(x - 0.9), u(5), u(x + 0.9), u(14)), radius=u(0.9), fill=255)
        d.rounded_rectangle((u(5.6), u(12), u(14.4), u(15.5)), radius=u(1.6), fill=255)
        d.rounded_rectangle((u(8.8), u(14), u(11.2), u(27.5)), radius=u(1.2), fill=255)
        d.polygon([(u(17.5), u(6)), (u(28.5), u(6)), (u(27), u(14)), (u(19), u(14))], fill=255)
        d.ellipse((u(19), u(10), u(27), u(18)), fill=255)
        d.rounded_rectangle((u(22), u(16), u(24), u(25)), radius=u(1), fill=255)
        d.rounded_rectangle((u(18.8), u(24.6), u(27.2), u(27.4)), radius=u(1.4), fill=255)
        pl([(4.5, 27.5), (27.5, 4.5)], int(7.2 * K), fill=0)   # gap around the strike
        pl([(4.5, 27.5), (27.5, 4.5)], int(2.6 * K))
    elif name == "gear":
        d.ellipse((u(8), u(8), u(24), u(24)), fill=255)
        for i in range(8):
            a = math.radians(i * 45)
            cx, cy = 16 + 10.5 * math.cos(a), 16 + 10.5 * math.sin(a)
            pts = rect_poly(u(cx), u(cy), u(4.6), u(5.6), i * 45 + 90)
            d.polygon(pts, fill=255)
        d.ellipse((u(12), u(12), u(20), u(20)), fill=0)
    elif name == "role_heal":  # thick cross
        d.rounded_rectangle((u(12), u(4), u(20), u(28)), radius=u(2), fill=255)
        d.rounded_rectangle((u(4), u(12), u(28), u(20)), radius=u(2), fill=255)
    elif name == "role_melee":  # two crossed swords, hilts at the top
        pl([(9, 9), (27, 27)], int(3.0 * K))
        pl([(23, 9), (5, 27)], int(3.0 * K))
        pl([(5, 13), (13, 5)], int(2.6 * K))   # guards
        pl([(19, 5), (27, 13)], int(2.6 * K))
        pl([(5, 5), (8, 8)], int(3.2 * K))     # grips
        pl([(27, 5), (24, 8)], int(3.2 * K))
    elif name == "role_ranged":  # bow: limb, string and a drawn arrow
        pts = [(6 + 14 * math.cos(math.radians(a)), 16 + 14 * math.sin(math.radians(a))) for a in range(-62, 63, 6)]
        pl(pts, int(3.0 * K))
        pl([pts[0], pts[-1]], int(1.2 * K))
        pl([(8, 16), (28, 16)], int(2.2 * K))
        d.polygon([(u(23), u(11)), (u(31), u(16)), (u(23), u(21))], fill=255)
    elif name == "role_tank":  # shield
        d.polygon([(u(5), u(5)), (u(27), u(5)), (u(27), u(16)), (u(16), u(29)), (u(5), u(16))], fill=255)
        d.polygon([(u(10), u(10)), (u(22), u(10)), (u(22), u(15)), (u(16), u(23)), (u(10), u(15))], fill=0)
    elif name == "role_fire":  # fireball: round head with two flame streaks
        d.ellipse((u(12), u(12), u(29), u(29)), fill=255)
        d.polygon([(u(2), u(2)), (u(17), u(11)), (u(11), u(17))], fill=255)
        d.polygon([(u(2), u(13)), (u(14), u(15)), (u(11), u(19))], fill=255)
        d.polygon([(u(13), u(2)), (u(18), u(12)), (u(14), u(14))], fill=255)
        d.ellipse((u(16.5), u(16.5), u(24.5), u(24.5)), fill=0)
    elif name == "role_bolt":  # lightning bolt
        d.polygon([(u(19), u(2)), (u(6), u(18)), (u(14), u(18)), (u(11), u(30)), (u(26), u(12)), (u(17.5), u(12))], fill=255)
    elif name == "role_leaf":  # leaf with its vein
        N = 24
        up = [(5 + 22 * t / N + 7 * math.sin(math.pi * t / N) * 0.7, 27 - 22 * t / N + 7 * math.sin(math.pi * t / N) * 0.7) for t in range(N + 1)]
        dn = [(5 + 22 * t / N - 7 * math.sin(math.pi * t / N) * 0.7, 27 - 22 * t / N - 7 * math.sin(math.pi * t / N) * 0.7) for t in range(N, -1, -1)]
        d.polygon([(u(x), u(y)) for x, y in up + dn], fill=255)
        pl([(3, 29), (22, 10)], int(1.6 * K), fill=0)
    elif name == "role_skull":  # skull
        d.ellipse((u(5), u(2), u(27), u(23)), fill=255)
        d.rounded_rectangle((u(10), u(17), u(22), u(29)), radius=u(2), fill=255)
        d.ellipse((u(8.5), u(10), u(14.5), u(16.5)), fill=0)
        d.ellipse((u(17.5), u(10), u(23.5), u(16.5)), fill=0)
        d.polygon([(u(16), u(17)), (u(14.2), u(21)), (u(17.8), u(21))], fill=0)
        for x in (13.3, 16, 18.7):
            pl([(x, 24.5), (x, 29)], int(1.0 * K), fill=0)
    elif name == "stat_str":  # dumbbell
        d.rounded_rectangle((u(8), u(14), u(24), u(18)), radius=u(1.5), fill=255)
        d.rounded_rectangle((u(4), u(8), u(10), u(24)), radius=u(2), fill=255)
        d.rounded_rectangle((u(22), u(8), u(28), u(24)), radius=u(2), fill=255)
        d.rounded_rectangle((u(1), u(12), u(4), u(20)), radius=u(1.2), fill=255)
        d.rounded_rectangle((u(28), u(12), u(31), u(20)), radius=u(1.2), fill=255)
    elif name == "stat_agi":  # two stacked chevrons, pointing up
        pl([(6, 15), (16, 5), (26, 15)], int(3.2 * K))
        pl([(6, 26), (16, 16), (26, 26)], int(3.2 * K))
    elif name == "stat_sta":  # heart
        d.ellipse((u(3), u(4), u(17), u(18)), fill=255)
        d.ellipse((u(15), u(4), u(29), u(18)), fill=255)
        d.polygon([(u(4.2), u(14)), (u(27.8), u(14)), (u(16), u(29.5))], fill=255)
    elif name == "stat_int":  # cut gem
        d.polygon([(u(9), u(4)), (u(23), u(4)), (u(29), u(12)), (u(16), u(29)), (u(3), u(12))], fill=255)
        pl([(3, 12), (29, 12)], int(1.3 * K), fill=0)
        pl([(9, 4), (12, 12), (16, 29), (20, 12), (23, 4)], int(1.3 * K), fill=0)
    elif name == "stat_spi":  # ring with a core
        d.ellipse((u(3), u(3), u(29), u(29)), outline=255, width=int(3.4 * K))
        d.ellipse((u(12), u(12), u(20), u(20)), fill=255)
    elif name == "stat_hit":  # crosshair
        d.ellipse((u(6), u(6), u(26), u(26)), outline=255, width=int(2.6 * K))
        d.ellipse((u(13.5), u(13.5), u(18.5), u(18.5)), fill=255)
        for (x1, y1, x2, y2) in ((16, 1, 16, 9), (16, 23, 16, 31), (1, 16, 9, 16), (23, 16, 31, 16)):
            pl([(x1, y1), (x2, y2)], int(2.4 * K))
    elif name == "stat_mana":  # droplet
        d.ellipse((u(7), u(12), u(25), u(30)), fill=255)
        d.polygon([(u(16), u(1.5)), (u(8.2), u(17)), (u(23.8), u(17))], fill=255)
        d.ellipse((u(11), u(18), u(15), u(22.5)), fill=0)
    elif name == "infinity":  # lemniscate of Bernoulli
        pts = []
        for i in range(0, 101):
            t = 2 * math.pi * i / 100
            den = 1 + math.sin(t) ** 2
            pts.append((16 + 14.5 * math.cos(t) / den, 16 + 14.5 * math.sin(t) * math.cos(t) / den * 1.6))
        pl(pts, int(3.0 * K))
    elif name == "role_other":  # four-point spark
        d.polygon([(u(16), u(3)), (u(20), u(12)), (u(29), u(16)), (u(20), u(20)), (u(16), u(29)), (u(12), u(20)), (u(3), u(16)), (u(12), u(12))], fill=255)
    if name.startswith("coin_"):
        col = {"coin_gold": ((255, 224, 96), (178, 128, 20)), "coin_silver": ((236, 238, 244), (132, 138, 152)),
               "coin_copper": ((236, 150, 96), (140, 70, 34))}[name]
        d.ellipse((u(3), u(3), u(29), u(29)), fill=255)
        coin = through(m, vgrad(W, W, col[0], col[1]))
        rim = Image.new("L", (W, W), 0)
        ImageDraw.Draw(rim).ellipse((u(7), u(7), u(25), u(25)), outline=255, width=int(1.6 * K))
        coin.alpha_composite(through(rim, Image.new("RGBA", (W, W), tuple(int(c * .55) for c in col[1]) + (255,))))
        return down(coin, (S, S))
    return down(through(m, white), (S, S))


ICONS = ["star", "star_empty", "filter", "search", "list", "pin", "arrow", "back", "chevron_right", "chevron_down",
         "check", "cross", "plus", "minus", "gear", "chat", "meal_off", "zzz", "flight", "coin_gold", "coin_silver", "coin_copper",
         "role_heal", "role_melee", "role_ranged", "role_tank", "role_fire", "role_bolt", "role_leaf", "role_skull", "role_other",
         "stat_str", "stat_agi", "stat_sta", "stat_int", "stat_spi", "stat_hit", "stat_mana", "infinity", "mail", "micro_char", "micro_book", "micro_talents", "micro_quest", "quest_take", "quest_turn", "micro_map",
         "micro_social", "micro_guild", "micro_menu", "micro_prof", "micro_heritage", "micro_lfg", "micro_collect", "micro_store", "trash", "hearth", "mm_bag", "mm_track", "bag", "key", "sun", "moon", "fish", "navarrow", "teleport", "portal", "boat", "walk", "tram"] + ["tp_" + n for n in ['stormwind', 'ironforge', 'darnassus', 'exodar', 'orgrimmar', 'undercity', 'thunderbluff', 'silvermoon', 'shattrath', 'dalaran', 'theramore', 'stonard', 'tolbarad', 'boralus', 'dazaralor', 'oribos', 'vale', 'guardian']]



# ---------------------------------------------------------------- unit frames
UNIT_RING = 56  # portrait ring: shown at 56 px (the default frame height), so shipped 1:1
UNIT_DRAGON = 128  # elite / rare dragon canvas: the dragon ring around the 56 px portrait ring
UNIT_CROWN = 80  # elite / rare art: the same ring in the middle of an 80 px canvas that leaves room for the spikes and the glow


def make_unit_bar():
    """64x16 glossy tile stretched across a unit frame's health / power bar; white-grey so the runtime colour tints it.
    Lit from the top, a soft dark lower edge, a thin highlight line: no rounded ends (the groove behind it clips them)."""
    W, H = 64 * SS, 16 * SS
    layer = vgrad(W, H, (255, 255, 255), (150, 150, 150))
    d = ImageDraw.Draw(layer)
    d.line((0, 2 * SS, W, 2 * SS), fill=(255, 255, 255, 120), width=SS)          # top highlight
    d.line((0, H - SS, W, H - SS), fill=(0, 0, 0, 70), width=SS)                  # lower shade
    return down(layer, (64, 16))


def make_bar_texture(kind):
    """64x16 bar tiles the player can choose in the settings (white-grey: the runtime colour tints them). Same size as the glossy one."""
    W, H = 64 * SS, 16 * SS
    ov = Image.new("RGBA", (W, H), (0, 0, 0, 0))           # drawn on a separate layer and composited: ImageDraw replaces pixels, it does not blend
    d = ImageDraw.Draw(ov)
    if kind == "smooth":
        layer = vgrad(W, H, (255, 255, 255), (214, 214, 214))
    elif kind == "glass":
        layer = vgrad(W, H, (255, 255, 255), (232, 232, 232))
        d.rectangle((0, H // 2, W, H), fill=(90, 90, 90, 80))                      # darker lower half, hard split
        d.line((0, H // 2, W, H // 2), fill=(255, 255, 255, 150), width=SS)
        d.line((0, 1 * SS, W, 1 * SS), fill=(255, 255, 255, 120), width=SS)
    elif kind == "stripe":
        layer = vgrad(W, H, (255, 255, 255), (200, 200, 200))
        step = 8 * SS
        for x in range(-H, W + H, step):                                           # diagonal bands, 64 = 8 periods: tiles cleanly
            d.line((x, H, x + H, 0), fill=(0, 0, 0, 46), width=3 * SS)
    elif kind == "brushed":
        rng = np.random.RandomState(7)
        rows = 232 + rng.randint(-14, 15, size=H)
        arr = np.repeat(rows[:, None], W, axis=1).astype(np.uint8)
        layer = Image.fromarray(np.dstack([arr, arr, arr, np.full((H, W), 255, np.uint8)]), "RGBA")
        d.line((0, 1 * SS, W, 1 * SS), fill=(255, 255, 255, 120), width=SS)
        d.line((0, H - SS, W, H - SS), fill=(0, 0, 0, 60), width=SS)
    else:
        raise ValueError(kind)
    layer = layer.convert("RGBA")
    layer.alpha_composite(ov)
    return down(layer, (64, 16))


def make_unit_mask(size=64):
    """White disc with a soft edge, used as a mask so the square portrait becomes a circle."""
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S]
    d = np.hypot(xs - S / 2 + 0.5, ys - S / 2 + 0.5) / (S / 2)
    a = np.clip((1.0 - d) * (S / 2) / SS * 2, 0, 1) * 255
    img = np.dstack([np.full((S, S), 255)] * 3 + [a]).astype(np.uint8)
    return down(Image.fromarray(img, "RGBA"), (size, size))


def make_unit_mask_inv(size=64):
    """Inverse of the portrait mask: opaque everywhere except a soft-edged disc (94 % of the size). Applied to the unit plate so the
    plate has a round hole behind the portrait (wrap mode CLAMP in game: outside the picture stays opaque)."""
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S]
    d = np.hypot(xs - S / 2 + 0.5, ys - S / 2 + 0.5) / (S / 2 * 0.94)
    a = (1 - np.clip((1.0 - d) * (S / 2) / SS * 2, 0, 1)) * 255
    img = np.dstack([np.full((S, S), 255)] * 3 + [a]).astype(np.uint8)
    return down(Image.fromarray(img, "RGBA"), (size, size))


FEATHER_SHAPES = ("disc", "square", "ink", "side", "octagon", "soft")


def make_feather_mask(shape, size=64):
    """White mask whose alpha fades towards the edge (action button icons: no frame, the spell texture itself dissolves).
    Shapes: disc, square, ink (ragged edge), side (left/right only), octagon, soft (wide fade)."""
    ys, xs = np.mgrid[0:size, 0:size]
    x, y, c = xs + 0.5 - size / 2, ys + 0.5 - size / 2, size / 2
    ax, ay = np.abs(x), np.abs(y)
    if shape == "disc":
        d, edge, f = np.hypot(x, y), c * 0.72, c * 0.28
    elif shape == "square":
        r = c * 0.22
        qx, qy = ax - (c * 0.64 - r), ay - (c * 0.64 - r)
        d, edge, f = np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) + r, c * 0.64, c * 0.3
    elif shape == "ink":
        n = np.random.RandomState(7).rand(9, 9) * 255
        n = np.asarray(Image.fromarray(n.astype(np.uint8)).resize((size, size), Image.BICUBIC), float) / 255 - 0.5
        d, edge, f = np.maximum(ax, ay) + n * c * 0.3, c * 0.68, c * 0.2
    elif shape == "side":
        d, edge, f = ax, c * 0.66, c * 0.34
    elif shape == "octagon":
        d, edge, f = np.maximum(np.maximum(ax, ay), (ax + ay) / 1.25), c * 0.66, c * 0.24
    else:  # soft
        d, edge, f = np.hypot(x, y), c * 0.62, c * 0.44
    a = np.clip((edge - d) / f + 0.5, 0, 1)
    a = a * a * (3 - 2 * a) * 255
    img = np.dstack([np.full((size, size), 255)] * 3 + [a]).astype(np.uint8)
    return Image.fromarray(img, "RGBA")


UNIT_RINGS = {
    # kind: (outer top RGB, outer bottom RGB, line RGB, rim width in 0-1 radius, studs)
    "normal": ((196, 142, 56), (110, 76, 34), (240, 196, 96), 0.12, 0),
    "elite": ((255, 206, 92), (170, 118, 38), (255, 232, 150), 0.16, 8),
    "rare": ((214, 220, 232), (112, 120, 138), (244, 247, 252), 0.12, 0),
}


def make_unit_ring(kind, size=UNIT_RING):
    """Round portrait frame: a lit metal rim, a dark lip and a thin bright line on its inner edge; the centre is transparent
    (the portrait shows through, masked to the same circle). Elite has a wider gold rim with studs, rare a silver rim."""
    top, bot, line, width, studs = UNIT_RINGS[kind]
    S = size * SS
    ys, xs = np.mgrid[0:S, 0:S]
    dx, dy = xs - S / 2 + 0.5, ys - S / 2 + 0.5
    d = np.hypot(dx, dy) / (S / 2)
    t = np.clip(ys / S, 0, 1)[..., None]                                          # lit from the top
    rim = ((d <= 0.99) & (d >= 1.0 - width))[..., None]
    lip = ((d < 1.0 - width) & (d >= 1.0 - width - 0.05))[..., None]
    inner = ((d < 1.0 - width - 0.05) & (d >= 1.0 - width - 0.075))[..., None]
    rgb = np.array(top, float) * (1 - t) + np.array(bot, float) * t
    img = np.zeros((S, S, 4), float)
    img[..., :3] = np.where(rim, rgb, img[..., :3])
    img[..., :3] = np.where(lip, np.array((22, 17, 11), float), img[..., :3])
    img[..., :3] = np.where(inner, np.array(line, float), img[..., :3])
    img[..., 3] = np.where(rim[..., 0] | lip[..., 0] | inner[..., 0], 255, 0)
    # soft outer edge
    edge = np.clip((1.0 - d) * (S / 2) / SS * 2, 0, 1)
    img[..., 3] *= edge
    out = Image.fromarray(img.clip(0, 255).astype(np.uint8), "RGBA")
    if studs:
        dr = ImageDraw.Draw(out)
        r_mid = (1.0 - width / 2) * S / 2
        for k in range(studs):
            ang = math.radians(-90 + k * 360 / studs)
            cx, cy = S / 2 + r_mid * math.cos(ang), S / 2 + r_mid * math.sin(ang)
            sz = (2.4 if k % 2 == 0 else 1.6) * SS
            dr.polygon([(cx, cy - sz), (cx + sz, cy), (cx, cy + sz), (cx - sz, cy)], fill=(255, 238, 170, 255), outline=(60, 38, 10, 255))
    return down(out, (size, size))


CROWNS = {
    # kind: (ring kind, metal top, metal bottom, glow RGB, gem RGB, spikes: (angle from straight up in degrees, length in px beyond the ring))
    "elite": ("elite", (255, 220, 110), (168, 112, 34), (255, 190, 60), (214, 40, 40), ((32, 16), (60, 12), (-32, 16), (-60, 12))),
    "rare": ("rare", (232, 238, 248), (112, 120, 138), (140, 176, 255), (72, 134, 238), ((36, 12), (-36, 12))),
}


def make_unit_crown(kind, canvas=UNIT_CROWN):
    """Elite / rare portrait art: the ring of the matching kind with a soft glow behind it, swept metal spikes around the top
    and a gem set on the ring at 12 o'clock. Drawn on a canvas a little larger than the ring and shown centred on it."""
    ring_kind, m_top, m_bot, glow, gem, spikes = CROWNS[kind]
    S = canvas * SS
    c = S / 2
    r_ring = UNIT_RING / 2 * SS
    ys, xs = np.mgrid[0:S, 0:S]
    d = np.hypot(xs - c + 0.5, ys - c + 0.5)
    fall = np.clip(1.0 - (d - r_ring) / (c - r_ring), 0, 1) * (d >= r_ring - 2 * SS)
    img = np.zeros((S, S, 4), float)
    img[..., :3] = np.array(glow, float)
    img[..., 3] = (fall ** 1.6) * 120
    base = Image.fromarray(img.astype(np.uint8), "RGBA")
    # spikes: swept triangles, lit from the top, dark outline
    spk = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    metal = vgrad(S, S, m_top, m_bot)
    for ang, length in spikes:
        sgn = 1 if ang > 0 else -1
        a0 = math.radians(-90 + ang)
        a_b1, a_b2 = a0 - sgn * math.radians(12), a0 + sgn * math.radians(12)  # inner and outer base angle (mirrored on the left side)
        r_in = r_ring - 4 * SS
        tip_r = r_ring + length * SS
        tip_a = a0 + sgn * math.radians(20)                              # swept away from the centre line
        pts = [(c + r_in * math.cos(a_b1), c + r_in * math.sin(a_b1)),
               (c + (r_ring + length * 0.55 * SS) * math.cos(a0 + sgn * math.radians(3)), c + (r_ring + length * 0.55 * SS) * math.sin(a0 + sgn * math.radians(3))),
               (c + tip_r * math.cos(tip_a), c + tip_r * math.sin(tip_a)),
               (c + r_in * math.cos(a_b2), c + r_in * math.sin(a_b2))]
        m, dr = mask_of((S, S))
        dr.polygon(pts, fill=255)
        spk.alpha_composite(through(m, metal))
        ImageDraw.Draw(spk).line(pts + [pts[0]], fill=(52, 34, 10, 255), width=max(1, SS // 2))
    base.alpha_composite(spk)
    base = down(base, (canvas, canvas))
    off = (canvas - UNIT_RING) // 2
    base.alpha_composite(make_unit_ring(ring_kind), (off, off))
    # gem on the ring at 12 o'clock
    G = Image.new("RGBA", (canvas * SS, canvas * SS), (0, 0, 0, 0))
    gd = ImageDraw.Draw(G)
    gx, gy, gs = canvas * SS / 2, (off + 1.5) * SS, 4.2 * SS
    gd.polygon([(gx, gy - gs), (gx + gs * 0.8, gy), (gx, gy + gs), (gx - gs * 0.8, gy)], fill=gem + (255,), outline=(255, 238, 170, 255))
    gd.line((gx - gs * 0.35, gy - gs * 0.1, gx, gy - gs * 0.65), fill=(255, 255, 255, 190), width=SS)
    base.alpha_composite(down(G, (canvas, canvas)))
    return base


def _bilinear(img, xs, ys):
    """Bilinear sample of an HxWxC float image at float coords (outside = transparent)."""
    H, W = img.shape[:2]
    x0, y0 = np.floor(xs).astype(int), np.floor(ys).astype(int)
    fx, fy = (xs - x0)[..., None], (ys - y0)[..., None]
    def at(x, y):
        ok = ((x >= 0) & (x < W) & (y >= 0) & (y < H))[..., None]
        return np.where(ok, img[np.clip(y, 0, H - 1), np.clip(x, 0, W - 1)], 0)
    return (at(x0, y0) * (1 - fx) * (1 - fy) + at(x0 + 1, y0) * fx * (1 - fy) + at(x0, y0 + 1) * (1 - fx) * fy + at(x0 + 1, y0 + 1) * fx * fy)


def make_unit_dragon(canvas=UNIT_DRAGON, tuck=28, warp=0.55):
    """Elite / rare portrait art: a painted grayscale dragon ring (Tools/src/unit_dragon.webp, supplied artwork) whose inner edge is
    straightened toward a circle of radius `tuck` px (a partial polar remap: each angle slides radially, so the dragon hugs the 56 px portrait
    ring, which is drawn above it). Lifted so a runtime vertex colour (gold elite, silver rare) lands well; the game flips it."""
    src = Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "src", "unit_dragon.webp")).convert("RGBA")
    a8 = np.asarray(src.getchannel("A")) > 128
    H, W = a8.shape
    box = src.getchannel("A").point(lambda v: 255 if v > 128 else 0).getbbox()
    Y, X = np.mgrid[0:H, 0:W]
    near = np.hypot(X - (box[0] + box[2]) / 2, Y - (box[1] + box[3]) / 2) < 300
    cx, cy = X[(~a8) & near].mean(), Y[(~a8) & near].mean()                # centre of the hole
    n = 720
    th = np.linspace(0, 2 * np.pi, n, endpoint=False)
    rr = np.arange(100, 800)
    px = np.clip((cx + np.cos(th)[:, None] * rr).astype(int), 0, W - 1)
    py = np.clip((cy + np.sin(th)[:, None] * rr).astype(int), 0, H - 1)
    hit = a8[py, px]
    r_in = rr[np.argmax(hit, axis=1)].astype(float)                         # first opaque radius per angle
    k = 41                                                                  # smooth over ~20 deg: spikes keep their shape, the edge turns round
    pad = np.concatenate([r_in[-k:], r_in, r_in[:k]])
    s_in = np.convolve(pad, np.ones(k) / k, mode="same")[k:-k]
    f = 0.10                                                               # source px -> final px: keeps the painting's detail
    R0 = tuck / f
    med = float(np.median(s_in))
    prem = np.asarray(src, dtype=np.float32) / 255.0
    prem[..., :3] *= prem[..., 3:]
    # output polar grid at source resolution, then shrink: out radius r' <- source radius r' + s_in(theta) - R0
    N = 1400
    oy, ox = np.mgrid[0:N, 0:N].astype(float)
    dx, dy = ox - N / 2 + 0.5, oy - N / 2 + 0.5
    ro, to = np.hypot(dx, dy), np.mod(np.arctan2(dy, dx), 2 * np.pi)
    s = np.interp(to, np.append(th, 2 * np.pi), np.append(s_in, s_in[0]))
    rs = ro + s - R0 - (1 - warp) * (s - med)                               # partial: a full remap flattens the head
    warped = _bilinear(prem, cx + np.cos(to) * rs, cy + np.sin(to) * rs)
    warped[ro < 1] = 0
    ys, xs = np.nonzero(warped[..., 3] > 0.5)
    outer = np.hypot(xs - N / 2, ys - N / 2).max() * f
    assert outer <= canvas / 2 - 1, f"dragon too wide for the canvas: {outer:.1f} px"
    size = round(N * f)
    big = Image.fromarray((warped * 255).clip(0, 255).astype(np.uint8), "RGBA").resize((size, size), Image.LANCZOS)
    a = np.asarray(big, dtype=np.float32) / 255.0
    rgb = a[..., :3] / np.maximum(a[..., 3:], 1e-3)
    lum = np.clip(rgb.mean(axis=2), 0, 1) ** 0.62                           # lift the shadows: vertex colour multiplies
    img = Image.fromarray((np.clip(np.dstack([lum, lum, lum, a[..., 3]]), 0, 1) * 255).astype(np.uint8), "RGBA").filter(ImageFilter.UnsharpMask(0.8, 70, 2))
    out = Image.new("RGBA", (canvas, canvas), (0, 0, 0, 0))
    out.alpha_composite(img, ((canvas - size) // 2, (canvas - size) // 2))
    return out


# ---------------------------------------------------------------- skins
SKIN_PANELS = {
    # kind: (fill top, fill bottom, fill alpha, border top, border bottom, border width px, inner line RGB)
    "bar": ((34, 29, 24), (18, 16, 14), 235, (150, 104, 48), (92, 62, 28), 3, (232, 176, 64)),
    "unit": ((38, 31, 25), (20, 17, 14), 235, (170, 118, 50), (100, 68, 30), 4, (240, 190, 80)),
    "chat": ((26, 23, 20), (14, 13, 12), 215, (110, 80, 36), (70, 50, 24), 2, (190, 142, 56)),
}


def make_skin_panel(kind):
    """64x64 9-slice panel for the skin decorations (margin 16): bronze border, gold inner line, dark fill."""
    ft, fb, fa, bt, bb, bw, line = SKIN_PANELS[kind]
    W, R = 64 * SS, 13 * SS
    layer = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    layer.alpha_composite(through(rrect((W, W), SS, R - SS), vgrad(W, W, ft, fb, fa)))
    layer.alpha_composite(through(ring((W, W), 0, R, bw * SS), vgrad_a(W, W, bt + (255,), bb + (255,))))
    layer.alpha_composite(through(ring((W, W), bw * SS, R - bw * SS, SS), vgrad_a(W, W, line + (210,), line + (90,))))
    layer.alpha_composite(through(ring((W, W), (bw + 1) * SS, R - (bw + 1) * SS, SS), vgrad_a(W, W, (0, 0, 0, 90), (0, 0, 0, 0))))
    return down(layer, (64, 64))


def make_skin_ring():
    """256x256 ornamental ring for the minimap: transparent centre (radius ~98 px, the map shows through), bronze body,
    gold inner line, studs at the four points. Shown at ~1.3x the minimap's size, lit from the top left."""
    S = 256 * SS
    c = S / 2
    ys, xs = np.mgrid[0:S, 0:S]
    dx, dy = xs - c + 0.5, ys - c + 0.5
    r = np.sqrt(dx * dx + dy * dy) / SS
    light = 0.7 + 0.3 * np.cos(np.arctan2(dy, dx) - math.radians(-135))
    img = np.zeros((S, S, 4), float)

    def paint(m, color, mult=1.0):
        img[m, :3] = np.clip(np.array(color, float)[None, :] * (light[m] * (mult if np.isscalar(mult) else mult[m]))[:, None], 0, 255)
        img[m, 3] = 255

    sh = (r >= 123) & (r < 127)
    img[sh, :3] = 0
    img[sh, 3] = 120 * (1 - (r[sh] - 123) / 4)
    body = (r >= 97) & (r < 122)
    paint(body, (122, 86, 42), 0.8 + 0.35 * np.sin(np.pi * np.clip((r - 97) / 25, 0, 1)))
    paint((r >= 97) & (r < 99.5), (226, 174, 62))
    paint((r >= 99.5) & (r < 101), (30, 22, 12), 1.0)
    paint((r >= 118) & (r < 119.5), (34, 24, 12), 1.0)
    paint((r >= 119.5) & (r < 121.5), (196, 144, 50))
    paint((r >= 121.5) & (r < 123), (24, 18, 10), 1.0)
    base = Image.fromarray(img.astype(np.uint8), "RGBA")
    studs = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(studs)
    for k, ang in enumerate((-90, 0, 90, 180)):
        x, y = rot(110 * SS, 0, ang)
        sz = (11 if k == 0 else 8) * SS
        d.polygon([(c + x, c + y - sz), (c + x + sz * 0.8, c + y), (c + x, c + y + sz), (c + x - sz * 0.8, c + y)],
                  fill=(244, 200, 88, 255), outline=(30, 20, 8, 255), width=SS)
        d.ellipse((c + x - 2 * SS, c + y - 2 * SS, c + x + 2 * SS, c + y + 2 * SS), fill=(120, 40, 24, 255))
    for ang in (-45, 45, 135, 225):
        x, y = rot(110 * SS, 0, ang)
        d.ellipse((c + x - 2.5 * SS, c + y - 2.5 * SS, c + x + 2.5 * SS, c + y + 2.5 * SS), fill=(214, 162, 60, 255), outline=(30, 20, 8, 255), width=SS // 2)
    base.alpha_composite(studs)
    return down(base, (256, 256))


# ---------------------------------------------------------------- preview
# Loader animation: a goblin rummaging in a sack, tossing a coin. 8 frames of 64x64 in a 4x2 sheet (256x128).
GOB, GOB_LO = (110, 164, 66), (62, 108, 44)
SACK, SACK_LO = (150, 106, 60), (96, 64, 36)


def make_goblin_frame(i, n=8):
    S = SS
    img = Image.new("RGBA", (64 * S, 64 * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    t = i / n
    wob = 0.5 + 0.5 * math.sin(t * 2 * math.pi)
    hy = 31 - 7 * wob  # head centre: bobs in and out of the sack
    tilt = 2.0 * math.sin(t * 2 * math.pi + 1.0)

    def E(cx, cy, rx, ry, fill, outline=None):
        d.ellipse([(cx - rx) * S, (cy - ry) * S, (cx + rx) * S, (cy + ry) * S], fill=fill, outline=outline, width=S)

    def P(pts, fill):
        d.polygon([(x * S, y * S) for x, y in pts], fill=fill)

    E(32, 38, 21, 5, SACK_LO)  # sack mouth, inside
    # the tossed coin (drawn before the sack front so it rises out of it)
    p = t
    cx, cy = 38 + 12 * p, 38 - 30 * math.sin(math.pi * p)
    E(cx, cy, 4.2, 4.2, GOLD_LO)
    E(cx, cy, 3.4, 3.4 * (0.6 + 0.4 * abs(math.cos(p * 5))), GOLD_HI)
    # goblin: ears, head, eyes, nose, grin
    P([(32 - 9 + tilt, hy - 2), (32 - 23 + tilt, hy - 8 - 2 * wob), (32 - 10 + tilt, hy + 5)], GOB_LO)
    P([(32 + 9 + tilt, hy - 2), (32 + 23 + tilt, hy - 8 - 2 * wob), (32 + 10 + tilt, hy + 5)], GOB_LO)
    E(32 + tilt, hy, 11, 10, GOB)
    for sx in (-1, 1):
        E(32 + tilt + sx * 4.5, hy - 2, 3.3, 3.6, (250, 232, 120))
        E(32 + tilt + sx * 4.5 + tilt * 0.3, hy - 1.5, 1.4, 1.8, (30, 30, 24))
    P([(32 + tilt - 2, hy), (32 + tilt + 2, hy), (32 + tilt + tilt * 0.2, hy + 5)], GOB_LO)
    d.arc([(32 + tilt - 5) * S, (hy + 1) * S, (32 + tilt + 5) * S, (hy + 9) * S], 20, 160, fill=(40, 60, 30), width=S)
    # sack front with a tied rim
    P([(11, 38), (53, 38), (57, 62), (7, 62)], SACK)
    P([(11, 38), (17, 38), (14, 62), (7, 62)], SACK_LO)
    E(32, 62, 25, 2.2, SACK_LO)
    d.rectangle([11 * S, 36 * S, 53 * S, 40 * S], fill=GOLD_LO)
    d.rectangle([11 * S, 36 * S, 53 * S, 37.5 * S], fill=GOLD)
    # hands grabbing the rim, alternating
    for k, sx in enumerate((-1, 1)):
        up = 3 * (0.5 + 0.5 * math.sin(t * 4 * math.pi + k * math.pi))
        for fx in (-2.4, 0, 2.4):
            E(32 + sx * 17 + fx, 36 - up, 1.9, 2.6, GOB)
        E(32 + sx * 17, 38 - up, 4, 2.6, GOB)
    return down(img, (64, 64))


def make_goblin_sheet():
    sheet = Image.new("RGBA", (256, 128), (0, 0, 0, 0))
    for i in range(8):
        sheet.alpha_composite(make_goblin_frame(i), ((i % 4) * 64, (i // 4) * 64))
    return sheet


def make_upgrade_arrow(size=32, outline=(255, 255, 255), green=True, shift=88.0):
    """Bag "upgrade" arrow: supplied artwork (Tools/src/upgrade_arrow.webp, a gold arrow with cream trim and navy shadows) recoloured
    to green. Only the gold/cream hues are rotated, so the navy shadows stay navy. Cropped to its ink, padded square, shown ~16 px."""
    src = Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "src", "upgrade_arrow.webp")).convert("RGBA")
    src = src.crop(src.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox())
    a = src.getchannel("A")
    hsv = np.asarray(src.convert("RGB").convert("HSV")).astype(np.float32)
    h = hsv[..., 0] * 360.0 / 255.0
    warm = (h > 20) & (h < 70)                                   # gold and cream; navy (~215 deg) is left alone
    if green:
        hsv[..., 0] = np.where(warm, (h + shift) % 360.0, h) * 255.0 / 360.0
        hsv[..., 1] = np.where(warm, np.minimum(hsv[..., 1] * 1.12, 255), hsv[..., 1])
    rgb = Image.fromarray(hsv.round().clip(0, 255).astype(np.uint8), "HSV").convert("RGB")
    out = rgb.convert("RGBA")
    out.putalpha(a)
    # light outline drawn around the arrow's own shape (not around the slot): the alpha grown by ~1.2 px of the final size
    k = max(src.size) / float(size)
    r = max(1, int(round(1.2 * k)))
    pad = r + 2
    big = Image.new("RGBA", (out.width + 2 * pad, out.height + 2 * pad), (0, 0, 0, 0))
    big.alpha_composite(out, (pad, pad))
    grown = big.getchannel("A").filter(ImageFilter.MaxFilter(2 * r + 1)).filter(ImageFilter.GaussianBlur(k * 0.25))
    ring = Image.new("RGBA", big.size, outline + (255,))
    ring.putalpha(grown.point(lambda v: int(v * 0.8)))   # a light outline, not a solid one
    ring.alpha_composite(big)
    return fit_square(ring, size)


def make_preview(art, path):
    W, H = 1620, 1160
    # stand-in for the game world behind the translucent window
    yy, xx = np.mgrid[0:H, 0:W]
    world = np.zeros((H, W, 4), np.uint8)
    world[..., 0] = 40 + 30 * (xx / W)
    world[..., 1] = 70 + 40 * (1 - yy / H)
    world[..., 2] = 50
    world[..., 3] = 255
    sheet = Image.fromarray(world, "RGBA")
    MX, MY, MW, MH = 96, 30, 760, 520
    mock = Image.new("RGBA", (MW, MH), (0, 0, 0, 0))
    bg = nine_slice(art["window_bg"], MW, MH, 32)
    bg.putalpha(bg.getchannel("A").point(lambda v: int(v * 0.68)))  # default window opacity
    mock.alpha_composite(bg)
    mock.alpha_composite(nine_slice(art["frame"], MW, MH, 32))
    mock.alpha_composite(art["logo"].resize((40, 40), Image.LANCZOS), (24, 12))
    mock.alpha_composite(art["divider"].resize((MW - 60, 16), Image.LANCZOS), (30, 58))
    keys = list(PROFESSION_TINT)
    for i, k in enumerate(keys[:6]):
        x, y = 30 + (i % 2) * 350, 90 + (i // 2) * 110
        mock.alpha_composite(nine_slice(art["panel_hover" if i == 0 else "panel"], 340, 100, 10), (x, y))
        ban = art["banner"][k].resize((300, 75), Image.LANCZOS)
        mock.alpha_composite(ban, (x + 20, y + 12))
        mock.alpha_composite(nine_slice(art["bar_bg"], 150, 12, 4), (x + 20, y + 80))
        fill = ImageChops.multiply(art["bar_fill"].resize((90, 12), Image.BILINEAR), Image.new("RGBA", (90, 12), GOLD + (255,)))
        mock.alpha_composite(fill, (x + 20, y + 80))
    mock.alpha_composite(nine_slice(art["button"], 130, 30, 10), (30, 456))
    mock.alpha_composite(nine_slice(art["button_hover"], 130, 30, 10), (170, 456))
    mock.alpha_composite(nine_slice(art["button_primary"], 130, 30, 10), (310, 456))
    mock.alpha_composite(nine_slice(art["button_primary_hover"], 130, 30, 10), (450, 456))
    sheet.alpha_composite(mock, (MX, MY))
    # vertical profession tabs on the window's left flank (tucked 8px under the window border)
    for i, k in enumerate([164, 171, 202, 197, 186]):
        state = "side_tab_active" if i == 0 else "side_tab"
        ty = MY + 60 + i * 80
        sheet.alpha_composite(nine_slice(art[state], 84, 70, 16), (MX - 76, ty))
        gl = tab_art(k).resize((38, 38), Image.LANCZOS)
        if i:
            gl = ImageChops.multiply(gl, Image.new("RGBA", gl.size, (150, 120, 80, 255)))
        sheet.alpha_composite(gl, (MX - 76 + 19, ty + 6))
    sheet.alpha_composite(mock.crop((0, 0, 40, MH)), (MX, MY)) if False else None
    RX = 890
    sheet.alpha_composite(art["logo"], (RX, 30))
    sheet.alpha_composite(art["minimap"].resize((64, 64), Image.LANCZOS), (RX + 280, 60))
    sheet.alpha_composite(art["wordmark"], (RX, 300))
    for i, k in enumerate(keys):
        x, y = RX + (i % 2) * 330, 770 + (i // 2) * 56
        sheet.alpha_composite(art["banner"][k].resize((320, 80), Image.LANCZOS).crop((0, 0, 320, 52)), (x, y))
    for i, n in enumerate(ICONS):
        ic = art["icon"][n]
        tinted = ic if n.startswith("coin") else ImageChops.multiply(ic, Image.new("RGBA", ic.size, GOLD + (255,)))
        sheet.alpha_composite(tinted.resize((64, 64), Image.LANCZOS), (30 + i * 76, 590))
        sheet.alpha_composite(tinted, (30 + i * 76 + 16, 664))
    sheet.alpha_composite(art["glow"], (RX + 500, 40))
    # skin: ring around a stand-in minimap, then 1-row / 2-row bar panels, unit and chat panels
    mm = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    ImageDraw.Draw(mm).ellipse((256 / 2 - 99, 256 / 2 - 99, 256 / 2 + 99, 256 / 2 + 99), fill=(70, 110, 60, 255))
    sheet.alpha_composite(mm, (RX, 340))
    sheet.alpha_composite(art["skin_forge_ring"], (RX, 340))
    sheet.alpha_composite(nine_slice(art["skin_forge_bar"], 330, 56, 16), (RX + 280, 340))
    sheet.alpha_composite(nine_slice(art["skin_forge_bar"], 330, 110, 16), (RX + 280, 410))
    sheet.alpha_composite(nine_slice(art["skin_forge_unit"], 150, 56, 16), (RX + 280, 530))
    sheet.alpha_composite(nine_slice(art["skin_forge_chat"], 170, 56, 16), (RX + 440, 530))
    # unit frames: normal, elite and a mirrored target, on a stand-in game scene
    def unit_mock(ring, w=260, h=UNIT_RING, mirror=False, fill=(70, 196, 90), pct=0.62):
        D = h
        img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        plate_x = D // 2 if not mirror else 0
        img.alpha_composite(nine_slice(art["skin_forge_unit"], w - D // 2, h - 12, 16), (plate_x, 6))
        bx = D + 4 if not mirror else 6
        bw = w - D - 10
        img.alpha_composite(nine_slice(art["bar_bg"], bw, 17, 4), (bx, 23))
        bar = art["unit_bar"].resize((int((bw - 4) * pct), 13), Image.BILINEAR)
        img.alpha_composite(ImageChops.multiply(bar, Image.new("RGBA", bar.size, fill + (255,))), (bx + 2, 25))
        img.alpha_composite(nine_slice(art["bar_bg"], bw, 9, 4), (bx, 41))
        pw = art["unit_bar"].resize((int((bw - 4) * 0.8), 5), Image.BILINEAR)
        img.alpha_composite(ImageChops.multiply(pw, Image.new("RGBA", pw.size, (70, 110, 220, 255))), (bx + 2, 43))
        ImageDraw.Draw(img).text((bx + 2, 9), "Name of the unit", fill=(233, 223, 200, 255))
        px = 0 if not mirror else w - D
        disc = Image.new("RGBA", (D, D), (0, 0, 0, 0))
        ImageDraw.Draw(disc).ellipse((5, 5, D - 6, D - 6), fill=(96, 122, 160, 255))
        img.alpha_composite(disc, (px, 0))
        if ring.size[0] > D:  # elite / rare art: a larger canvas centred on the ring (it overflows the mock a little)
            e = (ring.size[0] - D) // 2
            big = Image.new("RGBA", (w + 2 * e, h + 2 * e), (0, 0, 0, 0))
            big.alpha_composite(img, (e, e))
            big.alpha_composite(ring, (px, 0))
            return big
        img.alpha_composite(ring, (px, 0))
        img.alpha_composite(art["unit_level"], (px + D - 22 if not mirror else px, h - 22))
        return img
    sheet.alpha_composite(unit_mock(art["unit_ring"]), (RX + 360, 140))
    sheet.alpha_composite(unit_mock(art["unit_ring_elite"], mirror=True, fill=(210, 64, 56), pct=0.35), (RX + 360 - 12, 210 - 12))
    sheet.alpha_composite(unit_mock(art["unit_ring_rare"], mirror=True, fill=(230, 200, 50), pct=0.9), (RX + 360 - 12, 290 - 12))
    sheet.alpha_composite(art["unit_ring_elite"], (RX + 640, 200))
    sheet.alpha_composite(art["unit_ring_rare"], (RX + 640, 280))
    # tab glyphs (white, tinted amber)
    for i, k in enumerate(PROFESSION_TINT):
        gl = tab_art(k)
        sheet.alpha_composite(gl, (30 + i * 76, 760))
    os.makedirs(os.path.dirname(path), exist_ok=True)
    sheet.convert("RGB").save(path)


# ---------------------------------------------------------------- frames (design rework)
# The frames are the split sheets of the design rework (repo root assets/frames/, see assets/manifest.csv).
# Each 9-slice slot takes one frame, resized to the height the slot always had, so the margins in UI/Theme.lua
# stay valid. Hover and primary states are the same frame brightened.
ASSET_ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets"))
ASSET_FRAMES = os.path.join(ASSET_ROOT, "frames")
ASSET_GREY = os.path.join(ASSET_ROOT, "gray")  # grey copy of every asset (grey_assets), the source of the accent-tinted copies
# key: (frame file, texture height px, brighten factor, hollow). hollow = remove the navy fill (window border overlay).
FRAME_SLOTS = {
    "frame": ("frame_large", 128, 1.0, True),
    "panel": ("frame_medium", 64, 1.0, False),
    "panel_hover": ("frame_medium", 64, 1.35, False),
    "button": ("bar_short", 32, 1.0, False),
    "button_hover": ("bar_short", 32, 1.35, False),
    "button_primary": ("bar_short", 32, 1.6, False),
    "button_primary_hover": ("bar_short", 32, 1.8, False),
    "card_frame": ("badge_square", 64, 1.0, True),
    "card_frame_hover": ("badge_square", 64, 1.35, True),
    "side_tab": ("plate_small", 64, 1.0, False),
    "side_tab_hover": ("plate_small", 64, 1.35, False),
    "side_tab_active": ("plate_small", 64, 1.6, False),
    "bar_bg": ("plate_thin", 16, 1.0, False),
}


def grey_assets():
    """Write assets/gray/<same tree>/*.png: grey copy of every asset PNG (to_mono: luminance, alpha kept)."""
    skip = {"gray", "_contact_sheets"}
    count = 0
    for root, dirs, files in os.walk(ASSET_ROOT):
        dirs[:] = [d for d in dirs if d not in skip]
        for name in files:
            if not name.endswith(".png"):
                continue
            src = os.path.join(root, name)
            dst = os.path.join(ASSET_GREY, os.path.relpath(src, ASSET_ROOT))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            to_mono(Image.open(src).convert("RGBA")).save(dst)
            count += 1
    return count


def _load_frame(path, height):
    im = Image.open(path).convert("RGBA")
    im = im.crop(im.getbbox())
    return im.resize((max(1, round(im.width * height / im.height)), height), Image.LANCZOS)


def make_frame_slot(asset, height, brighten=1.0, hollow=False, source=ASSET_FRAMES):
    """`source` gives the colours (ASSET_FRAMES or the grey copy); the navy fill is always found on the coloured asset,
    because a grey copy has no blue tint left to detect."""
    arr = np.asarray(_load_frame(os.path.join(source, asset + ".png"), height)).astype(np.float32)
    rgb, alpha = arr[..., :3], arr[..., 3]
    if asset == "plate_thin":
        # the health/progress bar plate has two cream rivets at its ends: they become the fill colour, so bars
        # show no mark at their tips. Found on the coloured asset (a grey copy loses the cream tint).
        ref_rgb = np.asarray(_load_frame(os.path.join(ASSET_FRAMES, asset + ".png"), height)).astype(np.float32)[..., :3]
        rivet = (ref_rgb.mean(axis=2) > 170) & (ref_rgb.max(axis=2) - ref_rgb.min(axis=2) < 70)
        h, w = rivet.shape
        fill = np.median(ref_rgb[h // 4:3 * h // 4, w // 4:3 * w // 4].reshape(-1, 3), axis=0)
        rgb = rgb.copy()
        rgb[rivet] = fill if source == ASSET_FRAMES else rgb[~rivet].mean(axis=0)
        # the blur around a rivet leaves a lighter speck the colour test misses: inside the border, flatten anything brighter than the fill
        inner = np.zeros((h, w), bool)
        inner[4:h - 4, 4:w - 4] = True
        lum = ref_rgb.mean(axis=2)
        speck = inner & (lum > np.median(lum[h // 4:3 * h // 4, w // 4:3 * w // 4]) + 18)
        rgb[speck] = fill if source == ASSET_FRAMES else rgb[inner & ~speck].mean(axis=0)
    if brighten != 1.0:
        rgb = np.clip(rgb * brighten, 0, 255)
    if hollow:
        ref = np.asarray(_load_frame(os.path.join(ASSET_FRAMES, asset + ".png"), height)).astype(np.float32)
        navy = ref[..., :3].mean(axis=2) < 80  # the frame's dark fill (navy or brown); the gold border is lighter
        alpha = np.where(navy, 0, alpha)
    return Image.fromarray(np.dstack([rgb, alpha]).round().clip(0, 255).astype(np.uint8), "RGBA")


# ---------------------------------------------------------------------------------------------------------------------
# Class kit art (Art/Class): white shapes, the alpha carries everything; the addon tints them at runtime (class colour,
# urgency red) and draws them additively. Theme independent: one copy for forge and steel.
# ---------------------------------------------------------------------------------------------------------------------
CLASS_RGB = {"WARRIOR": (198, 155, 109), "PALADIN": (244, 140, 186), "HUNTER": (170, 211, 114), "ROGUE": (255, 244, 104),
             "PRIEST": (255, 255, 255), "SHAMAN": (0, 112, 221), "MAGE": (63, 199, 235), "WARLOCK": (135, 136, 238),
             "DRUID": (255, 124, 10)}


def white_alpha(a):
    """RGBA image, white, alpha from a float array in 0..1."""
    a = np.clip(a, 0, 1)
    arr = np.zeros(a.shape + (4,), np.uint8)
    arr[..., :3] = 255
    arr[..., 3] = (a * 255).astype(np.uint8)
    return Image.fromarray(arr, "RGBA")


def _grid(w, h):
    ys, xs = np.mgrid[0:h, 0:w]
    return (xs + 0.5) / w * 2 - 1, (ys + 0.5) / h * 2 - 1  # -1..1


def make_halo(size=64):
    """Soft glow around an icon: the icon covers the middle 1/1.7 of the texture; the glow peaks just outside its edge."""
    x, y = _grid(size, size)
    d = (np.abs(x) ** 4 + np.abs(y) ** 4) ** 0.25  # rounded square distance
    edge = 1 / 1.7
    out = np.exp(-((d - edge * 1.02) / 0.16) ** 2)
    out = np.where(d < edge * 1.02, out * 0.85, out)
    return white_alpha(out * np.clip((1 - d) / 0.12, 0, 1))


def make_orbit(size=64):
    """A faint ring with one bright comet: rotated by the addon, the comet orbits the icon."""
    x, y = _grid(size, size)
    r = np.sqrt(x ** 2 + y ** 2)
    ring = np.exp(-((r - 0.82) / 0.05) ** 2)
    ang = (np.degrees(np.arctan2(-y, x)) + 360) % 360  # comet head at 0 deg, tail going counter-clockwise
    tail = np.clip(1 - ang / 140.0, 0, 1) ** 2
    head = np.exp(-((x - 0.82) ** 2 + y ** 2) / 0.006)
    return white_alpha(ring * (0.18 + 0.82 * tail) + head * 0.9)


def make_flash(size=64):
    """White flash over an icon: nearly flat, brighter centre, soft rim."""
    x, y = _grid(size, size)
    d = (np.abs(x) ** 6 + np.abs(y) ** 6) ** (1 / 6)
    core = np.exp(-(x ** 2 + y ** 2) / 0.5)
    return white_alpha((0.55 + 0.45 * core) * np.clip((1 - d) / 0.15, 0, 1))


def make_wave(size=64):
    """A thin soft ring (it widens and fades)."""
    x, y = _grid(size, size)
    r = np.sqrt(x ** 2 + y ** 2)
    return white_alpha(np.exp(-((r - 0.8) / 0.07) ** 2) + 0.25 * np.exp(-((r - 0.72) / 0.12) ** 2))


def make_full(w=128, h=16):
    """Glow band over a full row of points (stretched over the row)."""
    x, y = _grid(w, h)
    return white_alpha(np.exp(-(y / 0.55) ** 2) * np.clip((1 - np.abs(x)) / 0.08, 0, 1) * 0.9)


def make_edge_spark(w=16, h=32):
    """The bright edge of a cooldown sweep / the head of a timer bar."""
    x, y = _grid(w, h)
    return white_alpha(np.exp(-(x / 0.22) ** 2) * np.exp(-(y / 0.75) ** 2) + 0.6 * np.exp(-(x / 0.08) ** 2) * np.exp(-(y / 0.95) ** 4))


EDGE_W, EDGE_H = 128, 256  # shown at 128x256 by default: 1:1 (no mipmaps in the client)


def _edge_canvas():
    return Image.new("L", (EDGE_W * SS, EDGE_H * SS), 0)


def _crescent(d, s, width=0.05):
    """The common frame of every class: a crescent bowing outwards (left), its hollow facing the screen centre (right)."""
    W, H = EDGE_W * s, EDGE_H * s
    pts = []
    for i in range(41):
        t = i / 40
        a = math.pi * (t - 0.5)
        pts.append((W * (0.97 - 0.5 * math.cos(a)), H * (0.06 + 0.88 * t)))
    d.line(pts, fill=255, width=int(W * width))
    return pts


def _glowed(mask, blur=6, core=1.0, glow=0.75):
    """Downscaled shape with a soft glow under it."""
    m = mask.resize((EDGE_W, EDGE_H), Image.LANCZOS)
    g = m.filter(ImageFilter.GaussianBlur(blur))
    a = np.maximum(np.array(m, float) / 255 * core, np.array(g, float) / 255 * 1.6 * glow)
    # fade towards the top and bottom tips
    ys = (np.arange(EDGE_H) + 0.5) / EDGE_H
    a *= np.clip(np.sin(ys * math.pi) * 1.6, 0, 1)[:, None]
    return white_alpha(a)


def edge_art(cls):
    s = SS
    W, H = EDGE_W * s, EDGE_H * s
    m = _edge_canvas()
    d = ImageDraw.Draw(m)
    arc = _crescent(d, s)
    lw = int(W * 0.035)
    if cls == "WARRIOR":  # jagged blade teeth along the crescent
        for i in range(4, 37, 4):
            x, y = arc[i]
            d.polygon([(x, y - H * 0.03), (x - W * 0.2, y), (x, y + H * 0.03)], fill=255)
    elif cls == "PALADIN":  # rays from a point beyond the right edge, and a small cross in the middle
        cx, cy = W * 1.05, H * 0.5
        for i in range(9, 33, 3):
            x, y = arc[i]
            d.line([(x, y), (x + (cx - x) * 0.25, y + (cy - y) * 0.25)], fill=255, width=lw)
        x, y = arc[20]
        d.rectangle([x - W * 0.25, y - H * 0.012, x - W * 0.05, y + H * 0.012], fill=255)
        d.rectangle([x - W * 0.16, y - H * 0.06, x - W * 0.14, y + H * 0.06], fill=255)
    elif cls == "HUNTER":  # fletching: pairs of feathers along the shaft
        for i in range(6, 35, 5):
            x, y = arc[i]
            d.polygon([(x, y), (x - W * 0.28, y - H * 0.05), (x - W * 0.22, y + H * 0.005)], fill=255)
            d.polygon([(x, y + H * 0.02), (x - W * 0.25, y + H * 0.065), (x - W * 0.2, y + H * 0.03)], fill=200)
    elif cls == "ROGUE":  # three curved slashes across the crescent
        for k, yy in enumerate((0.3, 0.5, 0.7)):
            pts = [(W * (0.15 + 0.7 * t), H * (yy - 0.08 + 0.16 * t * t)) for t in [i / 20 for i in range(21)]]
            d.line(pts, fill=255, width=int(lw * (1.3 - 0.25 * k)))
    elif cls == "PRIEST":  # feathers of a wing
        for i in range(5, 38, 3):
            x, y = arc[i]
            ln = W * (0.18 + 0.22 * math.sin(math.pi * i / 40))
            d.ellipse([x - ln, y - H * 0.012, x, y + H * 0.012], fill=255)
    elif cls == "SHAMAN":  # a lightning bolt along the crescent
        pts, flip = [], 1
        for i in range(2, 39, 4):
            x, y = arc[i]
            pts.append((x - flip * W * 0.12, y))
            flip = -flip
        d.line(pts, fill=255, width=int(lw * 1.4), joint="curve")
    elif cls == "MAGE":  # arcane circles and four-point stars
        for i in (8, 20, 32):
            x, y = arc[i]
            r = W * 0.13
            d.ellipse([x - r - W * 0.1, y - r, x + r - W * 0.1, y + r], outline=255, width=lw)
        for i in (14, 26):
            x, y = arc[i]
            d.polygon(star4(x - W * 0.12, y, W * 0.12, W * 0.03), fill=255)
    elif cls == "WARLOCK":  # fel flames licking outwards
        for i in range(4, 37, 4):
            x, y = arc[i]
            h = H * 0.045
            d.polygon([(x, y - h), (x - W * 0.3, y - h * 1.8), (x - W * 0.12, y), (x - W * 0.24, y + h * 0.8), (x, y + h)], fill=255)
    elif cls == "DRUID":  # leaves on a vine
        for k, i in enumerate(range(5, 37, 4)):
            x, y = arc[i]
            side = -1 if k % 2 == 0 else -0.6
            cx, cy = x + side * W * 0.16, y + (H * 0.02 if k % 2 else -H * 0.02)
            d.ellipse([cx - W * 0.12, cy - H * 0.025, cx + W * 0.12, cy + H * 0.025], fill=255)
    return _glowed(m)


def make_class_preview(art, path):
    """Every class edge tinted with its colour on a dark field, plus the icon effects."""
    W, H = 9 * 140 + 20, EDGE_H + 150
    sheet = Image.new("RGBA", (W, H), (22, 24, 30, 255))
    for i, cls in enumerate(CLASS_RGB):
        im = art["edge_" + cls]
        tint = Image.new("RGBA", im.size, CLASS_RGB[cls] + (255,))
        tinted = ImageChops.multiply(im, tint)
        sheet.alpha_composite(tinted, (10 + i * 140, 10))
    x = 10
    for name in ("halo", "orbit", "flash", "wave", "full", "edge_spark"):
        im = art[name]
        tint = Image.new("RGBA", im.size, (255, 196, 64, 255))
        sheet.alpha_composite(ImageChops.multiply(im, tint).resize((im.width * 2, im.height * 2), Image.LANCZOS), (x, EDGE_H + 20))
        x += im.width * 2 + 20
    os.makedirs(os.path.dirname(path), exist_ok=True)
    sheet.save(path)


def make_class_art():
    art = {"halo": make_halo(), "orbit": make_orbit(), "flash": make_flash(), "wave": make_wave(), "full": make_full(),
           "edge_spark": make_edge_spark()}
    for cls in CLASS_RGB:
        art["edge_" + cls] = edge_art(cls)
    return art



def main():
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default=os.path.join(here, "..", "Art"))
    ap.add_argument("--preview", default=os.path.join(here, "art", "preview.png"))
    a = ap.parse_args()
    out = os.path.abspath(a.out)

    print("grey copies of assets:", grey_assets())
    art = {
        "bg_slate": make_slate(), "vignette": make_vignette(), "glow": make_glow(),
        "window_bg": make_window_bg(),
        "hud_bg": make_hud_bg(), "hud_border": make_hud_border(),
        "bar_fill": make_bar_fill(), "divider": make_divider(), "zone_sep": make_zone_sep(), "hearth_badge": make_hearth_badge(), "bag_ring": make_bag_ring(),
        "logo": make_logo(), "logo_small": make_logo(64), "wordmark": make_wordmark(),
        "tab_glow": make_tab_glow(), "book_medallion": make_book_medallion(52),
        "banner": {k: make_banner_preview(k) for k in PROFESSION_TINT},
        "icon": {n: (draw_icon(n).resize((16, 16), Image.LANCZOS) if n.startswith("tp_") else draw_icon(n)) for n in ICONS},
    }
    art.update({key: make_frame_slot(*spec) for key, spec in FRAME_SLOTS.items()})
    art["minimap"] = art["logo"].resize((64, 64), Image.LANCZOS)
    for kind in SKIN_PANELS:
        art["skin_forge_" + kind] = make_skin_panel(kind)
    art["skin_forge_ring"] = make_skin_ring()
    art["unit_bar"], art["unit_mask"], art["unit_mask_inv"] = make_unit_bar(), make_unit_mask(), make_unit_mask_inv()
    art["unit_ring"], art["unit_ring_elite"], art["unit_ring_rare"] = make_unit_ring("normal"), make_unit_crown("elite"), make_unit_crown("rare")
    art["unit_dragon"] = make_unit_dragon()
    art["recap_ring"] = make_unit_ring("elite", 96)  # the Leveling recap portrait: gold studded rim, shown 1:1 at 96 px
    art["unit_level"] = make_hearth_badge(22)
    art["die20"] = make_die20()
    for shape in FEATHER_SHAPES:
        art["feather_" + shape] = make_feather_mask(shape)
    for kind in ("smooth", "glass", "stripe", "brushed"):
        art["bar_" + kind] = make_bar_texture(kind)

    steel = dict(art)
    for name in THEME_ART:
        save(art[name], os.path.join(out, "forge", name + ".tga"))
        steel[name] = to_steel(art[name])
        save(steel[name], os.path.join(out, "steel", name + ".tga"))
    # accent copies: frames come from the grey assets (same slot settings), the rest is grey-scaled from the Art
    grey_frames = {key: make_frame_slot(asset, h, b, hollow, os.path.join(ASSET_GREY, "frames"))
                   for key, (asset, h, b, hollow) in FRAME_SLOTS.items()}
    for name in ACCENT_ART:
        save(grey_frames.get(name) or to_mono(art[name]), os.path.join(out, "mono", name + ".tga"))
    for k in PROFESSION_TINT:
        save(make_profession_icon(k, 128, grey=True), os.path.join(out, "Glyph", "%d.tga" % k))
    for k in PROFESSION_TINT:
        save(tab_art(k), os.path.join(out, "Tab", "%d.tga" % k))
    os.makedirs(os.path.join(out, "mono", "Control"), exist_ok=True)

    def save_control(img, fname):
        # the design colours as drawn, plus a grey copy that Theme tints with the accent colour
        save(img, os.path.join(out, "Control", fname))
        save(to_mono(img), os.path.join(out, "mono", "Control", fname))

    for key, (name, factor) in CONTROL_SINGLE.items():
        save_control(brighten_asset(name, factor), key + ".tga")
    for key, (name, factor, clear) in CONTROL_THREE.items():
        for pos, piece in three_slice_pieces(brighten_asset(name, factor, clear)).items():
            save_control(piece, f"{key}_{pos}.tga")
    for pos, piece in stepper_cells(brighten_asset("stepper", 1.0)).items():
        save_control(piece, f"stepper_{pos}.tga")
    for key, (folder, name) in SETTINGS_ICONS.items():
        save(make_sheet_icon(folder, name), os.path.join(out, "Icon", key + ".tga"))
    for key, (folder, name) in SOLID_ICONS.items():
        save(make_sheet_icon(folder, name, variant="solid"), os.path.join(out, "Icon", key + ".tga"))
    for n, im in art["icon"].items():
        save(im, os.path.join(out, "Icon", n + ".tga"))
    save(make_upgrade_arrow(), os.path.join(out, "Icon", "upgrade.tga"))  # coloured (green, white outline): never tinted
    save(make_upgrade_arrow(outline=(255, 226, 130), green=False), os.path.join(out, "Icon", "upgrade_pref.tga"))
    save(make_upgrade_arrow(outline=(200, 230, 255), shift=150.0), os.path.join(out, "Icon", "upgrade_off.tga"))  # cyan: a piece kept for your other spec  # fully gold (the supplied colours): the preferred Pawn scale
    gob = make_goblin_sheet()
    save(gob, os.path.join(out, "Anim", "goblin.tga"))
    bgp = Image.new("RGBA", gob.size, (24, 24, 28, 255)); bgp.alpha_composite(gob)
    bgp.resize((768, 384), Image.NEAREST).save(os.path.join(here, "art", "goblin_preview.png"))
    class_art = make_class_art()
    for name, im in class_art.items():
        save(im, os.path.join(out, "Class", name + ".tga"))
    make_class_preview(class_art, os.path.join(here, "art", "class_preview.png"))
    make_preview(art, a.preview)
    make_preview(steel, a.preview.replace(".png", "_steel.png"))
    print("wrote", out, "and", a.preview)


if __name__ == "__main__":
    main()
