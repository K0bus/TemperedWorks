"""Build Art/card_metal.tga (grey ornate frame, transparent centre) from Tools/card_metal_src.png (AI-generated frame).
9-slice it with Theme.CARD_METAL_MARGINS and tint it with the profession colour. Test art, delete both files to go back.
Run: python3 -I TemperedWorks/Tools/import_card_metal.py"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
SCALE, DARK, GRAD, RING = 0.75, 105, 14, 15
src = Image.open(os.path.join(HERE, "card_metal_src.png")).convert("RGBA")
src = src.resize((round(src.width * SCALE), round(src.height * SCALE)), Image.LANCZOS)
w, h = src.size
# the slate fill = dark pixels connected to the centre: it becomes transparent, the metal and its ornaments stay
lum = np.array(src.convert("L").filter(ImageFilter.GaussianBlur(1.2))).astype(float)
gy, gx = np.gradient(lum)
slate = (lum < DARK) & (np.hypot(gx, gy) < GRAD)
slate[:RING] = slate[-RING:] = False   # the metal bands (as dark as the slate) stay: the fill may not reach the outer ring
slate[:, :RING] = slate[:, -RING:] = False
mark = Image.fromarray(np.where(slate, 255, 0).astype(np.uint8)).convert("RGB")
ImageDraw.floodfill(mark, (w // 2, h // 2), (255, 0, 255))
fill = np.array(mark)[..., 1] == 0
fill &= slate
fill = np.array(Image.fromarray((fill * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(3)))  # eat the dark rim too
a = np.array(src.getchannel("A")).astype(float)
soft = np.array(Image.fromarray(fill).filter(ImageFilter.GaussianBlur(0.8))).astype(float) / 255
src.putalpha(Image.fromarray((a * (1 - soft)).astype(np.uint8)))
# lift the greys a little so a colour tint stays readable
px = np.array(src).astype(float)
px[..., :3] = np.clip(px[..., :3] * 1.45 + 12, 0, 255)
out = Image.fromarray(px.astype(np.uint8))
out.save(os.path.join(HERE, "..", "Art", "card_metal.tga"), format="TGA")
print("card_metal", out.size)
