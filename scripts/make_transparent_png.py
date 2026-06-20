#!/usr/bin/env python3
"""Remove checkerboard / flat backgrounds and produce true RGBA PNGs."""

from __future__ import annotations

import sys
from collections import deque
from pathlib import Path

from PIL import Image


def is_background(r: int, g: int, b: int, a: int = 255) -> bool:
    if a < 10:
        return True

    spread = max(r, g, b) - min(r, g, b)
    avg = (r + g + b) / 3

    # Neutral light tones: white, checkerboard grays, soft studio backdrop.
    if spread <= 18 and avg >= 175:
        return True

    # Dark neutral backdrop remnants from failed cutouts.
    if spread <= 12 and avg <= 35:
        return True

    return False


def flood_background(pixels, w: int, h: int, seeds: list[tuple[int, int]]) -> list[list[bool]]:
    visited = [[False] * w for _ in range(h)]
    transparent = [[False] * w for _ in range(h)]
    queue: deque[tuple[int, int]] = deque(seeds)

    while queue:
        x, y = queue.popleft()
        if visited[y][x]:
            continue
        visited[y][x] = True

        r, g, b = pixels[x, y]
        if not is_background(r, g, b):
            continue

        transparent[y][x] = True
        if x > 0:
            queue.append((x - 1, y))
        if x < w - 1:
            queue.append((x + 1, y))
        if y > 0:
            queue.append((x, y - 1))
        if y < h - 1:
            queue.append((x, y + 1))

    return transparent


def remove_enclosed_background(pixels, w: int, h: int) -> list[list[bool]]:
    """Remove checkerboard islands trapped inside product cutouts (e.g. handle holes)."""
    visited = [[False] * w for _ in range(h)]
    transparent = [[False] * w for _ in range(h)]

    for sy in range(h):
        for sx in range(w):
            if visited[sy][sx]:
                continue
            r, g, b = pixels[sx, sy]
            if not is_background(r, g, b):
                visited[sy][sx] = True
                continue

            component: list[tuple[int, int]] = []
            touches_border = False
            queue: deque[tuple[int, int]] = deque([(sx, sy)])

            while queue:
                x, y = queue.popleft()
                if visited[y][x]:
                    continue
                visited[y][x] = True

                r, g, b = pixels[x, y]
                if not is_background(r, g, b):
                    continue

                component.append((x, y))
                if x == 0 or y == 0 or x == w - 1 or y == h - 1:
                    touches_border = True

                if x > 0:
                    queue.append((x - 1, y))
                if x < w - 1:
                    queue.append((x + 1, y))
                if y > 0:
                    queue.append((x, y - 1))
                if y < h - 1:
                    queue.append((x, y + 1))

            if not touches_border:
                for x, y in component:
                    transparent[y][x] = True

    return transparent


def remove_background(img: Image.Image) -> Image.Image:
    rgb = img.convert("RGB")
    w, h = rgb.size
    pixels = rgb.load()

    border_seeds: list[tuple[int, int]] = []
    for x in range(w):
        for y in (0, h - 1):
            r, g, b = pixels[x, y]
            if is_background(r, g, b):
                border_seeds.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            r, g, b = pixels[x, y]
            if is_background(r, g, b):
                border_seeds.append((x, y))

    transparent = flood_background(pixels, w, h, border_seeds)
    enclosed = remove_enclosed_background(pixels, w, h)
    for y in range(h):
        for x in range(w):
            transparent[y][x] = transparent[y][x] or enclosed[y][x]

    rgba = rgb.convert("RGBA")
    out = rgba.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = out[x, y]
            if transparent[y][x]:
                out[x, y] = (r, g, b, 0)
            else:
                out[x, y] = (r, g, b, 255)

    return rgba


def trim_transparent(img: Image.Image, padding: int = 8) -> Image.Image:
    bbox = img.getbbox()
    if not bbox:
        return img
    left, top, right, bottom = bbox
    left = max(0, left - padding)
    top = max(0, top - padding)
    right = min(img.width, right + padding)
    bottom = min(img.height, bottom + padding)
    return img.crop((left, top, right, bottom))


def process(src: Path, dst: Path) -> None:
    img = Image.open(src)
    result = remove_background(img)
    result = trim_transparent(result)
    dst.parent.mkdir(parents=True, exist_ok=True)
    result.save(dst, format="PNG", optimize=True)
    alpha = result.getchannel("A")
    print(f"{dst.name}: {result.size[0]}x{result.size[1]}, alpha {alpha.getextrema()}")


def main() -> None:
    repo_root = Path(__file__).resolve().parent.parent
    sources = repo_root / "scripts" / "sources"
    assets = repo_root / "assets" / "images"

    pairs = [
        (sources / "discover_banner_chair.png", assets / "promo_banner_chair.png"),
        (sources / "discover_banner_beauty.png", assets / "beauty_3d.png"),
        (sources / "discover_banner_kitchen.png", assets / "kitchen_accessories_3d.png"),
    ]

    for src, dst in pairs:
        if not src.exists():
            print(f"Missing source: {src}", file=sys.stderr)
            sys.exit(1)
        process(src, dst)


if __name__ == "__main__":
    main()
