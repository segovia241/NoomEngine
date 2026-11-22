#!/usr/bin/env python3
"""Gráficos del cartel del nombre del lugar de B2W2 (overlay 36: src/ov036/field_place_name.c y
place_name_letter.c; ARCID_FIELD_PLACE_NAME = res/graphics/field_place_name) para la plantilla
(RpgMapNamePopup, scenes/ui/map_name_popup.tscn), de pokebw2 (solo lectura).

Cómo es en B2W2: la placa es una pantalla de fondo (BG3) que no se mueve y que solo se ve dentro de la
ventana de OBJ (GX_WNDMASK_OW). La forma de cada banda la dan sprites en modo ventana (ClActor_SetObjMode
2) con las celdas 007.ncer (secuencias de 006.nanr y piezas de 008.png): la secuencia 0 es la banda de
arriba y la 1 la de abajo, las dos en (128, 96). Al entrar y salir se mueven esas ventanas (y los sprites
del escudo, el nombre y la estación), no el fondo.

  graphics/ui/place_name/
    ventana_superior.png       la forma de la banda de arriba (celda 0 de 007.ncer en blanco), 320×40
    ventana_inferior.png       la de abajo (celda 1), 320×32. Las dos, alargadas de 256 a 320 siguiendo
                               su diagonal (la de arriba por la derecha, la de abajo por la izquierda)
    placa_superior_<v>.png     el fondo BG3 de cada versión (v = b2: 000.png, 001.pal, 002.nscr;
    placa_inferior_<v>.png     w2: 003.png, 004.pal, 005.nscr) en las filas de cada banda (0-39 y
                               152-191), 320 de ancho (cada fila es la misma pieza repetida)
    banda_superior_<v>.png     la banda montada en reposo (el fondo recortado por la ventana), 320×40 y
    banda_inferior_<v>.png     320×32 (de referencia: la escena usa la ventana y la placa por separado)
    estacion_<estación>.png    el icono de la estación de la banda de abajo (celdas 2-5 = secuencias
                               season + 2, PlaceNameFrame_SetIcon; 008.png con 009.pal)
    emblema_<name_icon>.png    los escudos de las zonas (el name_icon de la zona: archivo name_icon + 2
                               leído como NCGR, PlaceNameText_Print; con 026.pal, la que carga
                               PlaceNameText_Init). 11 ciudad, 15 el genérico, 19 puente, 23-103 y
                               113/117 rutas, 107 pueblo (111.png, de 128×128, no es un
                               escudo y se salta)
    icon_city.png, icon_none.png, icon_bridge.png, icon_town.png, icon_route_<n>.png
                               los mismos escudos con nombre legible (los que usan los mapas)
    place_name.json            posiciones (PLACE_NAME_LETTER_POSITIONS), animación, colores del texto
                               (010.pal: B2 0x440 = letra 1 y sombra 2; W2 0x3c40 = letra 15 y sombra 2)
                               y orígenes de cada sprite

  python3 tools/rpg/build_place_name.py [ruta de pokebw2]
"""
import json
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
BW2 = Path(sys.argv[1]) if len(sys.argv) > 1 else RAIZ.parent / "pokebw2"
if not (BW2 / "res").is_dir():
    # Desde un worktree (.claude/worktrees/x) pokebw2 está junto al repositorio principal.
    for p in RAIZ.parents:
        if (p / "pokebw2" / "res").is_dir():
            BW2 = p / "pokebw2"
            break
sys.path.insert(0, str(RAIZ / "tools" / "rpg"))
sys.path.insert(0, str(RAIZ / "tools" / "battle"))
sys.path.insert(0, str(BW2))
from nitro_screen import read_nscr  # noqa: E402
from build_b2w2_hud import write_png_rgba, read_jasc, read_png_indexed  # noqa: E402
from tools.data.nitro_cells import read_nitro  # noqa: E402

ARC = BW2 / "res" / "graphics" / "field_place_name"
DESTINO = RAIZ / "_templates" / "project_base" / "graphics" / "ui" / "place_name"
ZONAS = BW2 / "res" / "field" / "zones"

