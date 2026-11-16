#!/usr/bin/env python3
"""Iconos del menú de combate (LUCHAR, MOCHILA, POKéMON, HUIR) en pixel art de 16×16, e insignias
de tipo de Essentials, para la plantilla de proyecto.

  graphics/ui/battle/icons/fight.png, bag.png, pokemon.png, run.png   blancos con borde oscuro
  graphics/ui/battle/types_ico.png   insignias de tipo de Essentials (Graphics/UI/Battle/types_ico.png):
                                     19 de 32×13, una debajo de otra, en el orden de IconPosition
                                     de PBS/types.txt (Normal, Lucha, Volador, Veneno, Tierra, Roca,
                                     Bicho, Fantasma, Acero, ???, Fuego, Agua, Planta, Eléctrico,
                                     Psíquico, Hielo, Dragón, Siniestro, Hada)

Uso: python3 tools/battle/build_battle_ui_icons.py [ruta de Essentials]
"""
import os
import shutil
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_b2w2_hud import write_png_rgba  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "LA BASE DE SKY")
OUT = os.path.join(ROOT, "_templates", "project_base", "graphics", "ui", "battle")

# '#' blanco, 'o' borde, '.' transparente
ICONS = {
    "fight": [
        "..........oo....",
        ".........o##o...",
        "........o##o....",
        ".......o##o.....",
        "......o##o..oo..",
        ".....o##o..o##o.",
        "....o##o..o##o..",
        "...o##o..o##o...",
        "..o##o..o##o....",
        ".o##o..o##o.....",
        "o##o..o##o......",
        ".oo..o##o.......",
        "....o##o........",
        "...o##o.........",
        "....oo..........",
        "................",
    ],
    "bag": [
        "................",
        ".....oooooo.....",
        "....o######o....",
        "....o#oooo#o....",
        "..oooooooooooo..",
        ".o############o.",
        ".o############o.",
        ".o##oooooooo##o.",
        ".o##o######o##o.",
        ".o##oooooooo##o.",
        ".o############o.",
        ".o############o.",
        ".o############o.",
        "..oooooooooooo..",
        "................",
        "................",
    ],
    "pokemon": [
        "................",
        ".....oooooo.....",
        "...oo######oo...",
        "..o##########o..",
        ".o############o.",
        ".o#####oo#####o.",
        "o#####o##o#####o",
        "ooooooo##ooooooo",
        "o.....o##o.....o",
        ".o.....oo.....o.",
        ".o............o.",
        "..o..........o..",
        "...oo......oo...",
        ".....oooooo.....",
        "................",
        "................",
    ],
    "run": [
        "..........oo....",
        ".........o##o...",
        ".........o##o...",
        "......ooo.oo....",
        ".....o###oo.....",
        "....o#o###o.oo..",
        "...o#o.o###o##o.",
        "....o..o###ooo..",
        "......o###o.....",
        ".....o#oo##o....",
        "....o#o..o##oo..",
        "...o#o....o###o.",
        "oo#o#o.....ooo..",
        "o##oo...........",
        ".oo.............",
        "................",
    ],
}


def main():
    os.makedirs(os.path.join(OUT, "icons"), exist_ok=True)
    for name, rows in ICONS.items():
        px = [[(255, 255, 255, 255) if c == "#" else ((20, 28, 44, 255) if c == "o" else (0, 0, 0, 0))
               for c in row] for row in rows]
        write_png_rgba(os.path.join(OUT, "icons", name + ".png"), 16, 16, px)
    shutil.copyfile(os.path.join(SRC, "Graphics", "UI", "Battle", "types_ico.png"), os.path.join(OUT, "types_ico.png"))
    print("iconos:", sorted(os.listdir(os.path.join(OUT, "icons"))), "+ types_ico.png")


if __name__ == "__main__":
    main()
