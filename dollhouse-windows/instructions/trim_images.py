#!/usr/bin/env python3
"""Make the rendered PNGs in img/ transparent (background -> alpha) and crop them."""
from PIL import Image
import glob, os
os.chdir(os.path.dirname(os.path.abspath(__file__)))
for f in glob.glob('img/*.png'):
    im = Image.open(f).convert('RGBA'); px = im.load(); w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if min(r, g, b) >= 244: px[x, y] = (255, 255, 255, 0)
    bb = im.getchannel('A').getbbox()
    if bb: im = im.crop((max(0, bb[0]-8), max(0, bb[1]-8), min(w, bb[2]+8), min(h, bb[3]+8)))
    im.save(f)
