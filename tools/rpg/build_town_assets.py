#!/usr/bin/env python3
"""Recursos del pueblo, la Ruta 1 y el Centro Pokémon de la plantilla.

Tilesets (de la carpeta de arriba del repositorio, donde los dejó el usuario):
  Outside.png     -> graphics/tilesets/unova/outside.png      tiles de 8 px (4016 de alto, 8 columnas)
  pokecenter.png  -> graphics/tilesets/unova/pokecenter.png   tiles de 16 px (interior del Centro)
  doors_b.png     -> graphics/tilesets/unova/doors_b.png      puertas: 4 estilos x 4 fotogramas de 16 px
  Las casillas vacías vienen marcadas con una X roja: se dejan transparentes (cuadros de 8 px en
  Outside.png, de 16 px en pokecenter.png). El magenta ya es transparente.

De pokebw2:
  Cartel del lugar (res/graphics/field_place_name, field_place_name.c) -> graphics/ui/place_name/
    plate.png         textura de puntos oscura de la placa (pantalla 2, hoja 0, paleta 1)
    icon_city.png, icon_bridge.png, icon_forest.png, icon_none.png, icon_route_N.png
                      escudos del tipo de lugar (archivos 13, 21, 109, 17 y 25-105, con su paleta)
  Música (tools/rpg/nds_sseq.py) -> audio/bgm/field/ y su RpgMusicTrack en data/music/
    nuvema_town  SEQ_BGM_T_01 (Pueblo Arcilla), route_1  SEQ_BGM_R_A (Ruta 1),
    pokemon_center  SEQ_BGM_POKECEN
  Puertas (tools/rpg/nds_sequence.py) -> audio/sfx/field/
    door_open SEQ_SE_FLD_20, door_close SEQ_SE_FLD_21, door_auto SEQ_SE_FLD_22 (puerta automática)

Uso: python3 tools/rpg/build_town_assets.py [ruta de pokebw2] [carpeta de los PNG]   (necesita ffmpeg)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from png_rgba import read_png_rgba, write_png_rgba  # noqa: E402
from nitro_screen import render as render_screen  # noqa: E402
from build_b2w2_hud import read_jasc, read_png_indexed  # noqa: E402
from nds_sequence import render as render_se  # noqa: E402
from nds_sseq import render as render_bgm  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
PNGS = sys.argv[2] if len(sys.argv) > 2 else os.path.dirname(ROOT)
BASE = os.path.join(ROOT, "_templates", "project_base")
SND = os.path.join(BW2, "res", "sound")
PLACE = os.path.join(BW2, "res", "graphics", "field_place_name")

RED, WHITE = (255, 0, 0), (255, 255, 255)
# Escudos del cartel: archivo de pokebw2 -> nombre (las rutas, en el orden de sus números)
ROUTE_ICONS = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18, 19, 20, 22, 23]
MUSIC = [("t_01", "nuvema_town", "Pueblo Arcilla"), ("r_a", "route_1", "Ruta 1"),
         ("pokecen", "pokemon_center", "Centro Pokémon")]
SOUNDS = [("fld_20", "door_open"), ("fld_21", "door_close"), ("fld_22", "door_auto")]


def clear_x_cells(rows, cell):
    """Deja transparentes las casillas de `cell` px marcadas con la X roja (solo rojo y blanco)."""
    h, w = len(rows), len(rows[0])
    cleared = 0
    for cy in range(0, h, cell):
        for cx in range(0, w, cell):
            pix = [rows[y][x] for y in range(cy, min(cy + cell, h)) for x in range(cx, min(cx + cell, w))]
            opaque = [p[:3] for p in pix if p[3] > 0]
            if opaque and any(c == RED for c in opaque) and all(c in (RED, WHITE) for c in opaque):
                for y in range(cy, min(cy + cell, h)):
                    for x in range(cx, min(cx + cell, w)):
                        rows[y][x] = (0, 0, 0, 0)
                cleared += 1
    return cleared


def tilesets():
    out = os.path.join(BASE, "graphics", "tilesets", "unova")
    os.makedirs(out, exist_ok=True)
    for src, dst, cell in (("Outside.png", "outside.png", 8), ("pokecenter.png", "pokecenter.png", 16)):
        w, h, rows = read_png_rgba(os.path.join(PNGS, src))
        rows = [list(r) for r in rows]
        # Magenta opaco (si lo hubiera) también transparente.
        for r in rows:
            for x, p in enumerate(r):
                if p[:3] == (255, 0, 255):
                    r[x] = (0, 0, 0, 0)
        n = clear_x_cells(rows, cell)
        write_png_rgba(os.path.join(out, dst), w, h, rows)
        print("%-15s %dx%d, %d casillas vacías" % (dst, w, h, n))
    w, h, rows = read_png_rgba(os.path.join(PNGS, "doors_b.png"))
    write_png_rgba(os.path.join(out, "doors_b.png"), w, h, rows)
    print("doors_b.png     %dx%d" % (w, h))


def place_name():
    out = os.path.join(BASE, "graphics", "ui", "place_name")
    os.makedirs(out, exist_ok=True)
    _, _, bg = render_screen(os.path.join(PLACE, "002.nscr"), os.path.join(PLACE, "000.png"),
                             os.path.join(PLACE, "001.pal"))
    plate = [row[0:16] for row in bg[8:24]]
    write_png_rgba(os.path.join(out, "plate.png"), 16, 16, plate)
    icons = {13: "icon_city", 17: "icon_none", 21: "icon_bridge", 109: "icon_forest"}
    for i, num in enumerate(ROUTE_ICONS):
        icons[25 + 4 * i] = "icon_route_%d" % num
    for n, name in icons.items():
        w, h, rows = read_png_indexed(os.path.join(PLACE, "%03d.png" % n))
        pal = read_jasc(os.path.join(PLACE, "%03d.pal" % (n + 1)))
        img = [[(0, 0, 0, 0) if px % 16 == 0 else tuple(pal[px % len(pal)]) + (255,) for px in r] for r in rows]
        write_png_rgba(os.path.join(out, name + ".png"), w, h, img)
    print("Cartel:", len(icons), "escudos y la placa")


def music():
    out = os.path.join(BASE, "audio", "bgm", "field")
    data = os.path.join(BASE, "data", "music")
    os.makedirs(out, exist_ok=True)
    os.makedirs(data, exist_ok=True)
    for seq, name, title in MUSIC:
        loop = render_bgm(SND, seq, os.path.join(out, name + ".ogg"))
        with open(os.path.join(data, name + ".tres"), "w", encoding="utf-8") as f:
            f.write('[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]\n\n'
                    '[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]\n'
                    '[ext_resource type="AudioStream" path="res://audio/bgm/field/%s.ogg" id="2"]\n\n'
                    '[resource]\nscript = ExtResource("1")\nstream = ExtResource("2")\nloop_offset = %.4f\n'
                    'title = "%s (pokebw2 SEQ_BGM_%s)"\n' % (name, loop, title, seq.upper()))


def sounds():
    out = os.path.join(BASE, "audio", "sfx", "field")
    for seq, name in SOUNDS:
        render_se(SND, seq, os.path.join(out, name + ".ogg"))


if __name__ == "__main__":
    tilesets()
    place_name()
    sounds()
    music()
