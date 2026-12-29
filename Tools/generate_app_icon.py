#!/usr/bin/env python3
"""
generate_app_icon.py

Renders a simple, original placeholder app icon (navy gradient, gold ring,
white football with a gold pentagon, green pitch band) and writes every PNG
size the macOS AppIcon asset set requires.

Pure Python stdlib only (zlib/struct) — no PIL needed. Optimized so the
per-pixel work is limited to the ball area; gradient rows are repeated byte
patterns.

Usage:
    python3 Tools/generate_app_icon.py
"""

import math
import os
import struct
import zlib

OUT_DIR = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "Resources", "Assets.xcassets", "AppIcon.appiconset",
)

SIZE = 512  # render size; upscaled for the 1024 slot (placeholder quality is fine)

# ---- palette --------------------------------------------------------------
BG_TOP = (0x0B, 0x12, 0x20)
BG_BOTTOM = (0x14, 0x24, 0x40)
GOLD = (0xF5, 0xC5, 0x42)
WHITE = (0xFF, 0xFF, 0xFF)
PITCH_TOP = (0x1E, 0x7A, 0x46)
PITCH_BOTTOM = (0x13, 0x4E, 0x2C)
PENTAGON = (0x0E, 0x1B, 0x33)

CORNER_RADIUS = 0.185 * SIZE

BALL_CX, BALL_CY = 0.50 * SIZE, 0.46 * SIZE
BALL_R = 0.145 * SIZE
RING_INNER = 0.185 * SIZE
RING_OUTER = 0.222 * SIZE
PENT_R = 0.055 * SIZE

PITCH_Y0 = 0.68 * SIZE
LINE_YS = [0.705 * SIZE, 0.79 * SIZE, 0.875 * SIZE]


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def rgba_bytes(color):
    return bytes((color[0], color[1], color[2], 255))


def point_in_polygon(px, py, poly):
    inside = False
    n = len(poly)
    j = n - 1
    for i in range(n):
        xi, yi = poly[i]
        xj, yj = poly[j]
        if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


def pentagon_vertices(cx, cy, radius, rotation=math.pi / 2):
    return [
        (cx + radius * math.cos(rotation + 2 * math.pi * i / 5),
         cy + radius * math.sin(rotation + 2 * math.pi * i / 5))
        for i in range(5)
    ]


PENTAGON_PTS = pentagon_vertices(BALL_CX, BALL_CY, PENT_R)


def render_raw(size):
    """Renders the icon and returns raw RGBA scanlines (with filter bytes)."""
    scale = size / SIZE
    w = h = size
    ball_cx, ball_cy = BALL_CX * scale, BALL_CY * scale
    ball_r = BALL_R * scale
    ring_inner, ring_outer = RING_INNER * scale, RING_OUTER * scale
    pitch_y0 = PITCH_Y0 * scale
    line_ys = [ly * scale for ly in LINE_YS]
    radius = CORNER_RADIUS * scale

    # Precompute solid color bytes
    gold_bytes = rgba_bytes(GOLD)
    white_bytes = rgba_bytes(WHITE)
    pentagon_bytes = rgba_bytes(PENTAGON)
    transparent = b"\x00\x00\x00\x00"

    raw = bytearray()
    for y in range(h):
        # Base row color (background or pitch gradient)
        t = y / h
        if y >= pitch_y0:
            pt = (y - pitch_y0) / (h - pitch_y0)
            base = lerp(PITCH_TOP, PITCH_BOTTOM, pt)
        else:
            base = lerp(BG_TOP, BG_BOTTOM, t)
        base_bytes = rgba_bytes(base)

        row = bytearray(b"\x00") + base_bytes * w

        # Pitch line rows are fully white
        if y >= pitch_y0:
            for ly in line_ys:
                if abs(y - ly) < 0.004 * size:
                    row = bytearray(b"\x00") + white_bytes * w
                    break

        # Corner transparency (rounded rect)
        if radius > 0:
            near_edge = (y < radius and (0 <= y < radius)) or (y >= h - radius)
            if near_edge:
                for x in range(w):
                    cx = min(max(x, radius), w - 1 - radius) if radius > 0 else x
                    cy = min(max(y, radius), h - 1 - radius) if radius > 0 else y
                    dx, dy = x - cx, y - cy
                    if dx * dx + dy * dy > radius * radius:
                        row[1 + x * 4: 5 + x * 4] = transparent

        # Ball + ring region (per-pixel work only here)
        dy = y - ball_cy
        if abs(dy) <= ring_outer:
            for x in range(w):
                dx = x - ball_cx
                dist = math.hypot(dx, dy)
                if ring_inner <= dist <= ring_outer:
                    row[1 + x * 4: 5 + x * 4] = gold_bytes
                elif dist <= ball_r:
                    if point_in_polygon(x, y, PENTAGON_PTS):
                        row[1 + x * 4: 5 + x * 4] = pentagon_bytes
                    else:
                        row[1 + x * 4: 5 + x * 4] = white_bytes

        raw += row
    return bytes(raw)


def write_png(path, raw, width, height):
    def chunk(kind, data):
        return (struct.pack(">I", len(data)) + kind + data
                + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF))

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", ihdr)
           + chunk(b"IDAT", zlib.compress(raw, 6))
           + chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(png)


def downsample(raw, size):
    """2x2 box downsample of raw scanlines, keeping the filter-byte layout."""
    half = size // 2
    stride = size * 4 + 1
    out_stride = half * 4 + 1
    out = bytearray(half * out_stride)
    for y in range(half):
        out[y * out_stride] = 0  # filter byte
        for x in range(half):
            acc = [0, 0, 0, 0]
            for dy in range(2):
                src_row = (y * 2 + dy) * stride + 1
                for dx in range(2):
                    off = src_row + (x * 2 + dx) * 4
                    for i in range(4):
                        acc[i] += raw[off + i]
            off = y * out_stride + 1 + x * 4
            for i in range(4):
                out[off + i] = acc[i] // 4
    return bytes(out), half


def upscale_nearest(raw, size, factor):
    """Nearest-neighbor upscale by an integer factor."""
    w = size * factor
    out = bytearray(w * w * 4)
    for y in range(size):
        for x in range(size):
            src = (y * (size * 4 + 1) + 1) + x * 4
            px = raw[src: src + 4]
            for dy in range(factor):
                row = ((y * factor + dy) * w + x * factor) * 4
                for dx in range(factor):
                    out[row + dx * 4: row + dx * 4 + 4] = px
    return bytes(out), w


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    print(f"Rendering app icon into {OUT_DIR}")

    raw = render_raw(SIZE)
    raws = {SIZE: raw}
    size = SIZE
    while size > 16:
        raw, size = downsample(raw, size)
        raws[size] = raw

    raws[1024], _ = upscale_nearest(raws[512], 512, 2)

    targets = {
        "icon_16x16.png": 16,
        "icon_16x16@2x.png": 32,
        "icon_32x32.png": 32,
        "icon_32x32@2x.png": 64,
        "icon_128x128.png": 128,
        "icon_128x128@2x.png": 256,
        "icon_256x256.png": 256,
        "icon_256x256@2x.png": 512,
        "icon_512x512.png": 512,
        "icon_512x512@2x.png": 1024,
    }
    for name, px in targets.items():
        path = os.path.join(OUT_DIR, name)
        write_png(path, raws[px], px, px)
        print(f"  wrote {name} ({px}x{px})", flush=True)

    print("Done. Replace with a real designed icon before shipping.", flush=True)


if __name__ == "__main__":
    main()