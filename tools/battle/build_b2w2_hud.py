#!/usr/bin/env python3
"""Gráficos del cuadro de PS (HUD) de Pokémon Black 2 / White 2, desde la descompilación pokebw2.

El cuadro de B2W2 (src/ov168/btlv_gauge.c) son sprites de la DS hechos de tiles de 8×8: cada
pieza es una celda (.ncer) que coloca trozos (OAM) de una hoja de tiles (.png indexado) y se
pinta con una paleta JASC (.pal). Este script monta cada pieza con su paleta real y la guarda
como PNG con transparencia en _templates/project_base/graphics/ui/battle/hud/:

  frame_player.png, frame_foe.png      el cuadro (archivos 0x1b6/0x1b3 con sus celdas), 128×32
  hp_bar.png                           la barra con «PS» (0x1bf), 64×8; el relleno va en x 8..56
  hp_fill_green/yellow/red.png         relleno lleno de la barra (hoja 0x1b2: grupos 0/0x120/0x240)
  hp_empty.png                         barra vacía (nivel 0 de cada tile), 48×8
  exp_bar.png, exp_fill.png, exp_empty.png   barra de experiencia (0x1c5; relleno en 0x400)
  hp_numbers.png, digits.png           marco de «PS actuales/máximos» (0x1c8) y dígitos 0-9 (0x520)
  gender_male.png, gender_female.png   símbolos de sexo (0x380), 8×16
  status_par/frz/slp/psn/brn/fnt.png   iconos de estado (app_menu_common 0xc, celdas 0xe)
  layout.json                          posiciones de cada pieza en el cuadro (BtlvGauge_SetPos)

Usa tools/data/nitro_cells.py de pokebw2 para leer las celdas. No necesita PIL.
Uso: python3 tools/battle/build_b2w2_hud.py [ruta de pokebw2]
"""
import json
import os
import struct
import subprocess
import sys
import tempfile
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
OUT = os.path.join(ROOT, "_templates", "project_base", "graphics", "ui", "battle", "hud")
BTLV = os.path.join(SRC, "res", "graphics", "btlv")
APP = os.path.join(SRC, "res", "graphics", "app_menu_common")
GAUGE_PALETTE = os.path.join(BTLV, "431.pal")      # GAUGE_PALETTE_FILE de Black 2 (0x1af)
STATUS_PALETTE = os.path.join(APP, "011.pal")      # AppMenuCommon_GetStatusIconPaletteFile (0xb)


# --------------------------------------------------------------------------- PNG

def read_png_indexed(path):
    """PNG indexado de 8 bits -> (ancho, alto, filas de índices)."""
    data = open(path, "rb").read()
    pos, idat, w, h, depth, ctype = 8, b"", 0, 0, 8, 3
    while pos < len(data):
        n = struct.unpack(">I", data[pos:pos + 4])[0]
        kind = data[pos + 4:pos + 8]
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype = struct.unpack(">IIBB", body[:10])
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    assert ctype == 3 and depth in (4, 8), (path, ctype, depth)
    raw = zlib.decompress(idat)
    stride = (w * depth + 7) // 8
    rows, prev, i = [], bytearray(stride), 0
    for _ in range(h):
        f = raw[i]
        line = bytearray(raw[i + 1:i + 1 + stride])
        i += 1 + stride
        for x in range(stride):
            a = line[x - 1] if x >= 1 else 0
            b = prev[x]
            c = prev[x - 1] if x >= 1 else 0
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
        if depth == 8:
            rows.append(list(line))
        else:
            px = []
            for byte in line:
                px += [byte >> 4, byte & 15]
            rows.append(px[:w])
    return w, h, rows


def write_png_rgba(path, w, h, pixels):
    raw = b"".join(b"\x00" + bytes(c for px in pixels[y] for c in px) for y in range(h))

    def chunk(kind, body):
        return struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body) & 0xFFFFFFFF)

    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    open(path, "wb").write(png)


def read_jasc(path):
    lines = open(path).read().split()
    n = int(lines[2])
    return [tuple(int(v) for v in lines[3 + i * 3:6 + i * 3]) for i in range(n)]


# --------------------------------------------------------------------------- Tiles y celdas

