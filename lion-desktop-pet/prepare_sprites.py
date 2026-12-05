#!/usr/bin/env python3
"""Prepare a transparent, evenly sized 4x6 sprite sheet for LionPet."""
from collections import deque
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent
INPUT_FILE = ROOT / "Pixel Lion Cub Animation Sprite Sheet.png"
OUTPUT_DIR = ROOT / "Resources"
OUTPUT_FILE = OUTPUT_DIR / "spritesheet.png"
COLS, ROWS, CELL_SIZE, PADDING = 4, 6, 128, 8
WHITE_THRESHOLD = 230


def remove_edge_background(image: Image.Image) -> Image.Image:
    """Remove near-white pixels connected to the image's outer border only."""
    rgba = image.convert("RGBA")
    pixels = rgba.load()
    width, height = rgba.size
    visited = bytearray(width * height)
    queue = deque()

    def is_background(x, y):
        r, g, b, a = pixels[x, y]
        return a == 0 or (r >= WHITE_THRESHOLD and g >= WHITE_THRESHOLD and b >= WHITE_THRESHOLD)

    def add(x, y):
        index = y * width + x
        if not visited[index] and is_background(x, y):
            visited[index] = 1
            queue.append((x, y))

    for x in range(width):
        add(x, 0)
        add(x, height - 1)
    for y in range(height):
        add(0, y)
        add(width - 1, y)

    while queue:
        x, y = queue.popleft()
        pixels[x, y] = (0, 0, 0, 0)
        if x > 0: add(x - 1, y)
        if x + 1 < width: add(x + 1, y)
        if y > 0: add(x, y - 1)
        if y + 1 < height: add(x, y + 1)
    return rgba


def main():
    if not INPUT_FILE.exists():
        raise SystemExit(
            f"Missing source image: {INPUT_FILE.name}\n"
            "Copy the uploaded sprite sheet into this project folder and try again."
        )

    image = remove_edge_background(Image.open(INPUT_FILE))
    cell_w, cell_h = image.width / COLS, image.height / ROWS
    sprites = []

    for row in range(ROWS):
        for col in range(COLS):
            bounds = (
                round(col * cell_w), round(row * cell_h),
                round((col + 1) * cell_w), round((row + 1) * cell_h),
            )
            cell = image.crop(bounds)
            bbox = cell.getbbox()
            sprite = cell.crop(bbox) if bbox else Image.new("RGBA", (1, 1))
            sprites.append((row, col, sprite))

    largest = max(max(sprite.width, sprite.height) for _, _, sprite in sprites)
    scale = (CELL_SIZE - 2 * PADDING) / largest
    sheet = Image.new("RGBA", (COLS * CELL_SIZE, ROWS * CELL_SIZE), (0, 0, 0, 0))

    for row, col, sprite in sprites:
        width = max(1, round(sprite.width * scale))
        height = max(1, round(sprite.height * scale))
        sprite = sprite.resize((width, height), Image.Resampling.NEAREST)
        x = col * CELL_SIZE + (CELL_SIZE - width) // 2
        y = row * CELL_SIZE + CELL_SIZE - PADDING - height
        sheet.alpha_composite(sprite, (x, y))

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    sheet.save(OUTPUT_FILE, optimize=True)
    print(f"Created {OUTPUT_FILE.relative_to(ROOT)} (4x6 frames)")


if __name__ == "__main__":
    main()
