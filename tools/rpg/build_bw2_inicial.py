#!/usr/bin/env python3
"""La elección del Pokémon inicial de Black 2 / White 2 (overlay 316, src/ov316/psel.c; res/graphics/psel y
res/sound de pokebw2) -> plantilla, para la pantalla EleccionInicial de Nova.

Gráficos, en `graphics/ui/inicial/`:
  fondo_<n>.png         la pantalla de abajo (PselSubBG_Load: 16.png con 19.nscr detrás y 20.nscr delante),
                        con la paleta de cada elección (sPselBGPaletteFiles: 09, 08, 10 para la 1.ª, 2.ª y
                        3.ª Ball, 07 sin elegir), 256×192
  cursor_<n>.png        los cuadros del cursor que señala la Ball (17.png, 24.ncer, 28.nanr, 11.pal;
                        secuencia 0)
  cursor.json           el origen de la celda y los fotogramas de cada cuadro

Sonidos (tools/rpg/nds_sseq.py):
  audio/sfx/ui/inicial_caja_1.ogg .. _3.ogg  SEQ_SE_SW_BELLBOX_01..03: la caja que se abre (fotogramas 160
                                             y 202 de la introducción, PSEL_INTRO_FLASH_FRAME / _SE_FRAME)
  audio/sfx/ui/inicial_elegido.ogg           SEQ_SE_SDEMO_03: al confirmar, la Ball elegida sale volando
  audio/me/pokemon_get.ogg                   SEQ_ME_POKEGET: «¡X eligió a Y!» (aspertia_city.s, MEPlay)

  python3 tools/rpg/build_bw2_inicial.py     (necesita ffmpeg)
"""
import json
import os
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]


def _pokebw2() -> Path:
    # Junto a NoomEngine (también si se corre desde un worktree, más adentro).
    d = RAIZ
    while d != d.parent:
        d = d.parent
        if (d / "pokebw2").is_dir():
            return d / "pokebw2"
    return RAIZ.parent / "pokebw2"


BW2 = _pokebw2()
sys.path.insert(0, str(RAIZ / "tools" / "rpg"))
sys.path.insert(0, str(RAIZ / "tools" / "battle"))
sys.path.insert(0, str(BW2))
from build_bw2_equipo import celda, read_nscr, read_png_indexed  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc  # noqa: E402
from tools.data.nitro_cells import read_nitro  # noqa: E402
from nds_sseq import render  # noqa: E402

PS = BW2 / "res" / "graphics" / "psel"
BASE = RAIZ / "_templates" / "project_base"
DESTINO = BASE / "graphics" / "ui" / "inicial"

# sPselBGPaletteFiles: la paleta del fondo de cada Ball y la de ninguna.
PALETAS_FONDO = [9, 8, 10, 7]

SONIDOS = [
    ("se", "sw_bellbox_01", "audio/sfx/ui/inicial_caja_1.ogg"),
    ("se", "sw_bellbox_02", "audio/sfx/ui/inicial_caja_2.ogg"),
    ("se", "sw_bellbox_03", "audio/sfx/ui/inicial_caja_3.ogg"),
    ("se", "sdemo_03", "audio/sfx/ui/inicial_elegido.ogg"),
    ("me", "pokeget", "audio/me/pokemon_get.ogg"),
]


def guardar(nombre, img):
    ruta = DESTINO / nombre
    ruta.parent.mkdir(parents=True, exist_ok=True)
    write_png_rgba(str(ruta), len(img[0]), len(img), img)


def encima(abajo, arriba):
    out = [list(f) for f in abajo]
    for y, fila in enumerate(arriba):
        for x, c in enumerate(fila):
            if c[3] > 0:
                out[y][x] = c
    return out


def pantalla8(nscr, chars_png, paleta, opaco0=False):
    """Una pantalla de BG de 8 bpp (la de abajo de psel: el índice del píxel es el color de la paleta)."""
    w, h, entradas = read_nscr(str(nscr))
    cw, ch, filas = read_png_indexed(str(chars_png))
    cols = cw // 8
    npiezas = cols * (ch // 8)
    img = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for ty in range(h // 8):
        for tx in range(w // 8):
            i = ty * (w // 8) + tx
            if i >= len(entradas):
                continue
            e = entradas[i]
            pieza, hf, vf = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1
            if pieza >= npiezas:
                continue
            sx, sy = (pieza % cols) * 8, (pieza // cols) * 8
            for y in range(8):
                for x in range(8):
                    px = filas[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)]
                    if px == 0 and not opaco0:
                        continue
                    c = paleta[px]
                    img[ty * 8 + y][tx * 8 + x] = (c[0], c[1], c[2], 255)
    return img


def fondos():
    for n, pal in enumerate(PALETAS_FONDO):
        p = read_jasc(str(PS / f"{pal:02d}.pal"))
        detras = pantalla8(PS / "19.nscr", PS / "16.png", p, opaco0=True)
        delante = pantalla8(PS / "20.nscr", PS / "16.png", p)
        img = encima(detras, delante)
        guardar(f"fondo_{n}.png", [fila[:256] for fila in img[:192]])


def cursor():
    celdas = read_nitro((PS / "24.ncer").read_bytes())["cells"]
    anims = read_nitro((PS / "28.nanr").read_bytes())["sequences"]
    pal = read_jasc(str(PS / "11.pal"))
    datos = {"cuadros": []}
    for i, fr in enumerate(anims[0]["frames"]):
        img, ox, oy = celda(celdas[fr["content"]["index"]], PS / "17.png", pal)
        guardar(f"cursor_{i}.png", img)
        datos["cuadros"].append({"origen": [ox, oy], "fotogramas": fr.get("duration", 1)})
    (DESTINO / "cursor.json").write_text(json.dumps(datos, indent=1), encoding="utf-8")


def sonidos():
    snd = str(BW2 / "res" / "sound")
    for grupo, nombre, salida in SONIDOS:
        ruta = BASE / salida
        os.makedirs(ruta.parent, exist_ok=True)
        render(snd, nombre, str(ruta), grupo, one_shot=True)
        print(salida, ruta.stat().st_size, "bytes")


def main() -> int:
    fondos()
    cursor()
    sonidos()
    return 0


if __name__ == "__main__":
    sys.exit(main())
