#!/usr/bin/env python3
"""Ventana de habilidad del combate de Pokémon Black 2 / White 2 (pokebw2 src/ov167/btlv_scu.c,
BtlvScuAbilityWin): la franja que entra deslizándose con «Groudon's / Drought» al activarse una
habilidad.

Gráficos (archivo btlv, BtlvScu_Init): la hoja 0x1E3 (res/graphics/btlv/483.png, 144×64) tiene las
dos franjas de 18×4 tiles, la del jugador arriba y la del rival abajo, con la paleta 0x1E4 (484.pal)
en los bancos 1 y 2 (PaletteFade_LoadNCLREx(…, 0x1e4, …, 0x60, 0x10, 0x10)). Sus pantallas 0x1E5 y
0x1E6 las colocan en x 0, y 112 (jugador, BG2) y en x 120, y 48 (rival, BG3).
  graphics/ui/battle/ability/bar_player.png   144×32, el chevrón a la derecha
  graphics/ui/battle/ability/bar_foe.png      144×32, el chevrón a la izquierda

Sonidos (BtlvScuAbilityWin_RunShow), tocados desde sus secuencias con tools/rpg/nds_sequence.py:
  audio/sfx/battle/ability_slide.ogg   SEQ_SE_SHOOTER, al entrar la franja
  audio/sfx/battle/ability_flash.ogg   SEQ_SE_DECIDE6 (la secuencia de DECIDE2), al destellar

Uso: python3 tools/battle/build_ability_popup.py [ruta de pokebw2]
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "rpg"))
from build_b2w2_hud import write_png_rgba, read_jasc, read_png_indexed  # noqa: E402
from nds_sequence import render as render_sequence  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
GFX = os.path.join(BW2, "res", "graphics", "btlv")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")
OUT_GFX = os.path.join(BASE, "graphics", "ui", "battle", "ability")
OUT_SND = os.path.join(BASE, "audio", "sfx", "battle")


def main():
    os.makedirs(OUT_GFX, exist_ok=True)
    w, h, rows = read_png_indexed(os.path.join(GFX, "483.png"))
    pal = read_jasc(os.path.join(GFX, "484.pal"))
    for name, top, bank in (("bar_player", 0, 1), ("bar_foe", 32, 2)):
        img = [[(0, 0, 0, 0) if px % 16 == 0 else tuple(pal[bank * 16 + px % 16]) + (255,) for px in r]
               for r in rows[top:top + 32]]
        write_png_rgba(os.path.join(OUT_GFX, name + ".png"), w, 32, img)
    print("Ventana de habilidad:", sorted(os.listdir(OUT_GFX)))
    render_sequence(SND, "shooter", os.path.join(OUT_SND, "ability_slide.ogg"))
    render_sequence(SND, "decide6", os.path.join(OUT_SND, "ability_flash.ogg"))


if __name__ == "__main__":
    main()
