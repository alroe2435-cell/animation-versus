#!/usr/bin/env python3
"""Create review catalogs for full gameplay frames and HUD/background regions.

These are source-derived review assets, not automatically approved final game art.
"""
from pathlib import Path
import os
import cv2
from PIL import Image, ImageDraw

ROOT = Path("output")
FRAMES = sorted((ROOT / "frames").glob("frame_*.png"))
FPS = float(os.getenv("SAMPLE_FPS", "1"))
START = float(os.getenv("START_SECONDS", "0"))
if not FRAMES:
    raise SystemExit("No sampled frames found.")

def build_sheet(items, target, label, thumb_size, columns=4):
    if not items:
        return
    w, h = thumb_size
    cell_h = h + 28
    for offset in range(0, len(items), 48):
        batch = items[offset:offset + 48]
        rows = (len(batch) + columns - 1) // columns
        canvas = Image.new("RGB", (columns * w, rows * cell_h), "#202630")
        draw = ImageDraw.Draw(canvas)
        for i, (path, image, timestamp) in enumerate(batch):
            image.thumbnail((w - 8, h - 8))
            x, y = (i % columns) * w, (i // columns) * cell_h
            tile = Image.new("RGB", (w, h), "#303b49")
            tile.paste(image.convert("RGB"), ((w-image.width)//2, (h-image.height)//2))
            canvas.paste(tile, (x, y))
            draw.text((x + 5, y + h + 4), f"{timestamp:.2f}s | {path.stem}", fill="white")
        suffix = offset // 48 + 1
        canvas.save(ROOT / f"{label}-review-{suffix:03d}.jpg", quality=91)

full, top_hud, bottom_hud = [], [], []
for i, path in enumerate(FRAMES):
    frame = cv2.imread(str(path), cv2.IMREAD_COLOR)
    if frame is None:
        continue
    h, w = frame.shape[:2]
    rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
    im = Image.fromarray(rgb)
    t = START + i / FPS
    full.append((path, im, t))
    top_hud.append((path, im.crop((0, 0, w, int(h * 0.22))), t))
    bottom_hud.append((path, im.crop((0, int(h * 0.78), w, h)), t))

build_sheet(full, ROOT, "full-frame", (320, 180))
build_sheet(top_hud, ROOT, "top-hud", (320, 90))
build_sheet(bottom_hud, ROOT, "bottom-hud", (320, 90))
print(f"Catalogued {len(full)} full frames, top HUD strips and bottom HUD strips.")
