#!/usr/bin/env python3
"""Pinta una pantalla de fondo de la DS (NSCR, de pokebw2) como PNG RGBA.

Una pantalla es un mapa de tiles de 8×8: cada entrada de 16 bits da el tile (10 bits), el volteo
horizontal y vertical y el banco de paleta (4 bits, 16 colores). Los tiles son los de una hoja
(PNG indexado de pokebw2, cuyos píxeles son índices de paleta) y los colores, los de una paleta
JASC. El índice 0 de cada banco es transparente.

  python3 nitro_screen.py PANTALLA.nscr HOJA.png PALETA.pal SALIDA.png [banco_base] [tile_base]
"""
import os
import struct
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "battle"))
from build_b2w2_hud import read_png_indexed, read_jasc, write_png_rgba  # noqa: E402


def read_nscr(path):
    d = open(path, "rb").read()
    assert d[:4] == b"RCSN", path
    off = struct.unpack("<H", d[12:14])[0]   # tamaño de la cabecera
    w, h = struct.unpack("<HH", d[off + 8:off + 12])
    size = struct.unpack("<I", d[off + 16:off + 20])[0]
    data = d[off + 20:off + 20 + size]
    entries = list(struct.unpack("<%dH" % (len(data) // 2), data))
    return w, h, entries


def render(nscr, chars_png, pal_path, bank_base=0, tile_base=0, opaque_index0=False, force_bank=None):
    w, h, entries = read_nscr(nscr)
    cw, ch, rows = read_png_indexed(chars_png)
    pal = read_jasc(pal_path)
    cols = cw // 8
    ntiles = cols * (ch // 8)
    tw, th = w // 8, h // 8
    img = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for ty in range(th):
        for tx in range(tw):
            i = ty * tw + tx
            if i >= len(entries):
                continue
            e = entries[i]
            tile = (e & 0x3FF) - tile_base
            hf, vf, bank = (e >> 10) & 1, (e >> 11) & 1, (e >> 12) - bank_base
            if force_bank is not None:
                bank = force_bank
            if tile < 0 or tile >= ntiles:
                continue
            sx, sy = (tile % cols) * 8, (tile // cols) * 8
            for y in range(8):
                for x in range(8):
                    px = rows[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)]
                    idx = bank * 16 + (px & 15) if px < 16 else px
                    if (px & 15) == 0 and px < 16 and not opaque_index0:
                        continue
                    c = pal[idx] if 0 <= idx < len(pal) else (255, 0, 255)
                    img[ty * 8 + y][tx * 8 + x] = (c[0], c[1], c[2], 255)
    return w, h, img


if __name__ == "__main__":
    a = sys.argv
    w, h, img = render(a[1], a[2], a[3], int(a[5]) if len(a) > 5 else 0, int(a[6]) if len(a) > 6 else 0)
    write_png_rgba(a[4], w, h, img)
