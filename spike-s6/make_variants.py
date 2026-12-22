"""Spike S6 (#9): resize/compress the eval photos into variants (git-ignored).

Usage: python spike-s6/make_variants.py
Writes spike-s6/photos/<variant>/foto-NN.jpg and prints sizes.
"""
import shutil
from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "evals" / "photos"
OUT = Path(__file__).resolve().parent / "photos"
# (label, long side in px or None for the original file, JPEG quality)
VARIANTS = [("orig", None, None), ("1536-q85", 1536, 85), ("1024-q85", 1024, 85),
            ("768-q85", 768, 85), ("512-q85", 512, 85), ("1024-q60", 1024, 60)]

for label, side, quality in VARIANTS:
    folder = OUT / label
    folder.mkdir(parents=True, exist_ok=True)
    sizes = []
    for photo in sorted(SRC.glob("foto-*.jpg")):
        target = folder / photo.name
        if side is None:
            shutil.copyfile(photo, target)
        else:
            image = ImageOps.exif_transpose(Image.open(photo)).convert("RGB")
            image.thumbnail((side, side), Image.LANCZOS)
            image.save(target, "JPEG", quality=quality, optimize=True)
        sizes.append(target.stat().st_size)
    print(f"{label:9} median {sorted(sizes)[len(sizes)//2]/1024:6.0f} KB  max {max(sizes)/1024:6.0f} KB")
