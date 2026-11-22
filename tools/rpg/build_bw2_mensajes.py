#!/usr/bin/env python3
"""Caja de mensajes de B2W2 para la plantilla (RpgMessageBox, EstiloMensajeBW2), de pokebw2:

  graphics/ui/mensajes/
    marco_dialogo.png   las 24 piezas de 8×8 de los marcos de diálogo (winframe 05 con 00.pal), que
                        talkmsgwin.c coloca: normal (1 esquina, 3 arriba, 4 lado, 2 cola, 5 cola lateral),
                        pinchos (9, 0xa, 0xb esquina; 6 arriba; 7 lado; 8 cola) y ondulado (0xc, 0x11,
                        0x12 esquina; 0xe arriba; 0xf lado; 0xd cola; 0x10 cola lateral)
    cola.png            la cola de los diálogos (TALKMSG_WIN_TEX / TALKMSG_WIN_PLT, 8×8)
    flecha.png          el cursor de «pulsa A» (winframe 11, colores del texto 05.pal)
    cartel_0..3.png     el marco de los carteles (winframe 06, 6×3 piezas) en los 4 estilos (01.pal)
    sistema_0/1.png     los marcos de las ventanas del sistema (winframe 08 con 03.pal, 10 con 00.pal)
    fuente_bw2.fnt/.png la fuente de B2W2 (res/fonts/font/00, 12×15, línea de 16) como fuente de mapa
                        de bits (BMFont) que Godot importa; en la imagen el ROJO es la letra, el VERDE la
                        sombra y el AZUL el tercer color: el material de la caja los colorea según el
                        estilo (como el color de PrintSys).

  python3 tools/rpg/build_bw2_mensajes.py
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from png_indexado import a_rgba, escribir_rgba, leer_indices, leer_jasc  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
BW2 = RAIZ.parent / "pokebw2" / "res"
WF = BW2 / "graphics" / "winframe"
FUENTE = BW2 / "fonts" / "font" / "00"
DESTINO = RAIZ / "_templates" / "project_base" / "graphics" / "ui" / "mensajes"

# TALKMSG_WIN_TEX y TALKMSG_WIN_PLT de src/ov036/talkmsgwin.c (4 bits por texel, RGB555).
COLA_TEX = [0x44, 0x44, 0x44, 0x44, 0x34, 0x33, 0x33, 0x33, 0x34, 0x22, 0x22, 0x22, 0x34, 0x12, 0x11, 0x11,
            0x34, 0x12, 0x11, 0x11, 0x34, 0x12, 0x11, 0x11, 0x34, 0x12, 0x11, 0x11, 0x34, 0x12, 0x11, 0xff]
COLA_PLT = [0x0000, 0x7fff, 0x7fff, 0x7fff, 0x7fff, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0x6318]


def coloreado(png: Path, pal: Path, fila: int, nombre: str) -> None:
    w, h, filas = leer_indices(png)
    escribir_rgba(DESTINO / nombre, w, h, a_rgba(filas, leer_jasc(pal), fila))


def cola() -> None:
    def rgb(c):
        return tuple(round(((c >> s) & 31) * 255 / 31) for s in (0, 5, 10))
    filas = []
    for y in range(8):
        b = bytearray()
        for x in range(8):
            byte = COLA_TEX[y * 4 + x // 2]
            i = (byte >> 4) if x % 2 else (byte & 15)
            r, g, bb = rgb(COLA_PLT[i])
            b += bytes((r, g, bb, 0 if i == 0 else 255))
        filas.append(bytes(b))
    escribir_rgba(DESTINO / "cola.png", 8, 8, filas)


def fuente() -> int:
    datos = json.loads((FUENTE / "font.json").read_text())
    w, h, filas = leer_indices(FUENTE / "glyphs.png")
    colores = {1: (255, 0, 0, 255), 2: (0, 255, 0, 255), 3: (0, 0, 255, 255)}
    rgba = []
    for f in filas:
        b = bytearray()
        for i in f:
            b += bytes(colores.get(i, (0, 0, 0, 0)))
        rgba.append(bytes(b))
    escribir_rgba(DESTINO / "fuente_bw2.png", w, h, rgba)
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
        f'info face="B2W2" size={ch} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 '
        'padding=0,0,0,0 spacing=1,1',
        f"common lineHeight=16 base={min(ch, datos['baseline'])} scaleW={w} scaleH={h} pages=1 packed=0",
        'page id=0 file="fuente_bw2.png"',
        f"chars count={len(lineas)}",
    ]
    (DESTINO / "fuente_bw2.fnt").write_text("\n".join(cabecera + lineas) + "\n")
    return len(lineas)


DATOS = RAIZ / "_templates" / "project_base" / "data" / "mensajes"
G = "res://graphics/ui/mensajes"


def color_en(png: Path, pal: Path, fila: int, x: int, y: int) -> str:
    _, _, filas = leer_indices(png)
    r, g, b = leer_jasc(pal)[fila * 16 + filas[y][x]]
    return f"Color({r / 255:.4f}, {g / 255:.4f}, {b / 255:.4f}, 1)"


def escribir_estilo(nombre: str, props: dict, texturas: dict) -> None:
    ext = ['[ext_resource type="Script" path="res://addons/nova_rpg/mensajes/estilo_mensaje_bw2.gd" id="s"]',
           f'[ext_resource type="FontFile" path="{G}/fuente_bw2.fnt" id="fuente"]',
           f'[ext_resource type="Texture2D" path="{G}/flecha.png" id="flecha"]']
    for clave, ruta in texturas.items():
        ext.append(f'[ext_resource type="Texture2D" path="{G}/{ruta}" id="{clave}"]')
    cuerpo = ["[resource]", 'script = ExtResource("s")', 'fuente = ExtResource("fuente")', 'flecha = ExtResource("flecha")']
    for clave in texturas:
        cuerpo.append(f'{clave} = ExtResource("{clave}")')
    cuerpo += [f"{k} = {v}" for k, v in props.items()]
    texto = (f'[gd_resource type="Resource" script_class="EstiloMensajeBW2" load_steps={len(ext) + 1} format=3]\n\n'
             + "\n".join(ext) + "\n\n" + "\n".join(cuerpo) + "\n")
    (DATOS / f"{nombre}.tres").write_text(texto)


def estilos() -> None:
    DATOS.mkdir(parents=True, exist_ok=True)
    dialogo = {"textura_marco": "marco_dialogo.png", "textura_cola": "cola.png"}
    escribir_estilo("dialogo", {"marco": 0}, dialogo)
    escribir_estilo("grito", {"marco": 1}, dialogo)
    escribir_estilo("pensamiento", {"marco": 2}, dialogo)
    for n in range(4):
        fondo = color_en(WF / "06.png", WF / "01.pal", n, 2 * 8 + 4, 12)
        escribir_estilo(f"cartel_{n}", {"marco": 3, "con_cola": "false", "posicion": 0, "deslizar": "true",
                                        "abrir_creciendo": "false", "color_fondo": fondo},
                        {"textura_marco": f"cartel_{n}.png"})
    fondo = color_en(WF / "10.png", WF / "00.pal", 0, 12, 12)
    escribir_estilo("sistema", {"marco": 4, "con_cola": "false", "posicion": 0, "abrir_creciendo": "false",
                                "color_fondo": fondo}, {"textura_marco": "sistema_1.png"})


def main() -> int:
    if not WF.is_dir():
        raise SystemExit(f"no encuentro {WF}")
    DESTINO.mkdir(parents=True, exist_ok=True)
    coloreado(WF / "05.png", WF / "00.pal", 0, "marco_dialogo.png")
    coloreado(WF / "11.png", BW2 / "fonts" / "font" / "05.pal", 0, "flecha.png")
    for n in range(4):
        coloreado(WF / "06.png", WF / "01.pal", n, f"cartel_{n}.png")
    coloreado(WF / "08.png", WF / "03.pal", 0, "sistema_0.png")
    coloreado(WF / "10.png", WF / "00.pal", 0, "sistema_1.png")
    cola()
    n = fuente()
    estilos()
    print(f"marcos, cola, flecha y fuente ({n} caracteres) -> {DESTINO.relative_to(RAIZ)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
