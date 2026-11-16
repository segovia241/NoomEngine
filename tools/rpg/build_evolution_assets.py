#!/usr/bin/env python3
"""Recursos de la escena de evolución de la plantilla, desde pokebw2 (B2W2) y Essentials.

pokebw2 res/graphics/evolution_demo/ (texturas blancas con transparencia que el juego tiñe):
  stripes.png   08/demo_sinka01.png  rayas horizontales del fondo (64×64)
  glow.png      10/texture00.png     brillo circular (el cuarto de 16×16 en espejo -> 32×32)
  sparkle.png   10/texture02.png     destello de cuatro puntas (64×64)
  ray.png       10/texture03.png     rayo (8×64)
  ring.png      10/texture04.png     anillo (el cuarto de 32×32 en espejo -> 64×64)
Essentials Audio:
  audio/bgm/evolution.ogg            BGM/Evolution.ogg
  audio/me/evolution_start.ogg       ME/Evolution start.ogg
  audio/me/evolution_success.ogg     ME/Evolution success.ogg

Uso: python3 tools/rpg/build_evolution_assets.py [pokebw2] [Essentials]
"""
import os
import shutil
import struct
import sys
import zlib

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "battle"))
from build_b2w2_hud import write_png_rgba  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
ESS = sys.argv[2] if len(sys.argv) > 2 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
BASE = os.path.join(ROOT, "_templates", "project_base")
SRC = os.path.join(BW2, "res", "graphics", "evolution_demo")


def read_rgba(path):
    data = open(path, "rb").read()
    pos, idat = 8, b""
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        kind, body = data[pos + 4:pos + 8], data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h = struct.unpack(">II", body[:8])
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    raw, stride, rows, prev, i = zlib.decompress(idat), w * 4, [], bytearray(w * 4), 0
    for _ in range(h):
        f, line = raw[i], bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - 4] if x >= 4 else 0
            b = prev[x]
            c = prev[x - 4] if x >= 4 else 0
            if f == 1:
                line[x] = (line[x] + a) & 255
            elif f == 2:
                line[x] = (line[x] + b) & 255
            elif f == 3:
                line[x] = (line[x] + ((a + b) >> 1)) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[x] = (line[x] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
        prev = line
        rows.append([tuple(line[x * 4:x * 4 + 4]) for x in range(w)])
    return w, h, rows


def mirror4(rows):
    """Cuarto de arriba a la izquierda -> imagen entera en espejo."""
    top = [r + r[::-1] for r in rows]
    return top + top[::-1]


def main():
    out = os.path.join(BASE, "graphics", "ui", "evolution")
    os.makedirs(out, exist_ok=True)
    for name, src, mirror in (("stripes", "08/demo_sinka01.png", False), ("glow", "10/texture00.png", True),
                              ("sparkle", "10/texture02.png", False), ("ray", "10/texture03.png", False),
                              ("ring", "10/texture04.png", True)):
        w, h, rows = read_rgba(os.path.join(SRC, src))
        if mirror:
            rows = mirror4(rows)
            w, h = w * 2, h * 2
        write_png_rgba(os.path.join(out, name + ".png"), w, h, rows)
    for dst, src in (("bgm/evolution.ogg", "BGM/Evolution.ogg"), ("me/evolution_start.ogg", "ME/Evolution start.ogg"),
                     ("me/evolution_success.ogg", "ME/Evolution success.ogg")):
        d = os.path.join(BASE, "audio", dst)
        os.makedirs(os.path.dirname(d), exist_ok=True)
        shutil.copyfile(os.path.join(ESS, "Audio", src), d)
    print("evolución:", sorted(os.listdir(out)))


if __name__ == "__main__":
    main()
