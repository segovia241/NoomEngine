#!/usr/bin/env python3
"""Gráficos y sonidos del menú de inicio y de las opciones de Pokémon Black 2 / White 2 (pokebw2).

Pinta las pantallas de fondo de la DS (NSCR + hoja de tiles + paleta, con tools/rpg/nitro_screen.py)
tal como las carga el juego, a tamaño nativo (las escenas las escalan ×2):

Menú de inicio (res/graphics/startmenu, src/ov162/startmenu.c, StartMenu_LoadBGGraphics):
  background_b2.png    fondo con la Poké Ball (pantalla 2, hoja 3, paleta 4 banco 0), ampliado a
                       320×180: se recorta arriba y abajo y las líneas siguen hacia la derecha
  background_w2.png    el mismo en White 2 (banco 4, GFL_BGSysSetScrPaletteNo(3, …, 4))
  item.png             marco de una opción (pantalla 7): normal (ITEM_PALETTE_NORMAL, banco 1),
  item_cursor.png      con el cursor (ITEM_PALETTE_SELECTED, banco 2)
  item_blink.png       y el parpadeo al elegirla (ITEM_PALETTE_BLINK, banco 3)
  continue*.png        lo mismo para el panel grande de CONTINUAR (pantalla 6)
  new.png              marca de las opciones nuevas (sprite 10, paleta 11: OBJ_RES_NEW)

Opciones (res/graphics/config_panel, src/ov140/config_panel.c, ConfigPanelBg_Init):
  title_bar.png        barra del título (pantalla 14, hoja 13, paleta 1), ampliada a 320
  row.png              fila de una opción: nombre a la izquierda y valor a la derecha (pantalla 2,
                       hoja 0); row_cursor.png con el borde en el color al que late el cursor
                       (ConfigPanelBg_Main: colores 11 y 12 de la paleta)
  grid.png             tesela de la rejilla de cruces de la pantalla de abajo (pantalla 9, hoja 7,
                       paleta 8)

Sonidos (src/ov162/startmenu.c y config_panel.c: GFL_SndSEPlay), de res/sound: cada secuencia
(sequences/se/<nombre>/sequence.s, tempo 300, 48 pasos por negra) se toca con su muestra
(wave_archives/se/wb_<nombre>/000.wav, grabada en C4) a la nota, fuerza y duración de cada nota:
  select.ogg   SEQ_SE_SELECT1 (mover el cursor)
  decide.ogg   SEQ_SE_DECIDE1 (elegir)
  cancel.ogg   SEQ_SE_CANCEL1 (volver)
Necesita ffmpeg.

Uso: python3 tools/rpg/build_start_menu_assets.py [ruta de pokebw2]
"""
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from nitro_screen import render  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc, read_png_indexed  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
BW2 = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(ROOT), "pokebw2")
GFX = os.path.join(BW2, "res", "graphics")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")
OUT_MENU = os.path.join(BASE, "graphics", "ui", "start_menu")
OUT_OPTIONS = os.path.join(BASE, "graphics", "ui", "options")
OUT_SOUND = os.path.join(BASE, "audio", "sfx", "ui")

# Tamaño de la pantalla del juego a tamaño nativo (640×360 a ×2).
W, H = 320, 180


def path(folder, name):
    return os.path.join(GFX, folder, name)


def save(folder, name, img):
    write_png_rgba(os.path.join(folder, name), len(img[0]), len(img), img)


def crop(img, x0, y0, x1, y1):
    return [row[x0:x1] for row in img[y0:y1]]


def widen(img, width, tile=8):
    """Alarga una imagen hacia la derecha repitiendo su última columna de tiles."""
    w = len(img[0])
    last = [row[w - tile:] for row in img]
    out = []
    for y, row in enumerate(img):
        extra = [last[y][x % tile] for x in range(width - w)]
        out.append(row + extra)
    return out


def recolor(img, pairs):
    """Cambia unos colores RGBA por otros."""
    m = {a: b for a, b in pairs}
    return [[m.get(px, px) for px in row] for row in img]


