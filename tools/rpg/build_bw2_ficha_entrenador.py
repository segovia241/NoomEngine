#!/usr/bin/env python3
"""La ficha de entrenador de Black 2 / White 2 (pokebw2 src/ov186/trainer_card.c, trcard_bmp.c y
badge_view.c; res/graphics/trainer_card_gra) -> plantilla, para TrainerCardScreen.

A `graphics/ui/ficha_entrenador/`:

  anverso.png        el anverso de la ficha de la versión Black 2 (TrainerCard_GetFrontScreenFile: 48.nscr
                     con 33.png y la paleta 08, sTrainerCardPalettes[0][1]), 256×192. La sub-pantalla es de
                     256 colores (BG de modo extendido), así que se monta con índices de 8 bits. El magenta
                     (colores 12-15 del banco 0) no se ve en el juego: se deja transparente
  reverso.png        el reverso (TrainerCard_LoadBackScreen: 43.nscr con 33.png, paleta 08); en B2W2 lleva la
                     firma en el recuadro de abajo; aquí van ahí las medallas
  fondo.png          la cuadrícula que se desplaza detrás de la ficha (47.nscr con 35.png, BG 3 y 5)
  entrenador_chico.png / entrenador_chica.png  el dibujo del jugador del anverso (36.png con 50/51.nscr,
                     TrainerCard_DrawTrainer: las casillas 21-30 × 2-12, 80×88)
  caja.png           el fondo de la caja de medallas de B2W2 (badge_view.c: 40.nscr con 29.png y 41.nscr con
                     30.png, paleta 03), 256×192
  medallas/<n>.png   las ocho medallas de Teselia (1 Básica ... 8 Ola). En B2W2 la caja de medallas las
                     enseña como modelos 3D (trainer_card_gra 56-63); como iconos planos se usan las texturas
                     de las mismas medallas de la escena de recibir la medalla (res/demo/fld3d_ci_resources/207:
                     badge_01a ... badge_05a, badge_06.2, badge_07.2 y badge_08.2)

Y la fanfarria de la medalla (SEQ_ME_BADGE, aspertia_city_gym.s: MEPlay tras TrainerCardAddBadge) en
`audio/me/badge.ogg`, y los sonidos de girar la ficha (SEQ_SE_SW_CARD_06) y de cerrarla (SW_CARD_04) en
`audio/sfx/ui/ficha_girar.ogg` y `ficha_cerrar.ogg` (tools/rpg/nds_sseq.py; necesita ffmpeg).

Uso: python3 tools/rpg/build_bw2_ficha_entrenador.py [ruta de pokebw2]
"""
import os
import shutil
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "tools", "extract"))
from extract_bw2 import default_pokebw2  # noqa: E402

args = [a for a in sys.argv[1:] if not a.startswith("--")]
BW2 = args[0] if args else default_pokebw2()
sys.path.insert(0, BW2)
sys.path.insert(0, os.path.join(ROOT, "tools", "rpg"))
sys.path.insert(0, os.path.join(ROOT, "tools", "battle"))
from build_bw2_equipo import pantalla  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc, read_png_indexed  # noqa: E402
from nitro_screen import read_nscr  # noqa: E402
from nds_sseq import render  # noqa: E402

G = os.path.join(BW2, "res", "graphics", "trainer_card_gra")
CI = os.path.join(BW2, "res", "demo", "fld3d_ci_resources", "207")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")
DESTINO = os.path.join(BASE, "graphics", "ui", "ficha_entrenador")
MAGENTA = (255, 0, 255)
# Medalla (BADGE_* de B2W2, 0-7) -> textura de la escena de la medalla.
# Fanfarria y sonidos de la ficha (TrainerCard_KeyInput / _FlipSeq).
SONIDOS = [("me", "badge", "audio/me/badge.ogg"),
           ("se", "sw_card_06", "audio/sfx/ui/ficha_girar.ogg"),
           ("se", "sw_card_04", "audio/sfx/ui/ficha_cerrar.ogg")]
MEDALLAS = ["badge_01a", "badge_02a", "badge_03a", "badge_04a", "badge_05a", "badge_06.2", "badge_07.2", "badge_08.2"]


def pantalla8(scr, chars, pal):
    """Una pantalla de BG de 256 colores (índices de 8 bits): el índice 0 es transparente."""
    w, h, entradas = read_nscr(os.path.join(G, "%d.nscr" % scr))
    cw, _ch, filas = read_png_indexed(os.path.join(G, "%d.png" % chars))
    paleta = read_jasc(os.path.join(G, pal + ".pal"))
    cols = cw // 8
    img = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for ty in range(h // 8):
        for tx in range(w // 8):
            e = entradas[ty * (w // 8) + tx]
            pieza, hf, vf = e & 0x3FF, e & 0x400, e & 0x800
            px, py = (pieza % cols) * 8, (pieza // cols) * 8
            for y in range(8):
                for x in range(8):
                    sx = 7 - x if hf else x
                    sy = 7 - y if vf else y
                    if py + sy >= len(filas):
                        continue
                    i = filas[py + sy][px + sx]
                    if i == 0:
                        continue
                    c = paleta[i]
                    if tuple(c[:3]) == MAGENTA:
                        continue
                    img[ty * 8 + y][tx * 8 + x] = (c[0], c[1], c[2], 255)
    return img


def recorte(img, x, y, w, h):
    return [fila[x:x + w] for fila in img[y:y + h]]


def encima(abajo, arriba):
    return [[a if a[3] else b for a, b in zip(fa, fb)] for fa, fb in zip(arriba, abajo)]


def guardar(nombre, img):
    ruta = os.path.join(DESTINO, nombre)
    os.makedirs(os.path.dirname(ruta), exist_ok=True)
    write_png_rgba(ruta, len(img[0]), len(img), img)
    print(os.path.relpath(ruta, ROOT))


def main():
    if not os.path.isdir(G):
        raise SystemExit("no encuentro %s" % G)
    guardar("anverso.png", recorte(pantalla8(48, 33, "08"), 0, 0, 256, 192))
    guardar("reverso.png", recorte(pantalla8(43, 33, "08"), 0, 0, 256, 192))
    guardar("fondo.png", pantalla8(47, 35, "08"))
    guardar("entrenador_chico.png", recorte(pantalla8(50, 36, "08"), 21 * 8, 2 * 8, 80, 88))
    guardar("entrenador_chica.png", recorte(pantalla8(51, 36, "08"), 21 * 8, 2 * 8, 80, 88))
    pal = read_jasc(os.path.join(G, "03.pal"))
    caja = encima(pantalla(os.path.join(G, "40.nscr"), os.path.join(G, "29.png"), pal),
                  pantalla(os.path.join(G, "41.nscr"), os.path.join(G, "30.png"), pal))
    guardar("caja.png", recorte(caja, 0, 0, 256, 192))
    os.makedirs(os.path.join(DESTINO, "medallas"), exist_ok=True)
    for n, nombre in enumerate(MEDALLAS, 1):
        shutil.copyfile(os.path.join(CI, nombre + ".png"), os.path.join(DESTINO, "medallas", "%d.png" % n))
    print("medallas: %d" % len(MEDALLAS))
    for grupo, nombre, salida in SONIDOS:
        ruta = os.path.join(BASE, salida)
        os.makedirs(os.path.dirname(ruta), exist_ok=True)
        render(SND, nombre, ruta, grupo, one_shot=True)
        print(salida, os.path.getsize(ruta), "bytes")


if __name__ == "__main__":
    main()
