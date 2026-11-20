#!/usr/bin/env python3
"""Gráficos, sonidos y filtro de palabras de la pantalla de escribir nombres de Pokémon Black 2 /
White 2 (pokebw2, overlay 280: src/ov280/name_input.c, name_input_graphic.c, name_input_data.c).

De dónde sale cada cosa (res/graphics/name_input_graphic = ARCID_NAME_INPUT_GRAPHIC) y cómo la
carga el juego (NameEntry_LoadBgGraphics, Keyboard_Init, NameEntryObjs_Init):

  01.png + 02.pal   hoja de tiles de los fondos (4 bits) y su paleta (16 bancos). El juego pone toda
                    la capa del teclado y la de las pestañas en el banco 1 (KeyHighlight_Set:
                    GFL_BGSysSetScrPaletteNo(..., 1)); la tecla del cursor parpadea entre los colores
                    del banco 1 y los del banco 2 (KeyHighlight_BlendColor) y la pestaña del teclado
                    que se ve usa una copia fija del banco 2 (bancos 3 y 4).
  00.nscr           fondo de la pantalla de abajo (BG0): la placa verde del icono y la rejilla.
  05.nscr           las 13×5 teclas de letras (BG1) de los teclados ABC, abc y símbolos.
  04.nscr           marco y fila de abajo de esos teclados (BG2): pestañas, BORRAR y OK.
  10.nscr           el teclado QWERTY (BG1, con BG2 apagada): teclas, Borrar, Enter, Shift, Espacio
                    y las pestañas.
  03.nscr           fondo de la pantalla de arriba (rejilla). No se usa (ver la disposición abajo).
  07.ncer/06.nanr   celdas y animaciones de los sprites, sobre 08.png + 09.pal:
                    name_bar/name_bar2 (secuencias 0 y 1): la raya de cada casilla del nombre, la
                    de la casilla actual late (celdas 3,2,1,0,1,2 durante 32,6,6,6,6,6 fotogramas);
                    cur_l/cur_r (3 y 4): las dos esquinas del cursor de tecla (celdas 5,6,7,6 y
                    8,9,10,9; 6,6,32,6 fotogramas); boxicon (2): el icono de caja.

Disposición: la DS tiene dos pantallas de 256×192; en B2W2 la de arriba solo enseña la pregunta y
la de abajo todo lo demás (icono, nombre, teclado). Los proyectos de Nova son de 640×360 (320×180
a ×2), así que se usa solo la de abajo, desplazada 32 píxeles a la derecha y 4 hacia arriba (sus 4
primeras filas son rejilla vacía y la fila de pestañas acaba en y=184) y la pregunta va en la
banda de arriba, encima de las casillas del nombre. Por eso el fondo se alarga a 320×180 y la
placa del icono pasa de 64 a 96 de ancho (sus tiles del centro son todos iguales).

Lo que sale en _templates/project_base/graphics/ui/name_input/ (PNG RGBA, el índice 0
transparente, a tamaño de la DS; la escena los dibuja a ×2):

  background.png                320×180, fondo ya alargado (00.nscr)
  keys_alpha.png / _lit.png     256×192, teclas de letras (05.nscr, banco 1 / banco 2)
  frame_alpha.png / _lit.png    256×192, marco y fila de abajo (04.nscr) con los textos de B2W2
                                (UPPER, lower, Others, qwerty, DELETE, OK)
  frame_alpha_blank*.png        lo mismo sin los textos, para escribirlos en el idioma del juego
  keys_qwerty.png / _lit.png    256×192, teclado QWERTY (10.nscr) con sus textos
  keys_qwerty_blank*.png        sin los textos
  name_bar.png                  64×8, las 4 celdas (16×8) de la raya de una casilla, en fila
  cursor_left.png / _right.png  96×32, los 3 fotogramas (32×32, origen en el centro) de cada esquina
  icon_box.png                  32×32, icono de caja (celda 4)

Sonidos (NAME_ENTRY_SOUNDS de name_input.c), de res/sound con tools/rpg/nds_sequence.py, en
audio/sfx/ui/ (select.ogg y decide.ogg ya los saca build_start_menu_assets.py: SEQ_SE_SELECT1 al
mover el cursor y SEQ_SE_DECIDE1 al escribir):
  name_input_delete.ogg   SEQ_SE_CANCEL3 (borrar una letra)
  name_input_switch.ogg   SEQ_SE_SYS_12 (cambiar de teclado)
  name_input_accept.ogg   SEQ_SE_DECIDE2 (aceptar el nombre)
  beep.ogg                SEQ_SE_BEEP (no se puede: nombre lleno, vacío, palabra prohibida...)

Filtro de palabras (res/name_input/profane_words.json, ARCID_PROF_WORD, que ProfWord_Check de
src/ov281/prof_word.c compara con el nombre entero, en mayúsculas):
  data/name_input/profane_words.txt   una palabra por línea, sus 7 listas (una por idioma)

Uso: python3 tools/rpg/build_name_input_assets.py [ruta de pokebw2] [--no-sound]
Necesita ffmpeg para los sonidos.
"""
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(os.path.dirname(HERE), "battle"))
from build_b2w2_hud import read_jasc, read_png_indexed, write_png_rgba  # noqa: E402
from nitro_screen import read_nscr  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(HERE))
ARGS = [a for a in sys.argv[1:] if not a.startswith("--")]
BW2 = ARGS[0] if ARGS else os.path.join(os.path.dirname(ROOT), "pokebw2")
GFX = os.path.join(BW2, "res", "graphics", "name_input_graphic")
SND = os.path.join(BW2, "res", "sound")
BASE = os.path.join(ROOT, "_templates", "project_base")
OUT = os.path.join(BASE, "graphics", "ui", "name_input")
OUT_SOUND = os.path.join(BASE, "audio", "sfx", "ui")
OUT_DATA = os.path.join(BASE, "data", "name_input")

