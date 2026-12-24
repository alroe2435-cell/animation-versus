#!/usr/bin/env python3
"""Extract only saturated stick-figure character silhouettes from gameplay frames.

This deliberately does not run generic whole-frame background removal. It finds
small, saturated character-color components in the central gameplay viewport,
joins nearby body parts, expands the mask slightly to retain dark outlines, and
writes transparent character-only crops plus a review sheet.
"""
from __future__ import annotations
import csv, json
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path("output")
FRAMES = ROOT / "frames"
OUT = ROOT / "characters"
OUT.mkdir(parents=True, exist_ok=True)

# HSV hue bands cover the bright player colors seen in the gameplay footage.
PALETTE = [
    ("red", 0, 9), ("orange", 9, 25), ("yellow", 25, 38),
    ("green", 38, 88), ("cyan", 88, 102), ("blue", 102, 132),
    ("purple", 132, 160), ("magenta", 160, 179),
]
MIN_AREA = 450
MAX_AREA = 26000
CLOSE_KERNEL = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (25, 25))
EDGE_KERNEL = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9))
rows = []
thumbs = []

for frame_path in sorted(FRAMES.glob("frame_*.png")):
    bgr = cv2.imread(str(frame_path), cv2.IMREAD_COLOR)
    if bgr is None:
        continue
    h, w = bgr.shape[:2]
    hsv = cv2.cvtColor(bgr, cv2.COLOR_BGR2HSV)
    # Exclude commentator panels, player portrait icons, and bottom HUD.
    roi = np.zeros((h, w), dtype=np.uint8)
    roi[int(h * 0.43):int(h * 0.84), int(w * 0.06):int(w * 0.94)] = 255

    frame_candidates = []
    for color_name, hue_lo, hue_hi in PALETTE:
        core = cv2.inRange(hsv, np.array([hue_lo, 165, 95]), np.array([hue_hi, 255, 255]))
        core = cv2.bitwise_and(core, roi)
        core = cv2.morphologyEx(core, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
        joined = cv2.morphologyEx(core, cv2.MORPH_CLOSE, CLOSE_KERNEL)
        count, labels, stats, _ = cv2.connectedComponentsWithStats(joined, 8)
        for label in range(1, count):
            x, y, bw, bh, area = map(int, stats[label])
            if area < MIN_AREA or area > MAX_AREA:
                continue
            if bw < 16 or bh < 28 or bw > int(w * 0.22) or bh > int(h * 0.34):
                continue
            ratio = bw / max(bh, 1)
            if ratio < 0.12 or ratio > 2.8:
                continue
            if y < int(h * 0.43) or y + bh > int(h * 0.84):
                continue

            # Keep only the actual saturated player pixels in this component,
            # then add a narrow margin to preserve the black stick-figure edge.
            component = (labels == label).astype(np.uint8) * 255
            raw = cv2.bitwise_and(core, component)
            alpha = cv2.dilate(raw, EDGE_KERNEL, iterations=1)
            # Crop to the mask bounds with a small safety margin.
            ys, xs = np.where(alpha > 0)
            if len(xs) == 0:
                continue
            pad = 5
            x0, x1 = max(0, int(xs.min()) - pad), min(w, int(xs.max()) + pad + 1)
            y0, y1 = max(0, int(ys.min()) - pad), min(h, int(ys.max()) + pad + 1)
            crop = cv2.cvtColor(bgr[y0:y1, x0:x1], cv2.COLOR_BGR2BGRA)
            crop[:, :, 3] = alpha[y0:y1, x0:x1]
            # Reject tiny disconnected effects by requiring a meaningful silhouette fill.
            fill = float(np.count_nonzero(alpha[y0:y1, x0:x1])) / max(1, (x1-x0)*(y1-y0))
            if fill < 0.08:
                continue
            frame_candidates.append((x0, y0, x1-x0, y1-y0, color_name, crop, area, fill))

    # Save every qualified character candidate; filenames retain source frame/time.
    try:
        frame_no = int(frame_path.stem.split("_")[-1])
    except ValueError:
        frame_no = 0
    for ordinal, (x, y, bw, bh, color_name, crop, area, fill) in enumerate(frame_candidates, 1):
        out_name = f"{frame_path.stem}_character_{ordinal:02d}_{color_name}.png"
        cv2.imwrite(str(OUT / out_name), crop)
        rows.append({
            "source_frame": frame_path.name,
            "frame_number": frame_no,
            "time_seconds_approx": max(0, frame_no - 1),
            "candidate_file": out_name,
            "color_class": color_name,
            "x": x, "y": y, "width": bw, "height": bh,
            "core_pixels": area, "mask_fill_ratio": round(fill, 4),
        })
        # Checkerboard thumbnail for human review; never feeds back into game assets.
        rgba = Image.fromarray(cv2.cvtColor(crop, cv2.COLOR_BGRA2RGBA))
        rgba.thumbnail((180, 150))
        tile = Image.new("RGBA", (190, 184), (44, 52, 64, 255))
        checker = Image.new("RGBA", (180, 150), (75, 82, 92, 255))
        d = ImageDraw.Draw(checker)
        for yy in range(0, 150, 12):
            for xx in range(0, 180, 12):
                if (xx // 12 + yy // 12) % 2:
                    d.rectangle((xx, yy, xx+11, yy+11), fill=(105, 112, 122, 255))
        tile.alpha_composite(checker, (5, 5))
        tile.alpha_composite(rgba, ((190-rgba.width)//2, 5+(150-rgba.height)//2))
        ImageDraw.Draw(tile).text((5, 160), f"{frame_path.stem} {color_name}", fill="white")
        thumbs.append(tile.convert("RGB"))

with (ROOT / "character-candidates.csv").open("w", newline="") as f:
    fields = list(rows[0].keys()) if rows else ["source_frame"]
    writer = csv.DictWriter(f, fieldnames=fields)
    writer.writeheader()
    writer.writerows(rows)

# Bounded contact sheets keep artifact previews readable.
for start in range(0, len(thumbs), 48):
    batch = thumbs[start:start+48]
    cols, cell_w, cell_h = 4, 190, 184
    sheet = Image.new("RGB", (cols*cell_w, ((len(batch)+cols-1)//cols)*cell_h), "#202630")
    for i, tile in enumerate(batch):
        sheet.paste(tile, ((i%cols)*cell_w, (i//cols)*cell_h))
    sheet.save(ROOT / f"character-review-{start//48+1:03d}.jpg", quality=90)

summary = {
    "source_frames": len(list(FRAMES.glob("frame_*.png"))),
    "character_candidates": len(rows),
    "method": "saturated player-color segmentation with narrow silhouette expansion",
    "important": "Candidates are not approved game sprites. Review contact sheets; discard false positives before integration."
}
(ROOT / "character-extraction-summary.json").write_text(json.dumps(summary, indent=2))
print(json.dumps(summary, indent=2))
