#!/usr/bin/env python3
"""Draws the crysknife cursors into icons/cursors, in the Xcursor format. Only needed after changing the drawing."""
import pathlib, struct, subprocess

SIZES = 24, 30, 32, 36, 48, 64, 72, 96
TIP = 2 / 32  # where it clicks, as a part of the size

def svg(blade, shade, light, line):
    edge = "M2 2C8 4.800 16.500 11.500 21 18L18.100 22C15.500 19.600 14.200 17.600 12.300 16.600C9.500 14.200 4.800 8.800 2 2z"
    hilt = "M21 18L23 19.200C24.800 21.500 25.500 25.500 29.900 27.400C30.300 28.600 29.900 29.500 28.900 29.700C27.600 30.100 26.400 30 25.400 29.800C23.600 27.500 21.800 23.800 18.100 22z"
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" stroke-linecap="round" stroke-linejoin="round">
<path d="{hilt}" fill="#a39d8d" stroke="#14100c" stroke-width="1.900"/>
<path d="{edge}" fill="{blade}" stroke="{line}" stroke-width="1.900"/>
<path d="{hilt}" fill="#a39d8d"/>
<path d="M21.400 19.900L23 20.500C24.600 22.900 25.200 26 28 28C27.300 29 26.400 29.200 25.700 28.900C23.900 26.500 22.500 23.500 19.900 21.900z" fill="#3a3024"/>
<path d="M22.600 23.200L24 22.700M23.900 25.700L25.300 25" stroke="#6b5a44" stroke-width=".500"/>
<path d="{edge}" fill="{blade}"/>
<path d="M17.500 13.800L21 18L18.100 22L16.400 20.300C18.300 18.800 18.600 16.300 17.500 13.800z" fill="{shade}"/>
<path d="M4 3.900C9 7.600 13.500 11.800 17 16" fill="none" stroke="{light}" stroke-width=".900"/>
<path d="M14.700 18.400C15.200 16.700 16.800 16 18.600 16.500M17.200 13.600C16.700 15.800 17.600 18 19.500 19.300M11.500 13.400L13.400 15.200" fill="none" stroke="#3a3024" stroke-width=".450"/>
<path d="M21 18L18.100 22" stroke="#14100c" stroke-width=".900"/>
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
(here / "default").write_bytes(cursor(svg("#dadcc0", "#8f8f7c", "#fbfbee", "#14100c")))
(here / "pointer").write_bytes(cursor(svg("#8cc8f4", "#3f86bd", "#eaf6ff", "#14406a")))
