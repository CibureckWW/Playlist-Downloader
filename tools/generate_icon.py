"""Prepare the Windows icon from the project artwork.

The source design lives in ``assets/app.png``.  This script never redraws it:
it only converts the PNG into a multi-size ``app.ico`` used by the window,
the taskbar and the PyInstaller executable.
"""

from __future__ import annotations

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
SOURCE = ASSETS / "app.png"
TARGET = ASSETS / "app.ico"

ICO_SIZES = [(16, 16), (24, 24), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]


def main() -> None:
    if not SOURCE.is_file():
        raise SystemExit(f"Source artwork not found: {SOURCE}")

    image = Image.open(SOURCE).convert("RGBA")
    # Keep the artwork square and centred so Windows never distorts it.
    side = min(image.size)
    left = (image.width - side) // 2
    top = (image.height - side) // 2
    if (left, top, side, side) != (0, 0, image.width, image.height):
        image = image.crop((left, top, left + side, top + side))

    image.save(TARGET, sizes=ICO_SIZES)
    print(f"Icon written to {TARGET}")


if __name__ == "__main__":
    main()
