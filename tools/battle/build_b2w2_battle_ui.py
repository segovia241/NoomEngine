#!/usr/bin/env python3
"""Interfaz de abajo del combate de Pokémon Black 2 / White 2 (pantalla táctil y caja de mensajes),
desde la descompilación pokebw2.

La pantalla táctil del combate (src/ov168/btlv_input.c, BtlvInput) son cuatro fondos de la DS de la
pantalla de abajo, todos del archivo 11 (res/graphics/btlv):

  BG4  botones (MOCHILA, HUIR, POKéMON, volver)   tiles 358 (0x166), mapa 361 (0x169), 512×512
  BG5  fondo de la Poké Ball, LUCHAR, las casillas  tiles 358, mapas 372 (0x174, mando y movimientos),
       de los movimientos, objetivos y sí/no       373 (0x175, objetivos en dobles), 375 (0x177, sí/no)
  BG6  textos (nombres, PP)                         paleta 13 de 360
  BG7  la Poké Ball que se abre (afín, 256 colores) no se usa aquí
  paleta de la pantalla: 360 (0x168, BTLV_INPUT_BG_PALETTE_FILE de Black 2)

El mando (BTLV_INPUT_SCREEN_COMMAND) es BG5 0x174 y BG4 0x169 en (0, 0); los movimientos, BG5 0x174
en (256, 192) y BG4 0x169 en (256, 0) (BtlvInput_CommandToMovesTask). Las casillas de los
movimientos usan las filas de paleta 9-12, que BtlvInput_DrawMoveTiles cambia por la del tipo
(MOVE_TYPE_TILE_PALETTES: 464-480; 463 sin movimiento). El cursor de teclas son cuatro esquinas
(OBJ 424, celdas 425, animación 426, paleta 421).

La caja de mensajes de la pantalla de arriba (src/ov167/btlv_scu.c, BtlvScu_Setup) es una ventana
de 30×4 piezas en BG1 (x 1, y 19) con el marco de BmpWin_MakeFrameScreen (tiles 356 = 0x164, paleta
357 = 0x165, fila 0), rellena con el color 12 y la letra en 1 con sombra 9
(GFL_TextRndUpdateColorIndexLUT(1, 9, 12)). Se mezcla con lo de detrás (BtlvScuWinFade: ev1 16,
ev2 7): la ventana + 7/16 del fondo.

Todo se guarda a ×1 de la DS (la escena decide la escala) en
_templates/project_base/graphics/ui/battle/touch/ y .../battle/message/:

  touch/luchar.png, luchar_texto.png    el botón grande (el hexágono de 0x174 con la placa «FIGHT!»
                                        de la versión americana; sin texto, para poner el nuestro)
  touch/mochila.png, pokemon.png, huir.png (+ _texto)  los botones de 0x169
  touch/volver.png                      el botón de volver (0x169, derecha)
  touch/movimiento_<tipo>.png           la casilla de un movimiento con la paleta de su tipo
                                        (movimiento_vacio.png: sin movimiento, paleta 463)
  touch/objetivo_rival.png, objetivo_propio.png   las casillas de objetivo de los dobles (0x175 con
                                        las paletas 481 y 482)
  touch/si_no.png                       el botón de sí / no (0x177)
  touch/cursor.png                      la esquina de arriba a la izquierda del cursor (las otras,
                                        volteadas), 16×16
  touch/fondo_barra.png                 una columna del fondo de la Poké Ball (1×102) para estirar a lo
                                        ancho de la barra de abajo
  touch/fondo_mando.png, fondo_movimientos.png   las pantallas enteras (256×192), de referencia
  touch/colores.json                    colores de los textos (paleta 13) y de cada tipo
  message/marco.png                     el marco de la caja de mensajes (3×3 piezas de 8, 24×24) ya
                                        mezclado como semitransparente (ver arriba); marco_x2.png, a ×2

Uso: python3 tools/battle/build_b2w2_battle_ui.py [ruta de pokebw2]
"""
import colorsys
import json
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build_b2w2_hud import read_jasc, read_png_indexed, write_png_rgba  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def _buscar_pokebw2():
    """../pokebw2 junto a NoomEngine (subiendo carpetas: desde un worktree también se encuentra)."""
    d = ROOT
    while os.path.dirname(d) != d:
        d = os.path.dirname(d)
        if os.path.isdir(os.path.join(d, "pokebw2", "res")):
            return os.path.join(d, "pokebw2")
    return os.path.join(os.path.dirname(ROOT), "pokebw2")


