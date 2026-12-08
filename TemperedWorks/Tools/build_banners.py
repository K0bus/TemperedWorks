#!/usr/bin/env python3
"""Generate TemperedWorks_Journal/Banners/<instance id>.tga: the dungeon pictures of Wowhead's Forever dungeon journal, cropped
to 4:1 and shrunk to 512x128 (the Journal's banner shows a band of it). Run when new dungeons get a picture.

Usage:  python3 -I TemperedWorks/Tools/build_banners.py --cache DIR [--out TemperedWorks_Journal/Banners]

DIR is a dedicated directory for the downloaded pages and pictures (untrusted data: only decoded by Pillow). Prints the instance
ids that now have a picture: paste them in LG.BANNERS of Data/Legacy.lua.
Instances with several wings (Scarlet Monastery, Dire Maul, Blackrock Spire, Stratholme) use the picture of the wing in PREFER.
"""
import argparse, io, json, os, re, sys, urllib.request
from PIL import Image

PAGE = "https://www.wowhead.com/forever/dungeon-journal"
# Wowhead area id -> journal instance (map) id: the same table as ZONES in Tools/build_journal.py
AREA = {16919: 3065, 16611: 2999, 16732: 2998, 16544: 2959, 2437: 389, 718: 43, 1581: 36, 209: 33, 719: 48, 491: 47, 717: 34,
        721: 90, 796: 189, 722: 129, 1337: 70, 1176: 209, 2100: 349, 1477: 109, 1584: 230, 2557: 429, 2057: 289, 1583: 229, 2017: 329,
        16620: 2994, 16554: 2974, 16550: 2970, 16667: 3001, 16842: 3039}
PREFER = {"scarlet-monastery-cathedral", "dire-maul-west", "upper-blackrock-spire", "stratholme-live"}
W, H = 512, 128
FOCUS = 0.42  # vertical centre of the crop (0 top, 1 bottom): scenery rather than floor


def get(url, cache):
    path = os.path.join(cache, re.sub(r"[^A-Za-z0-9._-]", "_", url.split("//", 1)[1]))
    if not os.path.exists(path):
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        with open(path, "wb") as f:
            f.write(data)
    with open(path, "rb") as f:
        return f.read()


def crop(img):
    img = img.convert("RGB")
    w, h = img.size
    ch = min(h, round(w * H / W))  # a 4:1 band as wide as the picture
    top = max(0, min(h - ch, round(h * FOCUS - ch / 2)))
    if ch == h and w > h * W / H:  # already wider than 4:1: crop the sides
        cw = round(h * W / H)
        img = img.crop(((w - cw) // 2, 0, (w - cw) // 2 + cw, h))
    else:
        img = img.crop((0, top, w, top + ch))
    return img.resize((W, H), Image.LANCZOS).convert("RGBA")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--cache", required=True)
    ap.add_argument("--out", default="TemperedWorks_Journal/Banners")
    a = ap.parse_args()
    os.makedirs(a.cache, exist_ok=True)
    os.makedirs(a.out, exist_ok=True)
    html = get(PAGE, a.cache).decode("utf-8").replace("\\/", "/")
    seen, done = {}, []
    for m in re.finditer(r'"slug":"([a-z0-9-]+)","name":"[^"]+","kind":"\w+","listGroup":"\w+","status":"\w+","areaId":(\d+),"image":\{"id":\d+,"url":"([^"]+)"', html):
        slug, area, url = m.group(1), int(m.group(2)), m.group(3)
        inst = AREA.get(area)
        if not inst:
            print("no instance for area", area, slug, file=sys.stderr)
            continue
        if inst in seen and slug not in PREFER:
            continue
        if inst in seen and seen[inst] in PREFER and slug not in PREFER:
            continue
        seen[inst] = slug
        img = crop(Image.open(io.BytesIO(get(url, a.cache))))
        img.save(os.path.join(a.out, "%d.tga" % inst), format="TGA")
        done.append(inst)
    print("BANNERS = { %s }" % ", ".join("[%d] = true" % i for i in sorted(set(done))))


if __name__ == "__main__":
    main()
