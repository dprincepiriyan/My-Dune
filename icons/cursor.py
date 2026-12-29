#!/usr/bin/env python3
"""Draws the cursors into icons/cursors, in the Xcursor format. Only needed after changing a drawing."""

import pathlib
import struct
import subprocess
from concurrent.futures import ThreadPoolExecutor

SIZES = 24, 30, 32, 36, 48, 64, 72, 96
FEWER = 24, 36, 48, 72  # for the moving ones, which hold many pictures
TIP = 2, 2  # where it clicks, in the 32 units of a drawing
MIDDLE = 16, 16


def knife(blade, shade, light, line):
    edge = "M2 2C8 4.800 16.500 11.500 21 18L18.100 22C15.500 19.600 14.200 17.600 12.300 16.600C9.500 14.200 4.800 8.800 2 2z"
    hilt = "M21 18L23 19.200C24.800 21.500 25.500 25.500 29.900 27.400C30.300 28.600 29.900 29.500 28.900 29.700C27.600 30.100 26.400 30 25.400 29.800C23.600 27.500 21.800 23.800 18.100 22z"
    return f'''<path d="{hilt}" fill="#a39d8d" stroke="#14100c" stroke-width="1.900"/>
<path d="{edge}" fill="{blade}" stroke="{line}" stroke-width="1.900"/>
<path d="{hilt}" fill="#a39d8d"/>
<path d="M21.400 19.900L23 20.500C24.600 22.900 25.200 26 28 28C27.300 29 26.400 29.200 25.700 28.900C23.900 26.500 22.500 23.500 19.900 21.900z" fill="#3a3024"/>
<path d="M22.600 23.200L24 22.700M23.900 25.700L25.300 25" stroke="#6b5a44" stroke-width=".500"/>
<path d="{edge}" fill="{blade}"/>
<path d="M17.500 13.800L21 18L18.100 22L16.400 20.300C18.300 18.800 18.600 16.300 17.500 13.800z" fill="{shade}"/>
<path d="M4 3.900C9 7.600 13.500 11.800 17 16" fill="none" stroke="{light}" stroke-width=".900"/>
<path d="M14.700 18.400C15.200 16.700 16.800 16 18.600 16.500M17.200 13.600C16.700 15.800 17.600 18 19.500 19.300M11.500 13.400L13.400 15.200" fill="none" stroke="#3a3024" stroke-width=".450"/>
<path d="M21 18L18.100 22" stroke="#14100c" stroke-width=".900"/>
'''


def outlined(path, width=2):
    """A bone line with a dark edge."""
    return "".join(
        f'<path d="{path}" fill="none" stroke="{c}" stroke-width="{w}"/>'
        for c, w in (("#14100c", width + 2), ("#dadcc0", width))
    )


def turned(drawing, degrees, x=16, y=16):
    return f'<g transform="rotate({degrees} {x} {y})">{drawing}</g>'


def maw(degrees):
    """The worm's mouth, seen from the front."""
    teeth = "".join(
        turned('<path d="M14.500 5.600h3L16 11z" fill="#fbf0d8"/>', a * 22.5 + degrees)
        for a in range(16)
    )
    return f'<circle cx="16" cy="16" r="13" fill="#a9622c" stroke="#14100c" stroke-width="1.600"/><circle cx="16" cy="16" r="10.800" fill="#1a0f08"/>{teeth}'


def image(drawing, size, click, delay):
    drawing = f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 32 32" stroke-linecap="round" stroke-linejoin="round">{drawing}</svg>'
    rgba = subprocess.run(
        f"rsvg-convert -w {size} -h {size} | magick png:- -depth 8 rgba:-",
        shell=True,
        check=True,
        input=drawing.encode(),
        capture_output=True,
    ).stdout
    assert len(rgba) == size * size * 4
    pixels = b"".join(
        bytes((b * a // 255, g * a // 255, r * a // 255, a))
        for r, g, b, a in struct.iter_unpack("4B", rgba)
    )
    x, y = (round(size * c / 32) for c in click)
    return struct.pack("<9I", 36, 0xFFFD0002, size, 1, size, size, x, y, delay) + pixels


def cursor(name, click, *frames):
    """One drawing, or several that play in a loop."""
    todo = [(f, s) for s in (FEWER if len(frames) > 1 else SIZES) for f in frames]
    with ThreadPoolExecutor() as pool:
        images = list(
            pool.map(lambda job: image(*job, click, 50 if len(frames) > 1 else 0), todo)
        )
    at, contents = 16 + 12 * len(images), b""
    for (_, size), data in zip(todo, images):
        contents += struct.pack("<3I", 0xFFFD0002, size, at)
        at += len(data)
    (here / name).write_bytes(
        struct.pack("<4s3I", b"Xcur", 16, 0x10000, len(images))
        + contents
        + b"".join(images)
    )


here = pathlib.Path(__file__).parent / "cursors"
here.mkdir(exist_ok=True)
bone = knife("#dadcc0", "#8f8f7c", "#fbfbee", "#14100c")
cursor("default", TIP, bone)
cursor("pointer", TIP, knife("#8cc8f4", "#3f86bd", "#eaf6ff", "#14406a"))
# Sixteen teeth, 22.5 degrees apart: after ten steps of 2.25 the mouth looks the same again.
cursor("wait", MIDDLE, *(maw(2.25 * n) for n in range(10)))
cursor(
    "progress",
    TIP,
    *(
        f'<g transform="scale(.8)">{bone}</g><g transform="translate(17 1) scale(.45)">{maw(2.25 * n)}</g>'
        for n in range(10)
    ),
)
cursor(
    "text",
    MIDDLE,
    outlined(
        "M12 5C14 5 16 6 16 8V24C16 26 14 27 12 27M20 5C18 5 16 6 16 8M20 27C18 27 16 26 16 24",
        1.6,
    ),
)
across = outlined("M5 16H27M10 11L5 16L10 21M22 11L27 16L22 21")
cursor("ew-resize", MIDDLE, across)
cursor("ns-resize", MIDDLE, turned(across, 90))
cursor("nwse-resize", MIDDLE, turned(across, 45))
cursor("nesw-resize", MIDDLE, turned(across, -45))
cursor(
    "move",
    MIDDLE,
    outlined(
        "M4 16H28M16 4V28M8 12L4 16L8 20M24 12L28 16L24 20M12 8L16 4L20 8M12 24L16 28L20 24",
        1.8,
    ),
)
cursor("crosshair", MIDDLE, outlined("M16 5V13M16 19V27M5 16H13M19 16H27", 1.6))
cursor(
    "not-allowed",
    MIDDLE,
    '<path d="M16 6a10 10 0 1 0 .01 0M9 9L23 23" fill="none" stroke="#14100c" stroke-width="5"/><path d="M16 6a10 10 0 1 0 .01 0M9 9L23 23" fill="none" stroke="#e0563a" stroke-width="3"/>',
)
