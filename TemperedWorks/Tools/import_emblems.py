"""Cut the profession icons out of Tools/emblems_src.png (AI-generated 4x3 sheet with a transparent background) into
Art/Emblem/<skillLine>.tga (full colour, alpha kept, 128x128). Test art: delete Art/Emblem and empty Theme.Emblems to go back.
Run: python3 -I TemperedWorks/Tools/import_emblems.py"""
import os
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
KEYS = [171, 197, 333, 164,   # alchemy, tailoring, enchanting, forge
        202, 165, 393, 182,   # engineering, leather, skinning, herbalism
        186, 185, 356, 129]   # mining, cooking, fishing, first aid
OUT = 128

sheet = Image.open(os.path.join(HERE, "emblems_src.png")).convert("RGBA")
cw, ch = sheet.width // 4, sheet.height // 3
out = os.path.join(HERE, "..", "Art", "Emblem")
os.makedirs(out, exist_ok=True)
for i, key in enumerate(KEYS):
    c = sheet.crop(((i % 4) * cw, (i // 4) * ch, (i % 4 + 1) * cw, (i // 4 + 1) * ch))
    c = c.crop(c.getchannel("A").point(lambda v: 255 if v > 8 else 0).getbbox())
    s = max(c.size)
    sq = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    sq.paste(c, ((s - c.width) // 2, (s - c.height) // 2))
    full = Image.new("RGBA", (OUT, OUT), (0, 0, 0, 0))
    full.paste(sq.resize((OUT - 8, OUT - 8), Image.LANCZOS), (4, 4))
    full.save(os.path.join(out, "%d.tga" % key), format="TGA")
    print("emblem", key)
