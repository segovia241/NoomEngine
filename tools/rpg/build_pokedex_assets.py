#!/usr/bin/env python3
"""Piezas gráficas de la Pokédex de Pokémon Black 2 / White 2 (pokebw2 res/graphics/pokedex_gra).

Pinta las pantallas de fondo de la DS (NSCR + hoja de tiles + paleta, con tools/rpg/nitro_screen.py)
tal como las carga el juego y recorta las piezas para montarlas en la escena de la Pokédex:

  grid_info/area/cry/forms.png  cuadrícula de fondo de cada página de la ficha (pantalla 42, hoja 11,
                                paleta 1, bancos 0/3/2/4 como sBottomPalettes de pokedex_detail_common.c)
  grid_dark.png                 cuadrícula oscura (pantalla 37, hoja 12, paleta 2)
  band_gray.png                 franja gris del sprite      (pokedex_info.c: pantalla 32, hoja 26, paleta 9)
  top_bar.png                   barra superior con rayas    (pantalla 41)
  card.png                      tarjeta blanca de datos     (pantalla 41)
  desc_band.png                 banda de la descripción     (pantalla 41)
  box_small.png, hex.png        recuadro pequeño y hexágono (pantalla 41)
  row_caught/seen/cursor.png    filas de la lista           (pokedex_list_main.c: pantallas 68-70, hoja 60, paleta 49)

Uso: python3 tools/rpg/build_pokedex_assets.py [ruta de pokebw2]
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from nitro_screen import render  # noqa: E402
from build_b2w2_hud import write_png_rgba  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
SRC = os.path.join(BW2, "res", "graphics", "pokedex_gra")
OUT = os.path.join(ROOT, "_templates", "project_base", "graphics", "ui", "pokedex")


def f(n, ext):
    return os.path.join(SRC, "%03d.%s" % (n, ext))


def crop(img, x0, y0, x1, y1):
    return [row[x0:x1] for row in img[y0:y1]]


def save(name, img):
    write_png_rgba(os.path.join(OUT, name), len(img[0]), len(img), img)


def main():
    os.makedirs(OUT, exist_ok=True)
    for page, bank in (("info", 0), ("area", 3), ("cry", 2), ("forms", 4)):
        _, _, img = render(f(42, "nscr"), f(11, "png"), f(1, "pal"), force_bank=bank)
        save("grid_%s.png" % page, crop(img, 0, 24, 16, 40))
    _, _, sub = render(f(37, "nscr"), f(12, "png"), f(2, "pal"), force_bank=1)
    save("grid_dark.png", crop(sub, 0, 0, 16, 16))
    _, _, back = render(f(32, "nscr"), f(26, "png"), f(9, "pal"))
    _, _, mid = render(f(41, "nscr"), f(26, "png"), f(9, "pal"))
    save("band_gray.png", crop(back, 0, 41, 16, 104))
    save("top_bar.png", crop(mid, 0, 0, 256, 24))
    save("card.png", crop(mid, 125, 33, 251, 135))
    save("desc_band.png", crop(mid, 0, 133, 256, 190))
    save("box_small.png", crop(mid, 99, 65, 141, 109))
    save("hex.png", crop(mid, 101, 30, 125, 52))
    for n, name in ((68, "row_caught"), (69, "row_seen"), (70, "row_cursor")):
        _, _, img = render(f(n, "nscr"), f(60, "png"), f(49, "pal"))
        save(name + ".png", img)
    print("Pokédex:", sorted(os.listdir(OUT)))


if __name__ == "__main__":
    main()
