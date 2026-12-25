#!/usr/bin/env python3
"""Analyze the complete 2025 reference video and produce reviewable timecoded sheets."""
from __future__ import annotations
import csv, json, os
from pathlib import Path
import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path("output")
FRAMES = ROOT / "frames"
TRANSPARENT = ROOT / "transparent"
REMOVE_BG = os.getenv("REMOVE_BACKGROUND", "false").lower() == "true"
SAMPLE_FPS = float(os.getenv("SAMPLE_FPS", "1"))
START_SECONDS = float(os.getenv("START_SECONDS", "0"))
MAX_FRAMES = int(os.getenv("MAX_FRAMES", "1300"))
SHEET_SECONDS = int(os.getenv("SHEET_SECONDS", "60"))
files = sorted(FRAMES.glob("frame_*.png"))[:MAX_FRAMES]
if not files:
    raise SystemExit("FFmpeg produced no frames; check the source video and sampling settings.")
if SAMPLE_FPS <= 0 or SHEET_SECONDS <= 0:
    raise SystemExit("SAMPLE_FPS and SHEET_SECONDS must be positive.")
metadata_path = ROOT / "video-metadata.json"
metadata = json.loads(metadata_path.read_text()) if metadata_path.exists() else {}
previous = None
rows = []
for index, path in enumerate(files):
    image = cv2.imread(str(path))
    if image is None:
        continue
    small = cv2.resize(cv2.cvtColor(image, cv2.COLOR_BGR2GRAY), (160, 90))
    difference = 0.0 if previous is None else float(np.mean(cv2.absdiff(previous, small)) / 255.0)
    seconds = START_SECONDS + index / SAMPLE_FPS
    rows.append({"frame": path.name, "index": index, "time_seconds": round(seconds, 3),
        "timecode": f"{int(seconds // 60):02d}:{seconds % 60:06.3f}",
        "mean_frame_difference": round(difference, 5),
        "possible_scene_change": bool(difference >= 0.22),
        "width": int(image.shape[1]), "height": int(image.shape[0])})
    previous = small
if not rows:
    raise SystemExit("No readable frames were found.")
with (ROOT / "frame-analysis.csv").open("w", newline="") as handle:
    writer = csv.DictWriter(handle, fieldnames=list(rows[0].keys()))
    writer.writeheader()
    writer.writerows(rows)

def contact_sheet(paths, destination, cols=4, thumb_size=(240, 160), labels=None):
    if not paths:
        return
    tw, th = thumb_size
    label_h = 24
    cell_h = th + label_h
    canvas = Image.new("RGB", (cols * tw, ((len(paths) + cols - 1) // cols) * cell_h), "#202630")
    draw = ImageDraw.Draw(canvas)
    for i, path in enumerate(paths):
        with Image.open(path) as source:
            im = source.convert("RGB")
            im.thumbnail((tw - 8, th - 8))
        x, y = (i % cols) * tw, (i // cols) * cell_h
        tile = Image.new("RGB", (tw, th), "#303b49")
        tile.paste(im, ((tw - im.width) // 2, (th - im.height) // 2))
        canvas.paste(tile, (x, y))
        draw.text((x + 5, y + th + 4), labels[i] if labels else path.stem, fill="white")
    canvas.save(destination, quality=88)

frames_per_sheet = max(1, int(SAMPLE_FPS * SHEET_SECONDS))
sheet_dir = ROOT / "minute-contact-sheets"
sheet_dir.mkdir(parents=True, exist_ok=True)
for start in range(0, len(files), frames_per_sheet):
    chunk = files[start:start + frames_per_sheet]
    labels = []
    for offset in range(len(chunk)):
        seconds = START_SECONDS + (start + offset) / SAMPLE_FPS
        labels.append(f"{int(seconds // 60):02d}:{int(seconds % 60):02d}")
    contact_sheet(chunk, sheet_dir / f"minute-{start // frames_per_sheet + 1:02d}.jpg", labels=labels)
overview, overview_labels = [], []
for row in rows:
    if row["index"] % max(1, int(SAMPLE_FPS * 10)) == 0:
        overview.append(FRAMES / row["frame"])
        overview_labels.append(row["timecode"][:5])
contact_sheet(overview, ROOT / "full-video-overview.jpg", cols=6,
              thumb_size=(180, 112), labels=overview_labels)
summary = {"video": metadata, "sample_fps": SAMPLE_FPS, "start_seconds": START_SECONDS,
    "frames_analyzed": len(rows), "coverage_end_seconds": round(START_SECONDS + len(rows) / SAMPLE_FPS, 3),
    "possible_scene_changes": [r["timecode"] for r in rows if r["possible_scene_change"]],
    "minute_contact_sheets": len(list(sheet_dir.glob("minute-*.jpg"))),
    "background_removal_enabled": REMOVE_BG,
    "warning": "Scene-change flags are heuristic. Review source frames manually. Automated cutouts are not approved sprites."}
(ROOT / "analysis-summary.json").write_text(json.dumps(summary, indent=2))
if REMOVE_BG:
    from rembg import new_session, remove
    session = new_session("u2netp")
    transparent_files = []
    for path in files:
        source = Image.open(path).convert("RGBA")
        result = remove(source, session=session, alpha_matting=False)
        target = TRANSPARENT / (path.stem + ".png")
        target.parent.mkdir(parents=True, exist_ok=True)
        result.save(target)
        transparent_files.append(target)
    contact_sheet(transparent_files, ROOT / "transparent-contact-sheet.jpg")
print(f"Analyzed {len(rows)} frames across {summary['coverage_end_seconds']:.1f} seconds.")
print(f"Created {summary['minute_contact_sheets']} minute-by-minute review sheets.")
print(f"Possible scene changes: {len(summary['possible_scene_changes'])}; all require manual confirmation.")