class Sheet:
    """Hoja de tiles 4bpp de 8×8, en orden 1D (de izquierda a derecha y de arriba abajo)."""

    def __init__(self, png, palette):
        self.w, self.h, self.rows = read_png_indexed(png)
        self.pal = palette
        self.cols = self.w // 8

    def tile(self, t):
        tx, ty = (t % self.cols) * 8, (t // self.cols) * 8
        out = []
        for y in range(8):
            row = []
            for x in range(8):
                if ty + y >= self.h:
                    row.append((0, 0, 0, 0))
                    continue
                i = self.rows[ty + y][tx + x] & 15
                r, g, b = self.pal[i] if i < len(self.pal) else (0, 0, 0)
                row.append((r, g, b, 0 if i == 0 else 255))
            out.append(row)
        return out


def blank(w, h):
    return [[(0, 0, 0, 0) for _ in range(w)] for _ in range(h)]


def blit_tile(img, tile, x0, y0):
    for y in range(8):
        for x in range(8):
            if 0 <= y0 + y < len(img) and 0 <= x0 + x < len(img[0]):
                img[y0 + y][x0 + x] = tile[y][x]


def strip(sheet, tiles):
    """Tiles en fila (para barras y dígitos)."""
    img = blank(8 * len(tiles), 8)
    for i, t in enumerate(tiles):
        blit_tile(img, sheet.tile(t), i * 8, 0)
    return img


def compose_cell(sheet, cell):
    """Monta una celda: cada OAM toma width/8 × height/8 tiles seguidos desde character*2 (1d_64k)."""
    oams = cell["oams"]
    x0 = min(o["x"] for o in oams)
    y0 = min(o["y"] for o in oams)
    w = max(o["x"] + o["width"] for o in oams) - x0
    h = max(o["y"] + o["height"] for o in oams) - y0
    img = blank(w, h)
    for o in oams:
        t = o["character"] * 2
        for ty in range(o["height"] // 8):
            for tx in range(o["width"] // 8):
                blit_tile(img, sheet.tile(t), o["x"] - x0 + tx * 8, o["y"] - y0 + ty * 8)
                t += 1
    return img, w, h, (x0, y0)


def load_cells(path):
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "cells.json")
        subprocess.run([sys.executable, os.path.join(SRC, "tools", "data", "nitro_cells.py"), "dump", path, out],
                       check=True, capture_output=True)
        return json.load(open(out))["cells"]


def save(name, img):
    write_png_rgba(os.path.join(OUT, name), len(img[0]), len(img), img)


def main():
    os.makedirs(OUT, exist_ok=True)
    pal = read_jasc(GAUGE_PALETTE)[:16]
    shared = Sheet(os.path.join(BTLV, "434.png"), pal)      # 0x1b2: relleno, dígitos, sexo
    origin = {}
    pieces = {"frame_player": (438, 439), "frame_foe": (435, 436), "hp_bar": (447, 448),
              "exp_bar": (453, 454), "hp_numbers": (456, 457)}
    for name, (png, ncer) in pieces.items():
        sheet = Sheet(os.path.join(BTLV, "%d.png" % png), pal)
        img, w, h, org = compose_cell(sheet, load_cells(os.path.join(BTLV, "%d.ncer" % ncer))[0])
        save(name + ".png", img)
        origin[name] = {"size": [w, h], "origin": list(org)}
    # Relleno: 9 tiles por color (nivel 0..8), verde en el tile 0, amarillo en 9, rojo en 18.
    for color, base in (("green", 0), ("yellow", 9), ("red", 18)):
        save("hp_fill_%s.png" % color, strip(shared, [base + 8] * 6))
    save("hp_empty.png", strip(shared, [0] * 6))
    save("exp_fill.png", strip(shared, [32 + 8] * 10))
    save("exp_empty.png", strip(shared, [32] * 10))
    save("digits.png", strip(shared, list(range(41, 51))))
    for sex, name in ((0, "male"), (1, "female")):
        img = blank(8, 16)
        blit_tile(img, shared.tile(28 + sex * 2), 0, 0)
        blit_tile(img, shared.tile(29 + sex * 2), 0, 8)
        save("gender_%s.png" % name, img)
    # Iconos de estado (APP_STATUS_ICON_*: 1 PAR, 2 FRZ, 3 SLP, 4 PSN, 5 BRN, 6 FNT).
    spal = read_jasc(STATUS_PALETTE)
    cells = load_cells(os.path.join(APP, "014.ncer"))
    for idx, name in ((1, "par"), (2, "frz"), (3, "slp"), (4, "psn"), (5, "brn"), (6, "fnt")):
        cell = cells[idx]
        row = cell["oams"][0].get("palette", 0)
        sheet = Sheet(os.path.join(APP, "012.png"), spal[row * 16:row * 16 + 16])
        img, _, _, _ = compose_cell(sheet, cell)
        save("status_%s.png" % name, img)
    # Posiciones de B2W2 (BtlvGauge_SetPos), respecto al centro del cuadro de 128×32.
    layout = {
        "note": "Coordenadas de la DS (1x) respecto al centro del cuadro; cada pieza por su esquina de arriba a la izquierda.",
        "pieces": origin,
        "player": {"hp_bar": [8 - 24, 7 - 8], "hp_numbers": [16 - 24, 13 - 8], "status": [-30 - 16, 8 - 8],
                   "exp_bar": [8 - 48, 21 - 8], "name": [-64 + 8, -16], "level": [-64 + 88, -16]},
        "foe": {"hp_bar": [0 - 24, 7 - 8], "status": [-38 - 16, 8 - 8], "name": [-64 + 16, -16],
                "level": [-64 + 96, -16]},
        "hp_fill_x": 8, "exp_fill_x": 8, "screen_center_player": [216, 120], "screen_center_foe": [44, 40],
    }
    json.dump(layout, open(os.path.join(OUT, "layout.json"), "w"), indent=1)
    print("HUD de B2W2:", sorted(os.listdir(OUT)))


if __name__ == "__main__":
    main()
