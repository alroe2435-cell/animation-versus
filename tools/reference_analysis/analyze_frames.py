#!/usr/bin/env python3
"""Build a timecoded contact sheet and optional transparent frame samples."""
from __future__ import annotations

import csv
import json
import os
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path("output")
FRAMES = ROOT / "frames"
TRANSPARENT = ROOT / "transparent"
REMOVE_BG = os.getenv("REMOVE_BACKGROUND", "true").lower() == "true"
files = sorted(FRAMES.glob("frame_*.png"))
if not files:
    raise SystemExit("FFmpeg produced no frames; check the source video and sampling settings.")

metadata = json.loads((ROOT / "video-metadata.json").read_text())
streams = metadata.get("streams", [])
video_stream = next((s for s in streams if "width" in s), {})
fps_text = os.getenv("SAMPLE_FPS", "1")
sample_fps = float(fps_text)
max_frames = int(os.getenv("MAX_FRAMES", "180"))
files = files[:max_frames]

rows = []
previous = None
for index, path in enumerate(files):
    image = cv2.imread(str(path))
    if image is None:
        continue
    small = cv2.resize(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), (160, 90))
    difference = 0.0 if previous is None else float(np.mean(cv2.absdiff(previous, small)) / 255.0)
    rows.append({
        "frame": path.name,
        "index": index,
        "time_seconds": round(index / sample_fps, 3),
        "mean_frame_difference": round(difference, 5),
        "possible_scene_change": bool(difference >= 0.22),
        "width": int(image.shape[1]),
        "height": int(image.shape[0]),
    })
    previous = small

with (ROOT / "frame-analysis.csv").open("w", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()))
    writer.writeheader()
    writer.writerows(rows)

(ROOT / "analysis-summary.json").write_text(json.dumps({
    "video": metadata,
    "sample_fps": sample_fps,
    "frames_analyzed": len(rows),
    "possible_scene_changes": [r["time_seconds"] for r in rows if r["possible_scene_change"]],
    "background_removal_enabled": REMOVE_BG,
    "note": "Scene-change flags are heuristic and require visual review. Transparent outputs are per-frame estimates, not verified game sprites."
}, indent=2))

def contact_sheet(paths: list[Path], destination: Path, label_suffix: str = "") -> None:
    if not paths:
        return
    thumb_w, thumb_h = 240, 160
    cols = 4
    cell_h = thumb_h + 28
    canvas = Image.new("RGB", (cols * thumb_w, ((len(paths) + cols - 1) // cols) * cell_h), "#202630")
    draw = ImageDraw.Draw(canvas)
    for i, p in enumerate(paths):
        im = Image.open(p).convert("RGBA")
        im.thumbnail((thumb_w - 8, thumb_h - 8))
        x = (i % cols) * thumb_w
        y = (i // cols) * cell_h
        tile = Image.new("RGBA", (thumb_w, thumb_h), "#303b49")
        tile.alpha_composite(im, ((thumb_w - im.width) // 2, (thumb_h - im.height) // 2))
        canvas.paste(tile.convert("RGB"), (x, y))
        draw.text((x + 5, y + thumb_h + 4), p.stem + label_suffix, fill="white")
    canvas.save(destination, quality=90)

contact_sheet(files, ROOT / "contact-sheet.jpg")

if REMOVE_BG:
    from rembg import new_session, remove
    session = new_session("u2netp")
    transparent_files = []
    for i, path in enumerate(files):
        source = Image.open(path).convert("RGBA")
        result = remove(source, session=session, alpha_matting=False)
        target = TRANSPARENT / (path.stem + ".png")
        result.save(target)
        transparent_files.append(target)
    contact_sheet(transparent_files, ROOT / "transparent-contact-sheet.jpg", " alpha")

print(f"Analyzed {len(rows)} frames; scene-change candidates: {sum(r['possible_scene_change'] for r in rows)}")
if REMOVE_BG:
    print(f"Generated {len(transparent_files)} provisional transparent frames.")
