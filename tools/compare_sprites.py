"""Put sprites next to reference characters at the same height, to judge them side by side.

Usage: .venv/Scripts/python.exe tools/compare_sprites.py [sprite sheet name ...]
Example: .venv/Scripts/python.exe tools/compare_sprites.py amihan_idle magellan_idle

Our portraits come first, then heads and whole bodies, each with references above ours. References are cropped
pictures of single characters in artifacts/references/: heads/ (hair top to chin) and characters/.
They belong to other people: they stay on this computer and never enter the repository.
"""

import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
REFERENCES = ROOT / "artifacts" / "references"
# Hair top to chin in the first idle frame: left, top, right, bottom.
HEADS = {"amihan": (44, 31, 72, 54), "magellan": (76, 63, 104, 86), "kaito": (57, 32, 90, 55)}
SPRITES = ROOT / "assets" / "sprites"
OUTPUT = ROOT / "artifacts" / "compare.png"
HEIGHT = 440
GAP = 24
BACKGROUND = (96, 110, 128)


def sprite_of(sheet: str) -> str:
    """Animation names may hold underscores too, such as walk_back."""
    index = json.loads((SPRITES / "index.json").read_text())
    return next(name for name in index if sheet.removeprefix(f"{name}_") in index[name]["animations"])


def first_frame(sheet: str, box: tuple[int, int, int, int] | None = None) -> Image.Image:
    width, height = json.loads((SPRITES / "index.json").read_text())[sprite_of(sheet)]["size"]
    frame = Image.open(SPRITES / f"{sheet}.png").convert("RGBA").crop((0, 0, width, height))
    return frame.crop(box or frame.getbbox())


def row(pictures: list[Image.Image]) -> Image.Image:
    scaled = [
        picture.resize((round(picture.width * HEIGHT / picture.height), HEIGHT), Image.Resampling.NEAREST)
        for picture in pictures
    ]
    result = Image.new("RGB", (sum(p.width + GAP for p in scaled) + GAP, HEIGHT + 2 * GAP), BACKGROUND)
    x = GAP
    for picture in scaled:
        result.paste(picture, (x, GAP), picture)
        x += picture.width + GAP
    return result


def main() -> int:
    sheets = sys.argv[1:] or ["amihan_idle", "magellan_idle"]
    sprites = list(dict.fromkeys(sprite_of(sheet) for sheet in sheets))
    print("".join(f"No head box for {name}: add one to HEADS\n" for name in sprites if name not in HEADS), end="")
    heads = [first_frame(f"{name}_idle", HEADS[name]) for name in sprites if name in HEADS]
    portraits = [f"portrait_{name}_face" for name in sprites if (SPRITES / f"portrait_{name}_face.png").exists()]
    rows = [row([first_frame(sheet) for sheet in portraits])] if portraits else []
    for folder, ours in (("heads", heads), ("characters", [first_frame(sheet) for sheet in sheets])):
        if not ours:
            continue
        references = sorted((REFERENCES / folder).glob("*.png"))
        if not references:
            print(f"No reference pictures in {REFERENCES / folder}")
            return 1
        rows.append(row([Image.open(path).convert("RGBA") for path in references]))
        rows.append(row(ours))
    result = Image.new("RGB", (max(r.width for r in rows), sum(r.height for r in rows)), BACKGROUND)
    y = 0
    for part in rows:
        result.paste(part, (0, y))
        y += part.height
    result.save(OUTPUT)
    print(f"Look at {OUTPUT}: portraits, heads, then bodies, with references above ours")
    return 0


if __name__ == "__main__":
    sys.exit(main())