# Mapeo 1D de 64 KB (007.ncer «1d_64k»): el carácter de un OAM va en unidades de 2 piezas de 8×8.
UNIDAD = 2
# Nova: la pantalla es de 320×180 (a ×2), no de 256×192. Las bandas ocupan todo el ancho: su forma se
# alarga siguiendo la diagonal (extender) y la placa, que es igual en cada fila, se repite.
ANCHO = 320
PASO = 16
# FieldPlaceName_Create: pantalla, hoja y paleta del BG3 de cada versión.
VERSIONES = {"b2": ("002.nscr", "000.png", "001.pal"), "w2": ("005.nscr", "003.png", "004.pal")}
# Filas de la pantalla de 256×192 de cada banda (las de la placa en 002.nscr y 005.nscr).
FILAS_SUPERIOR = (0, 40)
FILAS_INFERIOR = (152, 192)
ESTACIONES = ["primavera", "verano", "otono", "invierno"]   # GameData_GetSeason: 0..3
# Nombres legibles de los escudos (name_icon de res/field/zones/*.json).
# El 15 está vacío (el de las zonas sin escudo: cuevas, interiores...) y el 59 es el de la Ruta 10, que
# ninguna zona de B2W2 usa.
NOMBRES = {11: "icon_city", 15: "icon_none", 19: "icon_bridge", 59: "icon_route_10", 107: "icon_town"}


