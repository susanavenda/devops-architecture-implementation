#!/usr/bin/env python3
"""
Upload video frames to Notion as a document with images.

The Notion API requires images to be publicly accessible URLs. This script:
1. Creates a Notion page structure
2. Uploads images using Notion's file upload API (if available)
3. Or creates a markdown document you can import to Notion

Usage:
  NOTION_TOKEN=secret_xxx NOTION_PARENT_ID=page_or_db_id python3 upload_to_notion.py output/IMG_5238
"""
import os
import sys
from pathlib import Path

try:
    from notion_client import Client
    NOTION_AVAILABLE = True
except ImportError:
    NOTION_AVAILABLE = False

SCRIPT_DIR = Path(__file__).resolve().parent
OUTPUT_DIR = SCRIPT_DIR / "output"


def upload_file_to_notion(notion: Client, file_path: Path) -> dict:
    """
    Upload a file to Notion using the file upload API.
    Returns file object for use in image blocks.
    """
    # Notion API v1 file upload requires a POST to the file upload endpoint
    # This is a simplified version - may need adjustments based on Notion API version
    
    # Read file
    with open(file_path, "rb") as f:
        file_data = f.read()
    
    # Notion file upload endpoint (internal API)
    # Note: This may require authentication and specific headers
    # For now, we'll use the external file approach or markdown import
    
    # Alternative: Return file info for manual upload or use external hosting
    return {
        "type": "external",
        "external": {
            "url": f"file://{file_path.absolute()}"  # Placeholder - needs public URL
        }
    }


def create_notion_page_with_images(notion: Client, parent_id: str, title: str, frame_paths: list[Path]) -> str:
    """Create a Notion page with title and all images."""
    # Determine parent type
    try:
        # Try as page_id first
        parent = {"page_id": parent_id}
        notion.pages.retrieve(page_id=parent_id)
    except Exception:
        # Try as database_id
        parent = {"database_id": parent_id}
    
    # Create page
    page = notion.pages.create(
        parent=parent,
        properties={
            "title": {
                "title": [
                    {"text": {"content": title}}
                ]
            }
        }
    )
    page_id = page["id"]
    
    blocks = []
    
    # Title
    blocks.append({
        "object": "block",
        "type": "heading_1",
        "heading_1": {
            "rich_text": [{"type": "text", "text": {"content": title}}]
        }
    })
    
    # Description
    blocks.append({
        "object": "block",
        "type": "paragraph",
        "paragraph": {
            "rich_text": [
                {
                    "type": "text",
                    "text": {"content": f"Document generated from {len(frame_paths)} video frames extracted from {title.replace('Video Frames: ', '')}."}
                }
            ]
        }
    })
    
    blocks.append({
        "object": "block",
        "type": "divider",
        "divider": {}
    })
    
    # Add each frame
    for i, frame_path in enumerate(frame_paths, 1):
        # Frame heading
        blocks.append({
            "object": "block",
            "type": "heading_2",
            "heading_2": {
                "rich_text": [{"type": "text", "text": {"content": f"Frame {i:04d} ({frame_path.name})"}}]
            }
        })
        
        # Image block - Note: Notion API requires publicly accessible URLs
        # For local files, we create a file block that user can upload manually
        # Or we can use a workaround with data URLs (may not work)
        
        # Try to create an image block with file reference
        # User will need to upload images manually or host them publicly
        blocks.append({
            "object": "block",
            "type": "file",
            "file": {
                "type": "external",
                "external": {
                    "url": f"file://{frame_path.absolute()}"
                },
                "caption": [{"type": "text", "text": {"content": f"Frame {i} from video"}}]
            }
        })
        
        blocks.append({
            "object": "block",
            "type": "paragraph",
            "paragraph": {
                "rich_text": []
            }
        })
    
    # Append blocks in batches (Notion API limit: 100 blocks per request)
    batch_size = 100
    for i in range(0, len(blocks), batch_size):
        batch = blocks[i:i + batch_size]
        notion.blocks.children.append(block_id=page_id, children=batch)
    
    return page_id


def create_markdown_for_notion(frame_paths: list[Path], output_path: Path):
    """Create a markdown file that can be imported to Notion."""
    video_name = frame_paths[0].parent.name
    lines = [
        f"# Video Frames: {video_name}",
        "",
        f"Document generated from {len(frame_paths)} video frames.",
        "",
        "---",
        "",
    ]
    
    for i, frame_path in enumerate(frame_paths, 1):
        lines.append(f"## Frame {i:04d} - {frame_path.name}")
        lines.append("")
        lines.append(f"*Frame {i} of {len(frame_paths)}*")
        lines.append("")
        # Note: Images need to be dragged into Notion manually
        # Markdown image syntax won't work with local paths in Notion import
        lines.append(f"**Image:** `{frame_path.name}`")
        lines.append("")
        lines.append("*(Drag the image file here in Notion)*")
        lines.append("")
        lines.append("---")
        lines.append("")
    
    output_path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    token = os.getenv("NOTION_TOKEN")
    parent_id = os.getenv("NOTION_PARENT_ID")
    
    # Get frame folder
    frame_folder = None
    args = [a.strip() for a in sys.argv[1:] if a.strip()]
    for a in args:
        p = Path(a).resolve()
        if p.is_dir():
            frame_folder = p
            break
    
    if frame_folder is None:
        if (OUTPUT_DIR / "IMG_5238").is_dir():
            frame_folder = OUTPUT_DIR / "IMG_5238"
        else:
            subdirs = [d for d in OUTPUT_DIR.iterdir() if d.is_dir()]
            if not subdirs:
                print("No frame folder found. Run: python3 upload_to_notion.py output/<folder>", file=sys.stderr)
                return 1
            frame_folder = max(subdirs, key=lambda d: d.stat().st_mtime)
    
    frames = sorted(frame_folder.glob("frame_*.png"))
    if not frames:
        print(f"No frame_*.png files in {frame_folder}", file=sys.stderr)
        return 1
    
    print(f"Found {len(frames)} frames in {frame_folder}")
    
    # Create markdown document (always)
    md_path = frame_folder / "notion_import.md"
    create_markdown_for_notion(frames, md_path)
    print(f"✅ Created markdown file: {md_path}")
    print("   You can import this to Notion by:")
    print("   1. Open Notion")
    print("   2. Create a new page")
    print("   3. Drag and drop the markdown file, or use Import → Markdown")
    print("   4. Drag each image file into the corresponding section")
    print()
    
    # If Notion credentials provided, also create page via API
    if token and parent_id and NOTION_AVAILABLE:
        print("Creating Notion page via API...")
        notion = Client(auth=token)
        title = f"Video Frames: {frame_folder.name}"
        
        try:
            page_id = create_notion_page_with_images(notion, parent_id, title, frames)
            print(f"✅ Created Notion page: {page_id}")
            print(f"   View at: https://www.notion.so/{page_id.replace('-', '')}")
            print()
            print("⚠️  Note: Images need to be uploaded manually.")
            print("   The page structure is created, but image blocks need public URLs.")
            print("   Use the markdown file above for easier import with images.")
        except Exception as e:
            print(f"⚠️  Could not create Notion page via API: {e}", file=sys.stderr)
            print("   Use the markdown file for manual import instead.")
    elif token or parent_id:
        if not NOTION_AVAILABLE:
            print("💡 Install notion-client to use API: pip install notion-client")
        else:
            print("💡 Set both NOTION_TOKEN and NOTION_PARENT_ID to create page via API")
            print("   Get token from: https://www.notion.so/my-integrations")
    
    return 0


if __name__ == "__main__":
    sys.exit(main())
