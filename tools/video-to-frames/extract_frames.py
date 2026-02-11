#!/usr/bin/env python3
"""
Extract all frames from one video.

Usage:
  python3 extract_frames.py                    # ~15 frames (default)
  python3 extract_frames.py 20                 # 20 frames
  python3 extract_frames.py 2                  # 2 frames per second
  python3 extract_frames.py 0 /path/to/video   # every frame (0 = all)

Output: output/<video_stem>/frame_0001.png, ...
"""
import shutil
import subprocess
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
INPUT_DIR = SCRIPT_DIR / "input"
OUTPUT_DIR = SCRIPT_DIR / "output"
DEFAULT_MAX_FRAMES = 15


def get_duration_seconds(video_path: Path) -> float:
    """Return video duration in seconds via ffprobe."""
    try:
        r = subprocess.run(
            [
                "ffprobe", "-v", "error", "-show_entries", "format=duration",
                "-of", "default=noprint_wrappers=1:nokey=1", str(video_path),
            ],
            capture_output=True,
            text=True,
            timeout=10,
        )
        if r.returncode == 0 and r.stdout.strip():
            return float(r.stdout.strip())
    except Exception:
        pass
    return 30.0


def extract_frames(video_path: Path, out_dir: Path, fps=None, max_frames=None) -> int:
    """
    Extract frames from video into out_dir.
    fps: None or 0 = use max_frames; otherwise N frames per second.
    max_frames: if set and fps not set, extract this many evenly spaced frames (including start and end).
    """
    out_dir.mkdir(parents=True, exist_ok=True)
    pattern = out_dir / "frame_%04d.png"

    if fps is None and max_frames and max_frames > 0:
        # Extract evenly spaced frames from start to end (including end)
        dur = get_duration_seconds(video_path)
        if dur > 0:
            # Calculate timestamps: 0, step, 2*step, ..., duration (ensuring we get the last frame)
            timestamps = []
            if max_frames == 1:
                timestamps = [max(0, dur - 0.1)]  # Near the end
            else:
                step = dur / (max_frames - 1)
                for i in range(max_frames):
                    if i == max_frames - 1:
                        # Last frame: use duration minus small offset to ensure we get it
                        ts = max(0, dur - 0.05)
                    else:
                        ts = i * step
                    timestamps.append(ts)
            
            # Extract frames at specific timestamps
            frames_extracted = 0
            for i, ts in enumerate(timestamps, 1):
                frame_path = out_dir / f"frame_{i:04d}.png"
                cmd = [
                    "ffmpeg", "-y", "-ss", str(ts), "-i", str(video_path),
                    "-vframes", "1", "-q:v", "2", str(frame_path),
                ]
                try:
                    subprocess.run(cmd, capture_output=True, text=True, timeout=30)
                    if frame_path.exists():
                        frames_extracted += 1
                except Exception:
                    pass
            return frames_extracted
        else:
            # Fallback: use fps-based extraction
            fps = max(0.1, (max_frames - 1) / max(1.0, dur - 0.5))
    elif fps and fps > 0:
        cmd = [
            "ffmpeg", "-y", "-i", str(video_path),
            "-vf", f"fps={fps}",
            "-q:v", "2",
            str(pattern),
        ]
    else:
        cmd = [
            "ffmpeg", "-y", "-i", str(video_path),
            "-q:v", "2",
            str(pattern),
        ]

    try:
        subprocess.run(cmd, capture_output=True, text=True, timeout=3600)
    except (FileNotFoundError, subprocess.TimeoutExpired) as e:
        print(f"Error: {e}", file=sys.stderr)
        return 0

    frames = sorted(out_dir.glob("frame_*.png"))
    return len(frames)


def main() -> int:
    if not shutil.which("ffmpeg"):
        print("Error: ffmpeg not found. Install it (e.g. brew install ffmpeg).", file=sys.stderr)
        return 1

    INPUT_DIR.mkdir(parents=True, exist_ok=True)
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)

    fps = None
    max_frames = DEFAULT_MAX_FRAMES  # 15 useful frames by default
    video_path = None

    args = [a for a in sys.argv[1:] if a.strip()]
    for a in args:
        try:
            val = float(a)
            if val == 0:
                fps = None
                max_frames = None  # every frame
            elif 5 <= val <= 100 and val == int(val):
                max_frames = int(val)
            else:
                fps = val  # e.g. 2 = 2 fps
        except ValueError:
            p = Path(a).resolve()
            if p.is_file():
                video_path = p
            break

    if video_path is None:
        videos = (
            list(INPUT_DIR.glob("*.MOV")) + list(INPUT_DIR.glob("*.mov")) +
            list(INPUT_DIR.glob("*.mp4")) + list(INPUT_DIR.glob("*.MP4")) +
            list(INPUT_DIR.glob("*.avi")) + list(INPUT_DIR.glob("*.AVI")) +
            list(INPUT_DIR.glob("*.mkv")) + list(INPUT_DIR.glob("*.MKV"))
        )
        videos = sorted(set(videos))
        if not videos:
            print("No video found in input/ and no file path given.", file=sys.stderr)
            print("Put one video in input/ or run: python3 extract_frames.py [fps] /path/to/video", file=sys.stderr)
            return 1
        if len(videos) > 1:
            print("More than one video in input/. Using first:", videos[0].name, file=sys.stderr)
        video_path = videos[0]

    if not video_path.is_file():
        print(f"Error: not a file: {video_path}", file=sys.stderr)
        return 1

    out_dir = OUTPUT_DIR / video_path.stem
    if out_dir.exists():
        for f in out_dir.glob("frame_*.png"):
            f.unlink()

    if fps is not None:
        desc = f"{fps} fps" if fps else "every frame"
    else:
        desc = f"~{max_frames} frames" if max_frames else "every frame"
    print(f"Extracting ({desc}): {video_path.name} → {out_dir}/")
    n = extract_frames(video_path, out_dir, fps=fps, max_frames=max_frames)
    print(f"Done. {n} frames in {out_dir}")
    return 0 if n else 1


if __name__ == "__main__":
    sys.exit(main())