SRC = sys.argv[1] if len(sys.argv) > 1 else _buscar_pokebw2()
BTLV = os.path.join(SRC, "res", "graphics", "btlv")
OUT_TOUCH = os.path.join(ROOT, "_templates", "project_base", "graphics", "ui", "battle", "touch")
OUT_MSG = os.path.join(ROOT, "_templates", "project_base", "graphics", "ui", "battle", "message")

# Orden de los tipos de B2W2 (PokeType) -> nombre de Showdown en minúsculas, y su paleta de casilla
# (MOVE_TYPE_TILE_PALETTES de btlv_input.c).
TIPOS = ["normal", "fighting", "flying", "poison", "ground", "rock", "bug", "ghost", "steel", "fire",
         "water", "grass", "electric", "psychic", "ice", "dragon", "dark"]
PALETAS_TIPO = [464, 470, 473, 471, 472, 476, 475, 477, 479, 465, 466, 468, 467, 469, 478, 474, 480]
PALETA_VACIA = 463


# --------------------------------------------------------------------------- Lectura

def read_nscr(path):
    """Un mapa de BG (.nscr): (ancho, alto, entradas en orden de pantalla).

    Los mapas de texto de 512 de ancho van en bloques de 32×32 piezas (como en la VRAM): se
    reordenan para que la entrada (x, y) esté en y * ancho + x."""
    d = open(path, "rb").read()
    assert d[16:20] == b"NRCS", path
    w, h = struct.unpack("<HH", d[24:28])
    fmt = struct.unpack("<H", d[28:30])[0]
    size = struct.unpack("<I", d[32:36])[0]
    raw = struct.unpack("<%dH" % (size // 2), d[36:36 + size])
    tw, th = w // 8, h // 8
    if tw <= 32 or fmt != 0:
        return w, h, list(raw)
    out = [0] * (tw * th)
    bw = tw // 32
    for i, e in enumerate(raw):
        blk, j = divmod(i, 1024)
        bx, by = (blk % bw) * 32, (blk // bw) * 32
        out[(by + j // 32) * tw + bx + j % 32] = e
    return w, h, out


class Capa:
    """Un mapa de BG pintado: colores y fila de paleta de cada píxel (None = transparente)."""

    def __init__(self, nscr, tiles_png, pal, filas=None):
        w, h, ents = read_nscr(os.path.join(BTLV, "%d.nscr" % nscr))
        cw, ch, rows = read_png_indexed(os.path.join(BTLV, "%d.png" % tiles_png))
        cols = cw // 8
        self.w, self.h = w, h
        self.px = [[None] * w for _ in range(h)]
        self.fila = [[-1] * w for _ in range(h)]
        for i, e in enumerate(ents):
            tx, ty = i % (w // 8), i // (w // 8)
            t, hf, vf, p = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if filas is not None and p not in filas:
                continue
            sx, sy = (t % cols) * 8, (t // cols) * 8
            if sy >= ch:
                continue
            for y in range(8):
                for x in range(8):
                    v = rows[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)] & 15
                    if v == 0:
                        continue
                    r, g, b = pal[p * 16 + v]
                    self.px[ty * 8 + y][tx * 8 + x] = (r, g, b, 255)
                    self.fila[ty * 8 + y][tx * 8 + x] = p

    def recorte(self, x, y, w, h):
        return [[(p if p is not None else (0, 0, 0, 0)) for p in fila[x:x + w]] for fila in self.px[y:y + h]]


def encima(dst, src):
    for y in range(len(dst)):
        for x in range(len(dst[0])):
            if src[y][x][3]:
                dst[y][x] = src[y][x]


def caja(img):
    """Rectángulo (x, y, w, h) de lo que no es transparente."""
    xs = [x for fila in img for x, p in enumerate(fila) if p[3]]
    ys = [y for y, fila in enumerate(img) for p in fila if p[3]]
    return min(xs), min(ys), max(xs) - min(xs) + 1, max(ys) - min(ys) + 1


# Esquina de arriba a la izquierda de cada pieza recortada, en píxeles de su pantalla de la DS (para
# colocar los textos como BtlvInput: MOVE_NAME_POS, ppLabelPos, TARGET_NAME_POS...).
ORIGENES = {}


def recortar_caja(img, nombre=None, base=(0, 0)):
    x, y, w, h = caja(img)
    if nombre:
        ORIGENES[nombre] = [base[0] + x, base[1] + y, w, h]
    return [fila[x:x + w] for fila in img[y:y + h]]


def guardar(carpeta, nombre, img):
    os.makedirs(carpeta, exist_ok=True)
    write_png_rgba(os.path.join(carpeta, nombre), len(img[0]), len(img), img)


def borrar_texto(img, rect, fondo, textos):
    """Quita las letras de una placa: en rect (x, y, w, h), los colores de textos pasan a fondo."""
    x0, y0, w, h = rect
    out = [list(f) for f in img]
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            if tuple(out[y][x][:3]) in textos:
                out[y][x] = fondo
    return out


# Las letras de las placas de la versión americana («FIGHT!», «BAG», «RUN», «POKéMON»), medidas
# sobre los recortes: (x, y, ancho, alto) de las letras, color del fondo de la placa y colores de
# las letras (el vivo y su sombra). La tilde de POKéMON corta la línea de arriba de la placa: se
# repone (rehacer: (x, y, ancho, alto) que se pinta del color vivo).
PLACAS = {
    "luchar": {"letras": (33, 39, 61, 10), "fondo": (24, 24, 24), "colores": [(255, 32, 24), (148, 24, 24)]},
    "mochila": {"letras": (20, 17, 40, 12), "fondo": (32, 32, 32), "colores": [(255, 205, 41), (148, 115, 8)]},
    "huir": {"letras": (12, 20, 38, 10), "fondo": (32, 32, 32), "colores": [(32, 164, 255), (0, 90, 148)]},
    "pokemon": {"letras": (12, 16, 60, 11), "fondo": (32, 32, 32), "colores": [(115, 222, 49), (32, 115, 8)],
                "rehacer": (20, 15, 40, 1)},
}


def sin_letras(nombre, img):
    p = PLACAS[nombre]
    fondo = p["fondo"] + (255,)
    out = borrar_texto(img, p["letras"], fondo, {tuple(c) for c in p["colores"]})
    if "rehacer" in p:
        x0, y0, w, h = p["rehacer"]
        for y in range(y0, y0 + h):
            for x in range(x0, x0 + w):
                if tuple(out[y][x]) == fondo:
                    out[y][x] = tuple(p["colores"][0]) + (255,)
    return out


# --------------------------------------------------------------------------- Piezas

def hexagono_luchar(fondo):
    """El botón grande de LUCHAR: el hexágono del centro de 0x174 (su interior es transparente en
    el mapa y deja ver el color 0 de la paleta) con su borde blanco y la placa «FIGHT!»."""
    x0, y0, w, h = 64, 40, 128, 112
    img = fondo.recorte(x0, y0, w, h)
    # Relleno desde el centro por lo transparente del mapa (el interior) y la placa roja; el
    # cinturón negro de fuera sí está pintado y hace de pared. Luego, 2 píxeles de borde alrededor
    # (la línea blanca y su sombra).
    placa = {(24, 24, 24, 255), (255, 32, 24, 255), (148, 24, 24, 255)}
    dentro = [[False] * w for _ in range(h)]
    pila = [(w // 2, h // 2 + 30)]
    while pila:
        x, y = pila.pop()
        if not (0 <= x < w and 0 <= y < h) or dentro[y][x]:
            continue
        if fondo.px[y0 + y][x0 + x] is not None and img[y][x] not in placa:
            continue
        dentro[y][x] = True
        pila += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for _ in range(2):
        borde = [[dentro[y][x] or any(0 <= y + dy < h and 0 <= x + dx < w and dentro[y + dy][x + dx]
                                       for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)))
                  for x in range(w)] for y in range(h)]
        dentro = borde
    out = [[(0, 0, 0, 0)] * w for _ in range(h)]
    c0 = fondo_color0()
    for y in range(h):
        for x in range(w):
            if dentro[y][x]:
                out[y][x] = img[y][x] if img[y][x][3] else c0
    return recortar_caja(out, "luchar", (x0, y0))


_PAL = None


def paleta():
    global _PAL
    if _PAL is None:
        _PAL = read_jasc(os.path.join(BTLV, "360.pal"))
    return _PAL


def fondo_color0():
    r, g, b = paleta()[0]
    return (r, g, b, 255)


def con_fila(pal, fila, archivo):
    """La paleta con la fila cambiada por los 16 primeros colores de otro archivo .pal."""
    nueva = list(pal)
    otra = read_jasc(os.path.join(BTLV, "%d.pal" % archivo))[:16]
    nueva[fila * 16:fila * 16 + 16] = otra
    return nueva


def fila_hada(pal):
    """Hada no existe en B2W2 (tipo de la 6.ª generación): Nova la saca de la de Psíquico (469)
    llevando su tono al rosa de las insignias de Hada."""
    base = read_jasc(os.path.join(BTLV, "469.pal"))[:16]
    out = []
    for r, g, b in base:
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        if s > 0.15:
            h = 330 / 360
        rr, gg, bb = colorsys.hsv_to_rgb(h, s, v)
        out.append((round(rr * 255), round(gg * 255), round(bb * 255)))
    nueva = list(pal)
    nueva[9 * 16:9 * 16 + 16] = out
    return nueva


def casilla_movimiento(pal):
    """La casilla del primer movimiento (fila 9) en la pantalla de movimientos (0x174 en 256, 192)."""
    capa = Capa(372, 358, pal, filas={9})
    return recortar_caja(capa.recorte(256, 192 + 32, 128, 48), "movimiento", (0, 32))


def cursor():
    pal = read_jasc(os.path.join(BTLV, "421.pal"))
    w, h, rows = read_png_indexed(os.path.join(BTLV, "424.png"))
    out = [[(0, 0, 0, 0)] * 16 for _ in range(16)]
    # Celda 0 de 425: un OBJ de 16×16 (4 piezas seguidas, 1D) con la fila 4 de la paleta.
    for t in range(4):
        ox, oy = (t % 2) * 8, (t // 2) * 8
        for y in range(8):
            for x in range(8):
                v = rows[y][t * 8 + x] & 15
                if v:
                    r, g, b = pal[4 * 16 + v]
                    out[oy + y][ox + x] = (r, g, b, 255)
    return out


def marco_mensajes():
    """El marco de la caja de mensajes (BmpWin_MakeFrameScreen: piezas 0-7 de 356 alrededor) en 3×3
    piezas con el centro relleno del color 12. La DS lo mezcla sumando 7/16 de lo de detrás; aquí
    va como semitransparente (alfa 9/16, el color subido para que lo negro quede igual)."""
    pal = read_jasc(os.path.join(BTLV, "357.pal"))
    w, h, rows = read_png_indexed(os.path.join(BTLV, "356.png"))

    def pieza(t):
        return [[rows[y][t * 8 + x] & 15 for x in range(8)] for y in range(8)]

    rejilla = [[0, 1, 2], [3, None, 4], [5, 6, 7]]
    a = 9 / 16
    out = [[(0, 0, 0, 0)] * 24 for _ in range(24)]
    for gy in range(3):
        for gx in range(3):
            t = rejilla[gy][gx]
            for y in range(8):
                for x in range(8):
                    v = 12 if t is None else pieza(t)[y][x]
                    if v == 0:
                        continue
                    r, g, b = pal[v]
                    out[gy * 8 + y][gx * 8 + x] = (min(255, round(r / a)), min(255, round(g / a)),
                                                   min(255, round(b / a)), round(255 * a))
    return out, {"letra": pal[1], "sombra": pal[9], "fondo": pal[12]}


def main():
    pal = paleta()
    os.makedirs(OUT_TOUCH, exist_ok=True)
    os.makedirs(OUT_MSG, exist_ok=True)
    fondo = Capa(372, 358, pal)
    botones = Capa(361, 358, pal)
    # Pantallas enteras de referencia.
    for nombre, (fx, fy, bx, by) in (("fondo_mando.png", (0, 0, 0, 0)), ("fondo_movimientos.png", (256, 192, 256, 0))):
        img = [[fondo_color0()] * 256 for _ in range(192)]
        encima(img, fondo.recorte(fx, fy, 256, 192))
        encima(img, botones.recorte(bx, by, 256, 192))
        guardar(OUT_TOUCH, nombre, img)

    # LUCHAR: el hexágono con la placa roja.
    luchar = hexagono_luchar(fondo)
    guardar(OUT_TOUCH, "luchar_texto.png", luchar)
    guardar(OUT_TOUCH, "luchar.png", sin_letras("luchar", luchar))
    # La columna del fondo de la Poké Ball en el borde del recorte de LUCHAR (x 64), desde arriba del
    # hexágono y 102 filas (el alto de la barra de Nova): con LUCHAR arriba de la barra, el
    # cinturón negro de la Poké Ball sigue de lado a lado.
    lx, ly = ORIGENES["luchar"][:2]
    col = [[fondo.px[y][lx] or fondo_color0()] for y in range(ly, ly + 102)]
    guardar(OUT_TOUCH, "fondo_barra.png", col)
    # MOCHILA, HUIR y POKéMON (BG4 de 0x169, abajo del mando) y volver (abajo de los movimientos).
    for nombre, (x, y, w, h) in (("mochila", (0, 136, 96, 56)), ("huir", (88, 144, 80, 48)),
                                 ("pokemon", (168, 136, 88, 56)), ("volver", (256 + 168, 136, 88, 56))):
        img = recortar_caja(botones.recorte(x, y, w, h), nombre, (x % 256, y))
        if nombre == "volver":
            guardar(OUT_TOUCH, "volver.png", img)
            continue
        guardar(OUT_TOUCH, nombre + "_texto.png", img)
        guardar(OUT_TOUCH, nombre + ".png", sin_letras(nombre, img))
    textos = {k: {"letras": list(v["letras"]), "color": list(v["colores"][0]), "sombra": list(v["colores"][1])}
              for k, v in PLACAS.items()}
    # Casillas de movimiento: la del primer movimiento con la paleta de cada tipo en la fila 9.
    colores_tipo = {}
    for tipo, archivo in zip(TIPOS, PALETAS_TIPO):
        p = con_fila(pal, 9, archivo)
        guardar(OUT_TOUCH, "movimiento_%s.png" % tipo, casilla_movimiento(p))
        colores_tipo[tipo] = p[9 * 16 + 8]
    p = fila_hada(pal)
    guardar(OUT_TOUCH, "movimiento_fairy.png", casilla_movimiento(p))
    colores_tipo["fairy"] = p[9 * 16 + 8]
    guardar(OUT_TOUCH, "movimiento_vacio.png", casilla_movimiento(con_fila(pal, 9, PALETA_VACIA)))
    # Objetivos de los dobles (0x175, BtlvInput_DrawTargetPanels): arriba los rivales (filas 7-8,
    # paleta 481), abajo los propios (9-10, paleta 482).
    p = con_fila(con_fila(pal, 7, 481), 9, 482)
    obj = Capa(373, 358, p, filas={7, 9})
    guardar(OUT_TOUCH, "objetivo_rival.png", recortar_caja(obj.recorte(256, 192 + 32, 128, 56), "objetivo_rival", (0, 32)))
    guardar(OUT_TOUCH, "objetivo_propio.png", recortar_caja(obj.recorte(256, 192 + 88, 128, 48), "objetivo_propio", (0, 88)))
    # Sí / no (0x177): los dos botones anchos.
    sino = Capa(375, 358, pal, filas=set(range(2, 16)))
    guardar(OUT_TOUCH, "si_no.png", recortar_caja(sino.recorte(256, 192 + 32, 256, 48), "si_no", (0, 32)))
    guardar(OUT_TOUCH, "cursor.png", cursor())
    marco, colores_msg = marco_mensajes()
    guardar(OUT_MSG, "marco.png", marco)
    # A ×2 (las piezas de 16): la caja de mensajes va a ×2 como el resto de la pantalla de arriba.
    guardar(OUT_MSG, "marco_x2.png", [[p for p in fila for _ in range(2)] for fila in marco for _ in range(2)])
    # Colores de los textos de la pantalla táctil (paleta 13 de 360; BtlvInput_GetPPColor) y de la
    # caja de mensajes.
    fila13 = pal[13 * 16:13 * 16 + 16]
    info = {
        "nota": "Colores de B2W2 (RGB 0-255). texto: letra/sombra de PRINT_COLOR(1, 2); pp_*: "
                "BtlvInput_GetPPColor; mensajes: GFL_TextRndUpdateColorIndexLUT(1, 9, 12) de BtlvScu.",
        "texto": [fila13[1], fila13[2]], "pp_normal": [fila13[1], fila13[2]], "pp_medio": [fila13[3], fila13[4]],
        "pp_bajo": [fila13[5], fila13[6]], "pp_cero": [fila13[7], fila13[8]],
        "mensajes": colores_msg, "placas": textos, "tipos": colores_tipo, "origenes": ORIGENES,
    }
    json.dump(info, open(os.path.join(OUT_TOUCH, "colores.json"), "w"), indent=1)
    print("Interfaz de combate de B2W2:", sorted(os.listdir(OUT_TOUCH)), sorted(os.listdir(OUT_MSG)))


if __name__ == "__main__":
    main()