def start_menu():
    os.makedirs(OUT_MENU, exist_ok=True)
    sm = lambda n: path("startmenu", n)
    for name, bank in (("background_b2", 0), ("background_w2", 4)):
        _, _, img = render(sm("02.nscr"), sm("03.png"), sm("04.pal"), force_bank=bank, opaque_index0=True)
        img = crop(img, 0, (192 - H) // 2, 256, (192 - H) // 2 + H)
        save(OUT_MENU, name + ".png", widen(img, W))
    for screen, name in (("07", "item"), ("06", "continue")):
        for bank, suffix in ((1, ""), (2, "_cursor"), (3, "_blink")):
            _, _, img = render(sm(screen + ".nscr"), sm("03.png"), sm("04.pal"), force_bank=bank)
            save(OUT_MENU, name + suffix + ".png", img)
    _, _, px = read_png_indexed(sm("10.png"))
    pal = read_jasc(sm("11.pal"))
    save(OUT_MENU, "new.png", [[(0, 0, 0, 0) if p % 16 == 0 else tuple(pal[p % len(pal)]) + (255,) for p in row] for row in px])
    print("Menú de inicio:", sorted(os.listdir(OUT_MENU)))


def options():
    os.makedirs(OUT_OPTIONS, exist_ok=True)
    cp = lambda n: path("config_panel", n)
    _, _, bar = render(cp("14.nscr"), cp("13.png"), cp("01.pal"), opaque_index0=True)
    save(OUT_OPTIONS, "title_bar.png", widen(crop(bar, 0, 0, 256, 24), W))
    _, _, rows = render(cp("02.nscr"), cp("00.png"), cp("01.pal"))
    row = crop(rows, 0, 16, 256, 40)
    save(OUT_OPTIONS, "row.png", row)
    pal = [tuple(c) + (255,) for c in read_jasc(cp("01.pal"))]
    save(OUT_OPTIONS, "row_cursor.png", recolor(row, [(pal[11], pal[12])]))
    _, _, sub = render(cp("09.nscr"), cp("07.png"), cp("08.pal"), opaque_index0=True)
    save(OUT_OPTIONS, "grid.png", crop(sub, 0, 0, 32, 32))
    print("Opciones:", sorted(os.listdir(OUT_OPTIONS)))


# --- Sonidos -----------------------------------------------------------------------------------

NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
TICK = 60.0 / (300 * 48)   # tempo 300, 48 pasos por negra
RELEASE = 0.04             # cola tras soltar la nota (release 100)


def semitones_from_c4(note):
    m = re.fullmatch(r"([A-G])(s|#)?(-?\d)", note)
    n = NOTES[m.group(1)] + (1 if m.group(2) else 0)
    return n + (int(m.group(3)) - 4) * 12


def read_sequence(name):
    """Notas (segundo de inicio, semitonos desde C4, fuerza 0..1, duración) de la primera pista."""
    notes, t = [], 0
    for line in open(os.path.join(SND, "sequences", "se", name, "sequence.s"), encoding="utf-8"):
        parts = line.strip().replace(",", " ").split()
        if not parts:
            continue
        if parts[0] == "note":
            notes.append((t * TICK, semitones_from_c4(parts[1]), int(parts[2]) / 127.0, int(parts[3]) * TICK))
        elif parts[0] == "rest":
            t += int(parts[1])
        elif parts[0] == "end":
            break
    seq = json.load(open(os.path.join(SND, "sequences", "se", name, "data.json"), encoding="utf-8"))
    return notes, seq.get("volume", 127) / 127.0


def sample_rate(src):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "a:0", "-show_entries", "stream=sample_rate",
                          "-of", "csv=p=0", src], capture_output=True, text=True, check=True).stdout
    return int(out.strip())


def render_sequence(name, out):
    notes, volume = read_sequence(name)
    src = os.path.join(SND, "wave_archives", "se", "wb_" + name, "000.wav")
    sr = sample_rate(src)
    parts, labels = [], []
    for i, (start, semis, vel, dur) in enumerate(notes):
        gain = volume * vel * vel   # la fuerza de la DS va en decibelios: más o menos al cuadrado
        ms = int(start * 1000)
        parts.append("[0:a]asetrate=%d,aresample=44100,atrim=0:%.4f,afade=t=out:st=%.4f:d=%.4f,volume=%.3f,"
                     "adelay=%d|%d[n%d]" % (int(sr * 2 ** (semis / 12.0)), dur + RELEASE, dur, RELEASE, gain, ms, ms, i))
        labels.append("[n%d]" % i)
    filt = ";".join(parts) + ";%samix=inputs=%d:normalize=0[o]" % ("".join(labels), len(labels))
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", src, "-filter_complex", filt, "-map", "[o]",
                    "-c:a", "libvorbis", "-q:a", "6", out], check=True)
    print("%-11s <- SEQ_SE_%s (%d notas)" % (os.path.basename(out), name.upper(), len(notes)))


def sounds():
    os.makedirs(OUT_SOUND, exist_ok=True)
    for seq, name in (("select1", "select"), ("decide1", "decide"), ("cancel1", "cancel")):
        render_sequence(seq, os.path.join(OUT_SOUND, name + ".ogg"))


def main():
    start_menu()
    options()
    sounds()


if __name__ == "__main__":
    main()