def celda(cell, filas, paleta, ancho_hoja, color=None):
    """Una celda de OAM montada: (imagen, x0, y0). `color` pinta de un solo color los píxeles no
    transparentes (las ventanas, que solo cuentan la forma)."""
    cols = ancho_hoja // 8
    oams = cell["oams"]
    x0 = min(o["x"] for o in oams)
    y0 = min(o["y"] for o in oams)
    x1 = max(o["x"] + o["width"] for o in oams)
    y1 = max(o["y"] + o["height"] for o in oams)
    img = [[(0, 0, 0, 0)] * (x1 - x0) for _ in range(y1 - y0)]
    for o in reversed(oams):   # el primero de la lista queda encima
        tw, th = o["width"] // 8, o["height"] // 8
        primera = o["character"] * UNIDAD
        banco = o.get("palette", 0)
        for ty in range(th):
            for tx in range(tw):
                t = primera + ty * tw + tx
                sx, sy = (t % cols) * 8, (t // cols) * 8
                for y in range(8):
                    for x in range(8):
                        px = filas[sy + y][sx + x] & 15
                        if px == 0:
                            continue
                        dx = (tw - 1 - tx) * 8 + (7 - x) if o.get("flip_h") else tx * 8 + x
                        dy = (th - 1 - ty) * 8 + (7 - y) if o.get("flip_v") else ty * 8 + y
                        c = color if color is not None else paleta[banco * 16 + px]
                        img[o["y"] - y0 + dy][o["x"] - x0 + dx] = (c[0], c[1], c[2], 255)
    return img, x0, y0


def pantalla(nscr, hoja, paleta):
    """La pantalla de fondo entera (256×256) como RGBA (el índice 0, transparente)."""
    w, h, entradas = read_nscr(str(nscr))
    cw, ch, filas = read_png_indexed(str(hoja))
    pal = read_jasc(str(paleta))
    cols = cw // 8
    img = [[(0, 0, 0, 0)] * w for _ in range(h)]
    for ty in range(h // 8):
        for tx in range(w // 8):
            e = entradas[ty * (w // 8) + tx]
            pieza, hf, vf, banco = e & 0x3FF, (e >> 10) & 1, (e >> 11) & 1, e >> 12
            if pieza >= cols * (ch // 8):
                continue
            sx, sy = (pieza % cols) * 8, (pieza // cols) * 8
            for y in range(8):
                for x in range(8):
                    px = filas[sy + (7 - y if vf else y)][sx + (7 - x if hf else x)] & 15
                    if px:
                        c = pal[banco * 16 + px]
                        img[ty * 8 + y][tx * 8 + x] = (c[0], c[1], c[2], 255)
    return img


def extender(mascara, lado):
    """Alarga la forma de una banda de 256 a ANCHO px siguiendo su diagonal (escalones de PASO px que
    suben o bajan uno): la de arriba por la derecha (el escudo y el nombre van a la izquierda) y la de
    abajo por la izquierda (el icono de la estación va a la derecha)."""
    h, extra = len(mascara), ANCHO - 256
    vacio = (0, 0, 0, 0)
    if lado == "superior":
        img = [fila + [vacio] * extra for fila in mascara]
        for x in range(256, ANCHO):        # cada columna, la de PASO px antes con un píxel menos abajo
            for y in range(h):
                img[y][x] = img[y + 1][x - PASO] if y + 1 < h else vacio
    else:
        img = [[vacio] * extra + fila for fila in mascara]
        for x in range(extra - 1, -1, -1):  # cada columna, la de PASO px después con un píxel menos arriba
            for y in range(h):
                img[y][x] = img[y - 1][x + PASO] if y > 0 else vacio
    return img


def guardar(nombre, img):
    write_png_rgba(str(DESTINO / nombre), len(img[0]), len(img), img)


def recortar(img, mascara, dx, dy):
    """`img` (la pantalla) dentro de la forma de `mascara` puesta en (dx, dy)."""
    h, w = len(mascara), len(mascara[0])
    return [[img[dy + y][dx + x] if mascara[y][x][3] else (0, 0, 0, 0) for x in range(w)] for y in range(h)]


def rutas_por_icono():
    """name_icon -> número de ruta (de las zonas route_N de pokebw2)."""
    rutas = {}
    for f in sorted(ZONAS.glob("route_*.json")):
        partes = f.stem.split("_")
        if len(partes) != 2 or not partes[1].isdigit():
            continue
        icono = json.loads(f.read_text()).get("name_icon")
        if icono is not None and icono not in NOMBRES:
            rutas[icono] = int(partes[1])
    return rutas


def main() -> int:
    if not ARC.is_dir():
        raise SystemExit(f"no encuentro {ARC}")
    DESTINO.mkdir(parents=True, exist_ok=True)
    for viejo in ("plate.png", "icon_forest.png"):   # los del cartel anterior (build_town_assets.py)
        for f in (DESTINO / viejo, DESTINO / (viejo + ".import")):
            if f.exists():
                f.unlink()
    celdas = read_nitro((ARC / "007.ncer").read_bytes())["cells"]
    secuencias = read_nitro((ARC / "006.nanr").read_bytes())["sequences"]
    hw, _, hoja = read_png_indexed(str(ARC / "008.png"))
    blanco = (255, 255, 255)
    origenes = {}

    def de_secuencia(sec, paleta=None, color=None):
        indice = secuencias[sec]["frames"][0]["content"]["index"]
        return celda(celdas[indice], hoja, paleta, hw, color)

    # Las ventanas (secuencias 0 y 1, en (128, 96)): su forma en la pantalla.
    ventanas = {}
    for nombre, sec in (("ventana_superior", 0), ("ventana_inferior", 1)):
        img, x0, y0 = de_secuencia(sec, color=blanco)
        lado = nombre.split("_")[1]
        img = extender(img, lado)
        guardar(nombre + ".png", img)
        # En la pantalla «ancha»: la de abajo empieza ANCHO - 256 px antes (por la izquierda).
        ventanas[nombre] = (img, 128 + x0 - (ANCHO - 256 if lado == "inferior" else 0), 96 + y0)
        origenes[nombre] = [x0, y0]
    # El fondo de cada versión, en las filas de cada banda, y la banda montada en reposo.
    for v, (nscr, png, pal) in VERSIONES.items():
        bg = pantalla(ARC / nscr, ARC / png, ARC / pal)
        bg = [[fila[x % 256] for x in range(-(ANCHO - 256), ANCHO)] for fila in bg]   # se repite a los lados
        for lado, (f0, f1) in (("superior", FILAS_SUPERIOR), ("inferior", FILAS_INFERIOR)):
            guardar("placa_%s_%s.png" % (lado, v), [fila[ANCHO - 256:2 * ANCHO - 256] for fila in bg[f0:f1]])
            mascara, mx, my = ventanas["ventana_" + lado]
            guardar("banda_%s_%s.png" % (lado, v), recortar(bg, mascara, mx + ANCHO - 256, my))
    # Los iconos de la estación (secuencias 2-5 = season + 2) con 009.pal.
    pal_estacion = read_jasc(str(ARC / "009.pal"))
    for s, nombre in enumerate(ESTACIONES):
        img, x0, y0 = de_secuencia(s + 2, pal_estacion)
        guardar("estacion_%s.png" % nombre, img)
        origenes["estacion_" + nombre] = [x0, y0]
    # Los escudos: name_icon + 2 es su hoja de 32×32 (la celda 024.ncer la pone en (-16, -8)).
    pal_emblema = read_jasc(str(ARC / "026.pal"))
    rutas = rutas_por_icono()
    emblemas = {}
    for png in sorted(ARC.glob("*.png")):
        n = int(png.stem)
        if n < 13:
            continue
        w, h, filas = read_png_indexed(str(png))
        if (w, h) != (32, 32):   # 111.png (128×128) no es un escudo: es la hoja de piezas de la que salen
            continue
        img = [[(0, 0, 0, 0) if px & 15 == 0 else tuple(pal_emblema[px & 15]) + (255,) for px in r] for r in filas]
        icono = n - 2
        guardar("emblema_%03d.png" % icono, img)
        alias = NOMBRES.get(icono) or ("icon_route_%d" % rutas[icono] if icono in rutas else "")
        if alias:
            guardar(alias + ".png", img)
        emblemas[str(icono)] = alias
    celda_emblema = read_nitro((ARC / "024.ncer").read_bytes())["cells"][0]["oams"][0]
    origenes["emblema"] = [celda_emblema["x"], celda_emblema["y"]]
    texto = read_jasc(str(ARC / "010.pal"))
    datos = {
        "fuente": "pokebw2 src/ov036/field_place_name.c, place_name_letter.c (tools/rpg/build_place_name.py)",
        # PLACE_NAME_LETTER_POSITIONS: escudo, ventanas, nombre (esquina del mapa de bits de 25×2 piezas) y
        # el icono de la estación, en la pantalla de 256×192.
        "posiciones": {"emblema": [16, 8], "ventana_superior": [128, 96], "nombre": [30, 3],
                       "estacion": [226, 188], "ventana_inferior": [128, 96]},
        "nombre_tamano": [200, 16],
        "origenes": origenes,
        # PrintQueue_PrintColor: letra << 10 | sombra << 5 | fondo, índices de 010.pal.
        "texto": {"b2": {"color": "0x440", "letra": list(texto[1]), "sombra": list(texto[2])},
                  "w2": {"color": "0x3c40", "letra": list(texto[15]), "sombra": list(texto[2])}},
        # PLACE_NAME_LETTER_TEXT_ANIM_IN / FRAME_ANIM_IN y MOVE_OUT; PlaceName_SlideInLetters (10),
        # PlaceName_SlideOutLetters (12), StateFadeInWait (> 30), StateFadeOut (> 5). 30 fotogramas/s.
        "animacion": {"entrada": 10, "espera": 30, "salida": 12, "oculto": 5,
                      "superior": {"desde": -32, "balanceo": -3, "hasta": -64},
                      "inferior": {"desde": 32, "balanceo": 3, "hasta": 32}},
        "emblemas": emblemas,
    }
    (DESTINO / "place_name.json").write_text(json.dumps(datos, ensure_ascii=False, indent=1) + "\n")
    print(f"cartel del lugar: {len(emblemas)} escudos, 2 versiones, 4 estaciones -> {DESTINO.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
