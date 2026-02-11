#!/usr/bin/env python3
"""
Turn a folder of frames into one document (Markdown), without repeating content.

1. Deduplicate frames by image similarity (skip near-identical consecutive frames).
2. OCR each unique frame.
3. Deduplicate again by text similarity (skip if text almost same as previous).
4. Write one .md file with sections per unique "page".

Usage:
  python3 frames_to_document.py                          # use output/IMG_5238 or latest
  python3 frames_to_document.py output/IMG_5238          # specific frame folder
"""
import re
import subprocess
import sys
import shutil
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
OUTPUT_DIR = SCRIPT_DIR / "output"


def image_similarity(path_a: Path, path_b: Path) -> float:
    """Return similarity 0..1 (1 = identical). Uses small grayscale thumbnails."""
    try:
        from PIL import Image
        a = Image.open(path_a).resize((64, 64), Image.Resampling.LANCZOS).convert("L")
        b = Image.open(path_b).resize((64, 64), Image.Resampling.LANCZOS).convert("L")
        def _pixels(img):
            f = getattr(img, "get_flattened_data", None)
            return list(f()) if f else list(img.getdata())
        pa = _pixels(a)
        pb = _pixels(b)
        n = len(pa)
        if n == 0:
            return 1.0
        diff = sum(abs(x - y) for x, y in zip(pa, pb)) / (n * 255.0)
        return max(0.0, 1.0 - diff)
    except Exception:
        return 0.0


# Junk: drop lines containing these (or that are mostly junk)
JUNK_PATTERN = re.compile(
    r"(People|Questions?|Calendars?|create|Search|Share\s*J?|Save\s+for|Wacom|Watch|Edit|View\s+inline|"
    r"Spaces|PéEdt|QView|Q\s*Search|erator\s+enterp|yntrol\s+Node|minute\s+read|"
    r"\d+\s*views?|confluence|contextnav|jpegesi@|OSPATINT|665300863|«|»|¥\s*$|"
    r"==\s*!|==!|Bb\s+A\s+11|ec,\s*;\s*bi\s+e\s+2|icc\s+oe)",
    re.IGNORECASE,
)
# Lines must contain at least one of these to be kept (real content)
CONTENT_HINT = re.compile(
    r"(Red\s+Hat|Ansible|AAP|Platform|Container|VMware|vSphere|POC1|Redis|PostgreSQL|"
    r"Automation\s+Mesh|RBAC|Credential|orchestration|gateway|receptor|controller|"
    r"EDA|NGINX|registry\.redhat|connectivity|topology|architecture|disaster\s+recovery|"
    r"GitOps|Observability|proof-of-concept|containerized|Management\s+Zone)",
    re.IGNORECASE,
)
OCR_FIXES = [
    (r"\bBAP\b", "AAP"), (r"\bPAP\b", "AAP"), (r"\bPiatform\b", "Platform"),
    (r"\bPiatioren\b", "Platform"), (r"PIA\s+Van\b", "PaaS Zone"),
    (r"CHAE\s+LONE", "PaaS Zone"), (r"\bcontainarized\b", "containerized"),
    (r"\bTopotogy\b", "Topology"), (r"Allve'?s\b", "Labs"), (r"\bB&B\b", ""), (r"\bmsde\b", "inside"),
    (r"\bonnectivity\b", "connectivity"), (r"\beswir\b", "environment"),
    (r"autonation-platform", "automation-platform"), (r"gatew2Y\"?", "gateway"),
    (r"\bProny\b", "Proxy"), (r"\bontelen\b", "controller"), (r"aoe\s+_", "and"),
    (r"\bautonation\b", "automation"), (r"redhat\s*jo\b", "redhat.io"),
    (r"ragistry\b", "registry"), (r"\bManagemen\b", "Management"),
    (r"\benvironm\b", "environment"), (r"\bArchites\b", "Architecture"),
    (r"\bArchitec\b", "Architecture"), (r"Reqt\b", "Requirements"),
    (r"chitecture Req!\b", "Architecture Requirements"),
    (r"\bPlatform\s*—\s*Lal\b", "Platform — Lab"), (r"\byork\b", "Work"),
    (r"\bdisaster\s+reco\.?\s*'?", "Disaster Recovery"),
    (r"redhatio\b", "redhat.io"), (r"—~do4eounran", ""), (r"\\[nt]", " "),
    (r"3\s+rai\s+", "Lab "), (r"\bviews\s*$", "",),
]


