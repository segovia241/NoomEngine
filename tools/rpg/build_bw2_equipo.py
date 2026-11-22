#!/usr/bin/env python3
"""Gráficos de la lista del equipo de B2W2 (overlay 165: pokelist.c, plist_sys.c, plist_plate.c) para la
plantilla (PartyScreen, PartyPlate), de pokebw2 (solo lectura):

  graphics/ui/equipo/
    fondo.png                    el fondo (BG3: plist 20.nscr con 15.png y 06.pal), 256×256, se repite
    placa_<estado>.png           la placa de un Pokémon (BG2: plist 18.nscr con 12.png y 06.pal), 128×48,
    placa_lider_<estado>.png     la del primero (con la pestaña), en cada paleta de estado
                                 (POKELIST_PLATE_PALETTE_*, plist_plate.c PokeListPlate_SetPalette):
                                   normal 3, debilitado 4, marcado 5 (el que se va a cambiar),
                                   seleccionado 6, seleccionado_debilitado 7, marcado_seleccionado 8
    placa_<estado>_brillo.png    en los tres seleccionados, los dos extremos del brillo del borde
    placa_<estado>_apagado.png   (PokeList_Update: los colores 2-4 de las paletas 6-8 van de
                                 0x7ff4/0x7fff/0x7be9 a 0x4a0a/0x5ef7/0x4140 con un seno de 64 pasos)
    placa_vacia.png              el hueco sin Pokémon (18.nscr en 0,19)
    barra.png                    la barra de abajo (app_menu_common 029.nscr, filas 21-23, con 028.png y
                                 027.pal: AppMenuCommon_LoadBarScreen), 256×24
    boton_volver.png             botones de la barra (app_menu_common 020.png, 023.ncer, 026.nanr,
    boton_cerrar.png             019.pal: secuencias 1 y 0), y pulsados (9 y 8)
    boton_volver_pulsado.png
    boton_cerrar_pulsado.png
    menu_boton.png               los botones del menú (app_taskmenu.c, 032.png con 031.pal), marcos de 3×3
    menu_boton_activo_*.png      piezas de 8 para estirar: inactivo y activo (brillo y apagado del latido)
    fuente_bw2_pequena.fnt/.png  la fuente pequeña (res/fonts/font/03: nivel y PS), como fuente_bw2
    barra_ps.png                 el marco de la barra de PS (app_menu_common 004.png, 007.ncer, 000.pal)
    objeto.png, carta.png        el icono de objeto equipado y el de carta (app_menu_common 065.png,
                                 069.ncer, 072.nanr, 066.pal: secuencias 0 y 1)
    audio/sfx/ui/cambio_sale.ogg, cambio_entra.ogg   los sonidos del cambio de posición
                                 (PokeList_StartSwap: SEQ_SE_SYS_02; al cruzarse: SEQ_SE_SYS_03)
    audio/sfx/ui/close.ogg       el del botón de cerrar (POKELIST_INPUT_CLOSE: SEQ_SE_CLOSE1)
    equipo.json                  posiciones de B2W2 (sPlatePos, PokeListPlate_CreateActors, los textos),
                                 colores del texto y del brillo

  python3 tools/rpg/build_bw2_equipo.py
"""
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
BW2 = RAIZ.parent / "pokebw2"
sys.path.insert(0, str(RAIZ / "tools" / "rpg"))
sys.path.insert(0, str(RAIZ / "tools" / "battle"))
sys.path.insert(0, str(BW2))
from nitro_screen import read_nscr  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc, read_png_indexed  # noqa: E402
from tools.data.nitro_cells import read_nitro  # noqa: E402
from nds_sequence import render as render_sequence  # noqa: E402
from png_indexado import escribir_rgba, leer_indices  # noqa: E402

PL = BW2 / "res" / "graphics" / "plist"
COMUN = BW2 / "res" / "graphics" / "app_menu_common"
DESTINO = RAIZ / "_templates" / "project_base" / "graphics" / "ui" / "equipo"
SONIDOS = RAIZ / "_templates" / "project_base" / "audio" / "sfx" / "ui"