# Tamaño de la pantalla del juego a tamaño nativo (640×360 a ×2) y desplazamiento de la pantalla de
# abajo de la DS dentro de ella (name_input_screen.gd: BOARD_OFFSET).
W, H = 320, 180
OX, OY = 32, -4

# Botones con texto: (x, y, ancho, alto) en píxeles de la DS. Los de 04.nscr salen de
# AlphaLayout_GetRect (pestañas en x = (n + 1) * 3 tiles, BORRAR en 15 y OK en 22, fila 20) y los de
# 10.nscr de QwertyLayout_GetRect (Borrar 25,8; Enter 24,12; Shift 3,16 y 23,16; Espacio 15,20).
TABS = [(24 + 24 * i, 160, 24, 24) for i in range(4)]
ALPHA_BUTTONS = TABS + [(120, 160, 56, 24), (176, 160, 56, 24)]
QWERTY_BUTTONS = TABS + [(200, 64, 32, 24), (192, 96, 40, 24), (24, 128, 32, 24), (184, 128, 32, 24),
                         (120, 160, 96, 24)]
# Índices de color de los textos de los botones (letra, sombreado y la flecha de Enter).
LABEL_INDICES = (1, 4, 8)


def gfx(name):
    return os.path.join(GFX, name)


# --- Fondos (NSCR) ---------------------------------------------------------------------------------