def clean_ocr_text(raw: str) -> str:
    """Keep only meaningful content and format as clean paragraphs/bullets."""
    if not raw or not raw.strip():
        return raw
    # Apply typo fixes first
    text = raw
    for pattern, replacement in OCR_FIXES:
        text = re.sub(pattern, replacement, text, flags=re.IGNORECASE)
    text = re.sub(r"\bAXA\b", "[Company]", text)
    text = re.sub(r"\baxa\b", "[company]", text)
    text = re.sub(r"\[company\]\.cony?", "[Company]", text)
    lines = text.splitlines()
    kept = []
    for line in lines:
        line = re.sub(r"[ \t]+", " ", line).strip()
        line = re.sub(r"\s*[©®™]\s*", " ", line).strip()
        if len(line) < 12:
            continue
        # Strip junk phrases from the line instead of dropping
        line = JUNK_PATTERN.sub(" ", line).strip()
        line = re.sub(r"Pages\s*/\s*\.\.-\s*/", " ", line)
        line = re.sub(r"\d+\s*views?\s*", " ", line, flags=re.I)
        line = re.sub(r"Bb\s+A\s*", " ", line)
        line = re.sub(r"\s+", " ", line).strip()
        if len(line) < 12:
            continue
        if not CONTENT_HINT.search(line):
            continue
        if re.match(r"^[\s\-\=\*\#\@\<\>\{\}\\\/\d\.\,\;\:\"\']+$", line):
            continue
        # Drop lines that are mostly symbols
        letters = sum(1 for c in line if c.isalpha())
        if letters < len(line) * 0.35:
            continue
        if not CONTENT_HINT.search(line) and letters < 25:
            continue
        if "Quesucr" in line or "CaS = ec" in line:
            continue
        if "confluenceaxa" in line.lower() or "jpegesi@" in line or "contextnav" in line.lower():
            continue
        kept.append(line)
    if not kept:
        return raw.strip()
    # Merge into paragraphs: join short lines that continue a thought
    merged = []
    for line in kept:
        if not merged:
            merged.append(line)
            continue
        prev = merged[-1]
        if line[0].islower() and len(line) < 55:
            merged[-1] = (prev + " " + line).strip()
        elif len(line) < 30 and prev[-1] not in ".!?":
            merged[-1] = (prev + " " + line).strip()
        else:
            merged.append(line)
    # Final cleanup: strip leading junk, fix fragments
    strip_prefix = re.compile(
        r"^(Red\s+Hat\s+Ansible\s+Automat\s+x\s*\|\s*mm\s*\d*!?\s*|"
        r"\d*\s*Red\s+Hat\s+Ansible\s+Automati\s+\*\s*x\s+BB\s+UDAAP[^\s]*\s*|"
        r"\s*[a-z]\s+)?(\d\s+)?(=\s*|&\s*=\s*|"
        r"6TOATIVE[^\s]*\s*|"
        r"\[?company\]?\.?com\s*/?\s*/?\s*pages?\s*/?\s*[\d\.\+-]*\s*|axa\.com\s*/?\s*/?\s*pages?\s*/?\s*[\d\.\+-]*\s*)?",
        re.IGNORECASE,
    )
    out = []
    for block in merged:
        block = re.sub(r"\s+", " ", block).strip()
        block = strip_prefix.sub("", block).strip()
        block = re.sub(r"\s+", " ", block).strip()
        if not block or len(block) < 15:
            continue
        if re.match(r"^[\d\s\.\-\=\*]+$", block):
            continue
        # Bullet-ify list-like lines
        if re.match(r"^(e\s+|-?\s*)(Private|Automation|Control|Event-Driven|PostgreSQL|Redis|gateway|receptor|controller|eda)", block, re.I):
            block = re.sub(r"^(e\s+|-?\s*)", "- ", block, count=1)
            # Fix remaining common fragments
        block = re.sub(r"Allve'?s\b", "Labs", block, flags=re.I)
        block = re.sub(r"\bviews?\s*$", "", block, flags=re.I)
        block = re.sub(r"\s+", " ", block).strip()
        if not block or len(block) < 12:
            continue
        block = re.sub(r"Allve[\u2019'\u2018]s", "Labs", block)  # apostrophe variants
        if re.match(r"^OS\s+and\s+middle\s+X\s*$", block, re.I) or re.match(r"^axa\.com", block, re.I):
            continue
        if re.match(r"^Red\s+Hat\s+Ansible\s+Automat\s+x\s*\|\s*mm", block, re.I):
            continue
        if block not in out:
            out.append(block)
    return "\n\n".join(out).strip()


def text_similarity(text_a: str, text_b: str) -> float:
    """Simple similarity: share of words that appear in both (normalized)."""
    def words(s):
        return set(re.findall(r"\w+", s.lower()))
    wa, wb = words(text_a), words(text_b)
    if not wa and not wb:
        return 1.0
    if not wa or not wb:
        return 0.0
    return len(wa & wb) / max(len(wa), len(wb))


