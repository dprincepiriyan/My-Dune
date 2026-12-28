#!/usr/bin/env python3
"""Draws the crysknife cursors into icons/cursors, in the Xcursor format. Only needed after changing the drawing."""
import pathlib, struct, subprocess

SIZES = 24, 30, 32, 36, 48, 64, 72, 96
TIP = 2 / 32  # where it clicks, as a part of the size

def svg(blade, shade, glow):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" stroke-linecap="round" stroke-linejoin="round">
<path d="M20 20L27.500 27.500" stroke="#14100c" stroke-width="7.400"/>
<path d="M20 20L27.500 27.500" stroke="#8a4f24" stroke-width="4.800"/>
<path d="M24.600 21.400L21.400 24.600M27.400 24.200L24.200 27.400" stroke="#ecc48c" stroke-width="1.100"/>
<path d="M2 2C12 3 20 8 22.500 16.500L16.500 22.500C10.500 18 6 12 2 2z" fill="{blade}" stroke="{glow}" stroke-width="2.600"/>
<path d="M2 2C12 3 20 8 22.500 16.500L16.500 22.500C10.500 18 6 12 2 2z" fill="{blade}"/>
<path d="M2 2C8 9 13 14 19.500 19.500L16.500 22.500C10.500 18 6 12 2 2z" fill="{shade}"/>
<path d="M23.800 15.800L15.800 23.800" stroke="#14100c" stroke-width="4.200"/>
<path d="M23.800 15.800L15.800 23.800" stroke="#d9a04a" stroke-width="2"/>
</svg>'''

def image(drawing, size):
    rgba = subprocess.run(f"rsvg-convert -w {size} -h {size} | magick png:- -depth 8 rgba:-", shell=True, check=True, input=drawing.encode(), capture_output=True).stdout
    assert len(rgba) == size * size * 4
    pixels = b"".join(bytes((b * a // 255, g * a // 255, r * a // 255, a)) for r, g, b, a in struct.iter_unpack("4B", rgba))
    tip = round(size * TIP)
    return struct.pack("<9I", 36, 0xFFFD0002, size, 1, size, size, tip, tip, 0) + pixels

def cursor(drawing):
    images = [image(drawing, s) for s in SIZES]
    at, contents = 16 + 12 * len(images), b""
    for size, data in zip(SIZES, images):
        contents += struct.pack("<3I", 0xFFFD0002, size, at)
        at += len(data)
    return struct.pack("<4s3I", b"Xcur", 16, 0x10000, len(images)) + contents + b"".join(images)

here = pathlib.Path(__file__).parent / "cursors"
here.mkdir(exist_ok=True)
(here / "default").write_bytes(cursor(svg("#fbf0d8", "#d8c39c", "#14100c")))
(here / "pointer").write_bytes(cursor(svg("#d3ebff", "#6fb6ec", "#1f6fb0")))