def index_map(nscr):
    """La pantalla como índices de color de 4 bits (sin banco): [fila][columna]. Las .nscr son de
    256×256 (BGRES_256x256); solo se ven las 192 filas de arriba, que son las que se devuelven."""
    w, h, entries = read_nscr(gfx(nscr))
    cw, _ch, rows = read_png_indexed(gfx("01.png"))
    cols = cw // 8
    out = [[0] * w for _ in range(h)]
    for ty in range(h // 8):
        for tx in range(w // 8):
            e = entries[ty * (w // 8) + tx]
            tile, hf, vf = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1
            sx, sy = (tile % cols) * 8, (tile // cols) * 8
            for y in range(8):
                for x in range(8):
                    out[ty * 8 + y][tx * 8 + x] = rows[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)] & 15
    return out[:192]


def colorize(idx, bank, opaque=False):
    pal = read_jasc(gfx("02.pal"))
    return [[(0, 0, 0, 0) if p == 0 and not opaque else tuple(pal[bank * 16 + p]) + (255,) for p in row]
            for row in idx]


def erase_labels(idx, buttons):
    """Quita el texto de cada botón: dentro del botón (sin su borde) los colores del texto pasan a ser
    el del relleno (el que más se repite en su interior)."""
    out = [row[:] for row in idx]
    for x0, y0, w, h in buttons:
        counts = {}
        for y in range(y0 + 4, y0 + h - 4):
            for x in range(x0 + 2, x0 + w - 2):
                counts[idx[y][x]] = counts.get(idx[y][x], 0) + 1
        fill = max((c, p) for p, c in counts.items() if p not in LABEL_INDICES)[1]
        for y in range(y0 + 3, y0 + h - 3):
            for x in range(x0 + 2, x0 + w - 2):
                if idx[y][x] in LABEL_INDICES:
                    out[y][x] = fill
    return out


def save(name, img):
    write_png_rgba(os.path.join(OUT, name), len(img[0]), len(img), img)


def background():
    """00.nscr alargado a 320×180: la pantalla de abajo en (OX, OY); a su izquierda la placa del
    icono sigue (sus tiles del centro son iguales) y a la derecha la rejilla (todos sus tiles de
    una fila son iguales)."""
    src = colorize(index_map("00.nscr"), 0, opaque=True)
    out = []
    for y in range(H):
        sy = y - OY
        row = []
        for x in range(W):
            if x < 8:
                sx = x                       # borde izquierdo de la placa
            elif x < OX + 8:
                sx = 8 + (x % 8)             # centro de la placa, alargado
            elif x - OX < 256:
                sx = x - OX
            else:
                sx = 248 + (x % 8)           # la rejilla sigue a la derecha
            row.append(src[sy][sx])
        out.append(row)
    save("background.png", out)


def keyboards():
    keys = index_map("05.nscr")
    save("keys_alpha.png", colorize(keys, 1))
    save("keys_alpha_lit.png", colorize(keys, 2))
    for nscr, name, buttons in (("04.nscr", "frame_alpha", ALPHA_BUTTONS), ("10.nscr", "keys_qwerty", QWERTY_BUTTONS)):
        idx = index_map(nscr)
        save(name + ".png", colorize(idx, 1))
        save(name + "_lit.png", colorize(idx, 2))
        blank = erase_labels(idx, buttons)
        save(name + "_blank.png", colorize(blank, 1))
        save(name + "_blank_lit.png", colorize(blank, 2))


# --- Sprites (NCER + NANR) -------------------------------------------------------------------------


def nitro_reader():
    """read_file de tools/data/nitro_cells.py de pokebw2 (solo lectura)."""
    if BW2 not in sys.path:
        sys.path.insert(0, BW2)
    from pathlib import Path
    from tools.data.nitro_cells import read_file  # noqa: E402
    return lambda name: read_file(Path(gfx(name)))


def draw_cell(cell, canvas_w, canvas_h, origin):
    """Pinta una celda (sus OAM, en mapeo 1D de 128K: el carácter N empieza en el tile 4N de 08.png,
    hoja de 4 tiles de ancho) en un lienzo, con su origen en `origin`."""
    sw, _sh, rows = read_png_indexed(gfx("08.png"))
    pal = read_jasc(gfx("09.pal"))
    sheet_cols = sw // 8
    img = [[(0, 0, 0, 0)] * canvas_w for _ in range(canvas_h)]
    for oam in cell["oams"]:
        tw, th = oam["width"] // 8, oam["height"] // 8
        first = oam["character"] * 4
        bank = oam.get("palette", 0)
        for t in range(tw * th):
            tile = first + t
            sx, sy = (tile % sheet_cols) * 8, (tile // sheet_cols) * 8
            ox, oy = (t % tw) * 8, (t // tw) * 8
            for y in range(8):
                for x in range(8):
                    p = rows[sy + y][sx + x] & 15
                    if p == 0:
                        continue
                    dx, dy = ox + x, oy + y
                    if oam.get("flip_h"):
                        dx = oam["width"] - 1 - dx
                    if oam.get("flip_v"):
                        dy = oam["height"] - 1 - dy
                    px, py = origin[0] + oam["x"] + dx, origin[1] + oam["y"] + dy
                    if 0 <= px < canvas_w and 0 <= py < canvas_h:
                        img[py][px] = tuple(pal[bank * 16 + p]) + (255,)
    return img


def strip(frames):
    """Fotogramas del mismo tamaño en fila."""
    return [sum((f[y] for f in frames), []) for y in range(len(frames[0]))]


def sprites():
    read = nitro_reader()
    cells = read("07.ncer")["cells"]
    # name_bar: celdas 0-3 de 16×8 (su origen es la esquina de abajo a la izquierda: OAM en y = -8).
    save("name_bar.png", strip([draw_cell(cells[i], 16, 8, (0, 8)) for i in range(4)]))
    # cur_l (celdas 5, 6, 7) y cur_r (8, 9, 10), en lienzos de 32×32 con el origen en el centro.
    save("cursor_left.png", strip([draw_cell(cells[i], 32, 32, (16, 16)) for i in (5, 6, 7)]))
    save("cursor_right.png", strip([draw_cell(cells[i], 32, 32, (16, 16)) for i in (8, 9, 10)]))
    save("icon_box.png", draw_cell(cells[4], 32, 32, (16, 16)))


# --- Sonidos -------------------------------------------------------------------------------------


def beep(out):
    """SEQ_SE_BEEP no usa una muestra sino el generador de onda cuadrada (PSG) de la DS
    (banks/se/wb_beep: instrumento "psg", duty 3 = 50 %), que nds_sequence.py no toca. Se sintetiza
    su secuencia (sequences/se/beep/sequence.s, tempo 120, 48 pasos por negra): C2 5 pasos, con
    pitch_bend 64 (bend_range 2: +1 semitono) del paso 1 al 6, 3 de silencio y C#2 20 pasos, a
    volumen 50/127. Las notas, a la afinación normal (C4 = 261,63 Hz): aproximado."""
    import subprocess
    import tempfile
    import wave
    rate, tick = 32768, 60.0 / (120 * 48)
    freq = lambda semis: 261.63 * 2 ** (semis / 12.0)   # noqa: E731
    segments = [(1 * tick, freq(-24)), (4 * tick, freq(-23)), (3 * tick, None), (20 * tick, freq(-23))]
    samples = []
    phase = 0.0
    for dur, f in segments:
        n = int(dur * rate)
        for i in range(n):
            if f is None:
                samples.append(0.0)
                continue
            phase = (phase + f / rate) % 1.0
            env = min(1.0, (n - i) / (0.01 * rate))     # suelta corta al final de la nota
            samples.append((1.0 if phase < 0.5 else -1.0) * env * 0.45 * 50 / 127)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "beep.wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(rate)
            w.writeframes(b"".join(struct.pack("<h", int(s * 32767)) for s in samples))
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "6", out],
                       check=True)


def sounds():
    from nds_sequence import render as render_sequence  # noqa: E402
    os.makedirs(OUT_SOUND, exist_ok=True)
    for seq, name in (("cancel3", "name_input_delete"), ("sys_12", "name_input_switch"),
                      ("decide2", "name_input_accept")):
        render_sequence(SND, seq, os.path.join(OUT_SOUND, name + ".ogg"))
    beep(os.path.join(OUT_SOUND, "beep.ogg"))


# --- Filtro de palabras ----------------------------------------------------------------------------


def profane_words():
    import json
    data = json.load(open(os.path.join(BW2, "res", "name_input", "profane_words.json"), encoding="utf-8"))
    os.makedirs(OUT_DATA, exist_ok=True)
    lines = ["# Palabras que no se aceptan como nombre (B2W2: res/name_input/profane_words.json, ProfWord_Check).",
             "# Se comparan con el nombre entero en mayúsculas. Una por línea; # empieza un comentario.",
             "# Generado por tools/rpg/build_name_input_assets.py."]
    seen = set()
    for i, lst in enumerate(data["lists"]):
        lines.append("# lista %d" % (i + 1))
        for w in lst["words"]:
            if w and w not in seen:
                seen.add(w)
                lines.append(w)
    with open(os.path.join(OUT_DATA, "profane_words.txt"), "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
    print("Palabras prohibidas:", len(seen))


def main():
    os.makedirs(OUT, exist_ok=True)
    background()
    keyboards()
    sprites()
    profane_words()
    if "--no-sound" not in sys.argv:
        sounds()
    print("Pantalla de nombres:", sorted(os.listdir(OUT)))


if __name__ == "__main__":
    main()