ESTADOS = {"normal": 3, "debilitado": 4, "marcado": 5, "seleccionado": 6, "seleccionado_debilitado": 7,
           "marcado_seleccionado": 8}
# PokeList_Update (plist_sys.c): los colores 2, 3 y 4 de las paletas 6, 7 y 8.
BRILLO = [0x7ff4, 0x7fff, 0x7be9]
APAGADO = [0x4a0a, 0x5ef7, 0x4140]


def rgb555(c):
    return tuple(round(((c >> s) & 31) * 255 / 31) for s in (0, 5, 10))


def pantalla(nscr, chars_png, paleta, forzar_banco=None, opaco0=False):
    """Una pantalla de BG (como nitro_screen.render) con la paleta como lista (para cambiar colores)."""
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
            pieza = e & 0x3FF
            hf, vf, banco = (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if forzar_banco is not None:
                banco = forzar_banco
            if pieza >= npiezas:
                continue
            sx, sy = (pieza % cols) * 8, (pieza // cols) * 8
            for y in range(8):
                for x in range(8):
                    px = filas[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)] & 15
                    if px == 0 and not opaco0:
                        continue
                    c = paleta[banco * 16 + px]
                    img[ty * 8 + y][tx * 8 + x] = (c[0], c[1], c[2], 255)
    return img


def recorte(img, x, y, w, h):
    return [fila[x:x + w] for fila in img[y:y + h]]


def guardar(nombre, img):
    write_png_rgba(str(DESTINO / nombre), len(img[0]), len(img), img)


def celda(cell, chars_png, paleta, banco_base=0, unidad=4):
    """Una celda de OAM (.ncer) montada: (imagen, origen x, origen y)."""
    w, h, filas = read_png_indexed(str(chars_png))
    cols = w // 8
    oams = cell["oams"]
    x0 = min(o["x"] for o in oams)
    y0 = min(o["y"] for o in oams)
    x1 = max(o["x"] + o["width"] for o in oams)
    y1 = max(o["y"] + o["height"] for o in oams)
    img = [[(0, 0, 0, 0)] * (x1 - x0) for _ in range(y1 - y0)]
    for o in reversed(oams):   # el primero de la lista queda encima
        tw, th = o["width"] // 8, o["height"] // 8
        primera = o["character"] * unidad
        banco = o.get("palette", 0) + banco_base
        for ty in range(th):
            for tx in range(tw):
                t = primera + ty * tw + tx
                sx, sy = (t % cols) * 8, (t // cols) * 8
                for y in range(8):
                    for x in range(8):
                        if sy + y >= h:
                            continue
                        px = filas[sy + y][sx + x] & 15
                        if px == 0:
                            continue
                        dx = (tw - 1 - tx) * 8 + (7 - x) if o.get("flip_h") else tx * 8 + x
                        dy = (th - 1 - ty) * 8 + (7 - y) if o.get("flip_v") else ty * 8 + y
                        c = paleta[banco * 16 + px]
                        img[o["y"] - y0 + dy][o["x"] - x0 + dx] = (c[0], c[1], c[2], 255)
    return img, x0, y0


def celda_de_secuencia(ncer, nanr, png, pal, secuencia):
    celdas = read_nitro(ncer.read_bytes())["cells"]
    anims = read_nitro(nanr.read_bytes())["sequences"]
    indice = anims[secuencia]["frames"][0]["content"]["index"]
    return celda(celdas[indice], png, read_jasc(str(pal)))


def placas(posiciones):
    pal = read_jasc(str(PL / "06.pal"))
    for estado, banco in ESTADOS.items():
        variantes = {"": pal}
        if banco >= 6:
            for sufijo, colores in (("_brillo", BRILLO), ("_apagado", APAGADO)):
                p = list(pal)
                for j, c in enumerate(colores):
                    p[banco * 16 + 2 + j] = rgb555(c)
                variantes[sufijo] = p
        for sufijo, p in variantes.items():
            img = pantalla(PL / "18.nscr", PL / "12.png", p, forzar_banco=banco)
            # sPlateScreenPos: la del primero en (0,1), las demás en (16,2); 16×6 piezas.
            guardar(f"placa_lider_{estado}{sufijo}.png", recorte(img, 0, 8, 128, 48))
            guardar(f"placa_{estado}{sufijo}.png", recorte(img, 128, 16, 128, 48))
    img = pantalla(PL / "18.nscr", PL / "12.png", pal)
    guardar("placa_vacia.png", recorte(img, 0, 152, 128, 48))


def botones_menu() -> None:
    """Los botones del menú (app_taskmenu.c): el marco de 3×3 piezas (FRAME_TILE_*, app_menu_common 032.png)
    con 031.pal; la fila 0 es la del botón activo (su color 6 late: AppTaskMenu_PulseCursorColor, de
    (5,10,13) a (12,25,30) con un coseno de 64 pasos) y la fila 1 la del inactivo."""
    w, h, filas = read_png_indexed(str(COMUN / "032.png"))
    pal = read_jasc(str(COMUN / "031.pal"))

    def marco(fila, color6=None):
        p = list(pal)
        if color6 is not None:
            p[fila * 16 + 6] = color6
        img = []
        for y in range(24):
            fila_img = []
            for x in range(24):
                i = filas[y][x] & 15
                c = p[fila * 16 + i]
                fila_img.append((0, 0, 0, 0) if i == 0 else (c[0], c[1], c[2], 255))
            img.append(fila_img)
        return img

    guardar("menu_boton.png", marco(1))
    guardar("menu_boton_activo_brillo.png", marco(0, rgb555(12 | 25 << 5 | 30 << 10)))
    guardar("menu_boton_activo_apagado.png", marco(0, rgb555(5 | 10 << 5 | 13 << 10)))


def fuente_pequena() -> None:
    """La fuente pequeña de B2W2 (res/fonts/font/03: el nivel y los PS de las placas) como fuente de mapa
    de bits (BMFont), con la misma codificación que fuente_bw2 (rojo la letra, verde la sombra, azul el
    tercer color), para el material de texto de B2W2."""
    carpeta = BW2 / "res" / "fonts" / "font" / "03"
    datos = json.loads((carpeta / "font.json").read_text())
    w, h, filas = leer_indices(carpeta / "glyphs.png")
    colores = {1: (255, 0, 0, 255), 2: (0, 255, 0, 255), 3: (0, 0, 255, 255)}
    escribir_rgba(DESTINO / "fuente_bw2_pequena.png", w, h,
                  [bytes(b for i in f for b in colores.get(i, (0, 0, 0, 0))) for f in filas])
    cw, ch = datos["cellWidth"], datos["cellHeight"]
    columnas = (w - 1) // (cw + 1)
    lineas = []
    for i, g in enumerate(datos["glyphs"]):
        c = g.get("char", "")
        if len(c) != 1:
            if c.startswith("U+"):
                c = chr(int(c[2:], 16))
            else:
                continue
        x = 1 + (i % columnas) * (cw + 1)
        y = 1 + (i // columnas) * (ch + 1)
        lineas.append(f"char id={ord(c)} x={x} y={y} width={cw} height={ch} xoffset={g.get('left', 0)} "
                      f"yoffset=0 xadvance={g.get('advance', cw)} page=0 chnl=15")
    cabecera = [
        f'info face="B2W2 pequena" size={ch} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 '
        'padding=0,0,0,0 spacing=1,1',
        f"common lineHeight={ch} base={min(ch, datos['baseline'])} scaleW={w} scaleH={h} pages=1 packed=0",
        'page id=0 file="fuente_bw2_pequena.png"',
        f"chars count={len(lineas)}",
    ]
    (DESTINO / "fuente_bw2_pequena.fnt").write_text("\n".join(cabecera + lineas) + "\n")


def main() -> int:
    if not PL.is_dir():
        raise SystemExit(f"no encuentro {PL}")
    DESTINO.mkdir(parents=True, exist_ok=True)
    guardar("fondo.png", pantalla(PL / "20.nscr", PL / "15.png", read_jasc(str(PL / "06.pal")), opaco0=True))
    placas(None)
    fuente_pequena()
    botones_menu()
    # La barra de abajo: AppMenuCommon_LoadBarScreen (BAR_SCREEN_FILE 0x1d, filas 21-23) con la paleta
    # 0x1b (027.pal).
    barra = pantalla(COMUN / "029.nscr", COMUN / "028.png", read_jasc(str(COMUN / "027.pal")), opaco0=True)
    guardar("barra.png", recorte(barra, 0, 168, 256, 24))
    # Botones de la barra (TOUCHBAR_ANM_*: 0 cerrar, 1 volver, 8 y 9 pulsados).
    origenes = {}
    for nombre, sec in (("boton_cerrar", 0), ("boton_volver", 1), ("boton_cerrar_pulsado", 8),
                        ("boton_volver_pulsado", 9)):
        img, x0, y0 = celda_de_secuencia(COMUN / "023.ncer", COMUN / "026.nanr", COMUN / "020.png",
                                         COMUN / "019.pal", sec)
        guardar(nombre + ".png", img)
        origenes[nombre] = [x0, y0]
    # El marco de la barra de PS (AppMenuCommon_GetHpBar*: 004.png, 007.ncer, 010.nanr, 000.pal).
    img, x0, y0 = celda_de_secuencia(COMUN / "007.ncer", COMUN / "010.nanr", COMUN / "004.png",
                                     COMUN / "000.pal", 0)
    guardar("barra_ps.png", img)
    origenes["barra_ps"] = [x0, y0]
    for nombre, sec in (("objeto", 0), ("carta", 1)):
        img, x0, y0 = celda_de_secuencia(COMUN / "069.ncer", COMUN / "072.nanr", COMUN / "065.png",
                                         COMUN / "066.pal", sec)
        guardar(nombre + ".png", img)
        origenes[nombre] = [x0, y0]
    datos = {
        "fuente": "pokebw2 src/ov165 (tools/rpg/build_bw2_equipo.py)",
        # sPlatePos (en piezas de 8): la esquina de cada placa en la pantalla de 256×192.
        "placas": [[0, 1], [16, 2], [0, 7], [16, 8], [0, 13], [16, 14]],
        # PokeListPlate_CreateActors y PokeListPlate_DrawInfo, desde la esquina de la placa.
        "icono": [24, 16], "icono_seleccionado": [26, 19], "salto": 6, "fotogramas_salto": 10,
        "barra_ps": [84, 28], "objeto": [32, 24], "estado": [32, 42],
        "nombre": [41, 9], "sexo": [105, 9], "nivel": [9, 35], "ps": [57, 35], "barra_ps_max": [91, 35],
        "barra": [0, 168], "boton_volver": [224, 168], "boton_cerrar": [204, 168],
        "origenes": origenes,
        # 00.pal: la letra (1) y la sombra (2) de los textos de las placas (color 0x440).
        "texto": [255, 255, 255], "sombra": [131, 131, 131],
        # PokeListPlate_DrawHpBar: el relleno (48 de ancho, 2 filas) y sus colores de 00.pal (10-15).
        "relleno_ps": [61, 27], "ancho_ps": 48,
        "colores_ps": {"verde": [[98, 255, 98], [24, 197, 32]], "amarillo": [[255, 222, 0], [238, 172, 0]],
                       "rojo": [[255, 156, 156], [255, 74, 57]]},
        # icon_animations_128k.nanr: fotogramas de cada cuadro según los PS (verde, amarillo, rojo) y con
        # estado (quieto 90 y un parpadeo de 2).
        "icono_fotogramas": {"verde": 12, "amarillo": 24, "rojo": 40}, "icono_estado": [90, 2, 2],
        # PokeList_Update: 0x400 por fotograma de 0x10000.
        "pasos_brillo": 64,
        # PokeList_UpdateSwap: 16 pasos de una pieza hacia fuera y 16 hacia dentro.
        "pasos_cambio": 16,
    }
    SONIDOS.mkdir(parents=True, exist_ok=True)
    for seq, nombre in (("sys_02", "cambio_sale"), ("sys_03", "cambio_entra"), ("close1", "close")):
        render_sequence(str(BW2 / "res" / "sound"), seq, str(SONIDOS / (nombre + ".ogg")))
    (DESTINO / "equipo.json").write_text(json.dumps(datos, ensure_ascii=False, indent=1) + "\n")
    print(f"lista del equipo de B2W2 -> {DESTINO.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
