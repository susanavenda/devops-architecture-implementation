# Video → All Frames

> **Architecture Governance Factory** — Media processing tool; useful for Build-stage outputs (video → document evidence).

Drop **one video** in `input/` and run the script. All frames are saved under `output/<video_name>/`.

## Quick start

1. Put your video in **`input/`** (e.g. `input/my-video.mp4`).
2. Run:
   ```bash
   python3 extract_frames.py
   ```
3. **~15 useful frames** (evenly spaced) appear in **`output/<video_name>/`** as `frame_0001.png`, …

## Options

- **10–20 useful frames** (default is 15):
  ```bash
  python3 extract_frames.py       # 15 frames
  python3 extract_frames.py 20    # 20 frames
  ```

- **Frames per second** (e.g. 2 fps):
  ```bash
  python3 extract_frames.py 2
  ```

- **Every frame** (original behaviour, many files):
  ```bash
  python3 extract_frames.py 0 /path/to/video.MOV
  ```

## Requirements

- **ffmpeg** (e.g. `brew install ffmpeg` on macOS)
- Python 3

## Frames → one document (no repeated content)

After extracting frames, turn them into a single Markdown document with duplicate content removed:

```bash
python3 frames_to_document.py output/IMG_5238
```

- **Deduplication:** Consecutive frames that look almost the same are merged into one “page”.
- **Output:** `output/IMG_5238/document.md` with sections `## Page 1`, `## Page 2`, …
- **OCR:** If you install `pytesseract` and `tesseract-ocr`, the script will fill in extracted text; otherwise you get placeholders.

**Options:**
- `python3 frames_to_document.py 0.90 output/IMG_5238` — lower threshold (0.90) = more pages, less dedup.
- `python3 frames_to_document.py 0.95 output/IMG_5238` — higher threshold (0.95) = fewer pages, stronger dedup.

## Folder layout

```
video-to-frames/
├── input/              ← put your video here
├── output/             ← frames + document per video
│   └── <video_name>/
│       ├── frame_0001.png, ...
│       └── document.md
├── extract_frames.py
├── frames_to_document.py
└── README.md
```