def dedupe_frames(frame_paths: list[Path], image_threshold: float = 0.92) -> list[Path]:
    """Keep only frames that differ enough from the previous (by image). Higher threshold = more pages (fewer duplicates)."""
    if not frame_paths:
        return []
    kept = [frame_paths[0]]
    for p in frame_paths[1:]:
        sim = image_similarity(kept[-1], p)
        if sim < image_threshold:
            kept.append(p)
    return kept


def ocr_frame(image_path: Path) -> str:
    # Prefer pytesseract if available
    try:
        import pytesseract
        from PIL import Image
        img = Image.open(image_path)
        return pytesseract.image_to_string(img, lang="eng").strip()
    except Exception:
        pass
    # Fallback: call system tesseract (writes to outputbase.txt)
    tesseract = shutil.which("tesseract")
    if tesseract:
        try:
            out_base = image_path.parent / ("_ocr_" + image_path.stem)
            r = subprocess.run(
                [tesseract, str(image_path), str(out_base), "-l", "eng"],
                capture_output=True,
                text=True,
                timeout=30,
            )
            txt_file = Path(str(out_base) + ".txt")
            if txt_file.exists():
                text = txt_file.read_text(encoding="utf-8", errors="ignore").strip()
                txt_file.unlink(missing_ok=True)
                return text
        except Exception:
            pass
    return ""


def frames_to_document(
    frame_paths: list[Path],
    title: str,
    text_dedup_threshold: float = 0.85,
) -> str:
    """OCR frames, skip near-duplicate text, return one Markdown string."""
    doc_title = "Red Hat Ansible Automation Platform — Control Node Topology"
    lines = [
        f"# {doc_title}",
        "",
        f"*Extracted from video: {title}. OCR-generated; content cleaned.*",
        "",
        "---",
        "",
    ]
    prev_text = ""
    page = 0
    for fp in frame_paths:
        text = ocr_frame(fp)
        text = text.strip()
        # Skip if text is almost the same as previous (avoid repeating content)
        if prev_text and text:
            sim = text_similarity(prev_text, text)
            if sim >= text_dedup_threshold:
                continue
        prev_text = text
        page += 1
        lines.append(f"## Page {page}")
        lines.append("")
        if text:
            lines.append(clean_ocr_text(text))
        else:
            lines.append("*[No text extracted]*")
        lines.append("")
        lines.append("---")
        lines.append("")
    return "\n".join(lines).strip()


def main() -> int:
    frame_folder = None
    image_threshold = 0.92
    args = [a.strip() for a in sys.argv[1:] if a.strip()]
    for a in args:
        try:
            t = float(a)
            if 0.5 <= t <= 0.99:
                image_threshold = t
        except ValueError:
            p = Path(a).resolve()
            if p.is_dir():
                frame_folder = p

    if frame_folder is None:
        # Default: use output/IMG_5238 or the only/latest folder in output/
        if (OUTPUT_DIR / "IMG_5238").is_dir():
            frame_folder = OUTPUT_DIR / "IMG_5238"
        else:
            subdirs = [d for d in OUTPUT_DIR.iterdir() if d.is_dir()]
            if not subdirs:
                print("No frame folder found. Run: python3 frames_to_document.py output/<folder>", file=sys.stderr)
                return 1
            frame_folder = max(subdirs, key=lambda d: d.stat().st_mtime)

    frames = sorted(frame_folder.glob("frame_*.png"))
    if not frames:
        print(f"No frame_*.png files in {frame_folder}", file=sys.stderr)
        return 1

    try:
        from PIL import Image  # noqa: F401
    except ImportError:
        print("Install Pillow: pip install Pillow", file=sys.stderr)
        return 1

    print(f"Frames: {len(frames)} → deduplicating by image (threshold={image_threshold})...")
    unique_frames = dedupe_frames(frames, image_threshold=image_threshold)
    print(f"Unique by image: {len(unique_frames)} → building document (OCR + text dedup)...")

    try:
        import pytesseract  # noqa: F401
    except ImportError:
        if not shutil.which("tesseract"):
            print("Note: Install pytesseract (pip) or tesseract (brew) for OCR. Otherwise document will have '[No text extracted]'.", file=sys.stderr)

    title = frame_folder.name
    md_content = frames_to_document(unique_frames, title=title, text_dedup_threshold=0.85)

    doc_path = frame_folder / "document.md"
    doc_path.parent.mkdir(parents=True, exist_ok=True)
    doc_path.write_text(md_content, encoding="utf-8")
    print(f"Done. Document: {doc_path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
