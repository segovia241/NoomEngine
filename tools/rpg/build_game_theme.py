#!/usr/bin/env python3
"""Tema del juego de la plantilla (themes/juego.tres) y sus iconos en píxeles (graphics/ui/theme/).

Es el tema de los menús de herramientas del juego (el menú de depuración, F6) y de los paneles
internos que se construyen por código (tienda, guardar): botones, pestañas, listas, casillas,
desplegables y su menú, campos de texto, SpinBox, deslizadores, barras de desplazamiento, paneles y
tooltips, en el estilo del juego: pixel art a 640×360, sin suavizado (StyleBoxFlat sin antialias,
esquinas rectas, iconos dibujados a mano en PNG con filtro nearest) y la letra de la DS
(fonts/power_clear.ttf, que GameTheme deja sin suavizado al cargarlo).

Uso (desde la raíz de Nova):
    python3 tools/rpg/build_game_theme.py

Destino (_templates/project_base/):
  themes/juego.tres                 el tema (Theme de Godot, texto)
  graphics/ui/theme/*.png           casillas, interruptores, flechas, deslizador...

Para cambiar el aspecto de la PLANTILLA: los colores y medidas de abajo (PALETA, FUENTE_TAMANO...)
y los dibujos de los iconos; vuelve a lanzar la herramienta y regenera la plantilla. Un FANGAME
cambia su copia: themes/juego.tres en el editor de temas de Godot (o sus PNG de graphics/ui/theme/).
Documentado en docs/TEMA_JUEGO.md.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pngio import write_png_rgba  # noqa: E402

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PLANTILLA = os.path.join(RAIZ, "_templates", "project_base")
TEMA = os.path.join(PLANTILLA, "themes", "juego.tres")
ICONOS = os.path.join(PLANTILLA, "graphics", "ui", "theme")

# --- Paleta (la de la mochila y el PC: azul marino con acento azul) ---------------------------
PALETA = {
    "fondo": (0.04, 0.06, 0.11, 0.97),        # ventana de herramienta
    "superficie": (0.07, 0.10, 0.18, 1.0),    # listas, campos, pestaña sin elegir
    "superficie_hover": (0.11, 0.17, 0.29, 1.0),
    "boton": (0.10, 0.15, 0.26, 1.0),
    "boton_hover": (0.14, 0.22, 0.38, 1.0),
    "boton_pulsado": (0.10, 0.33, 0.62, 1.0),
    "borde": (0.22, 0.32, 0.50, 1.0),
    "borde_claro": (0.40, 0.55, 0.78, 1.0),
    "acento": (0.16, 0.55, 0.96, 1.0),        # seleccionado, foco, pestaña activa
    "acento_suave": (0.16, 0.55, 0.96, 0.35),
    "texto": (0.92, 0.95, 1.0, 1.0),
    "texto_tenue": (0.62, 0.69, 0.80, 1.0),
    "texto_desactivado": (0.40, 0.45, 0.55, 1.0),
    "herramienta": (0.95, 0.55, 0.20, 1.0),   # el naranja del menú de depuración
    "estado": (0.55, 0.90, 0.55, 1.0),        # línea de estado (verde)
    # Panel de mensaje de la DS (tienda, guardar): blanco con borde gris azulado.
    "mensaje_fondo": (0.97, 0.97, 0.97, 1.0),
    "mensaje_borde": (0.29, 0.39, 0.53, 1.0),
    "mensaje_texto": (0.25, 0.25, 0.25, 1.0),
}
FUENTE = "res://fonts/power_clear.ttf"
FUENTE_TAMANO = 13        # la letra de la DS se ve nítida a 13 y a 16 (la del HUD de combate es 13)
TITULO_TAMANO = 16


def rgba8(c):
    return tuple(int(round(v * 255)) for v in c)


# --- Iconos (dibujos en caracteres: cada letra es un color) -------------------------------------
# «.» transparente, «#» borde, «d» relleno apagado, «o» acento, «w» texto, «k» texto tenue.
CASILLA_NO = [
    "#########",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#########",
]
CASILLA_SI = [
    "#########",
    "#ooooooo#",
    "#oooooww#",
    "#oooowwo#",
    "#owowwoo#",
    "#owwwooo#",
    "#oowoooo#",
    "#ooooooo#",
    "#########",
]
RADIO_NO = [
    "..#####..",
    ".#ddddd#.",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    "#ddddddd#",
    ".#ddddd#.",
    "..#####..",
]
RADIO_SI = [
    "..#####..",
    ".#ooooo#.",
    "#ooooooo#",
    "#ooowooo#",
    "#oowwwoo#",
    "#ooowooo#",
    "#ooooooo#",
    ".#ooooo#.",
    "..#####..",
]
def _interruptor(encendido):
    """Interruptor de 18×10: carril con esquinas recortadas y el botón a la izquierda (apagado, «k»)
    o a la derecha (encendido, «w» sobre el acento)."""
    relleno = "o" if encendido else "d"
    boton = "w" if encendido else "k"
    filas = []
    for y in range(10):
        fila = ""
        for x in range(18):
            esquina = (x in (0, 17)) and (y in (0, 9))
            if esquina:
                fila += "."
            elif x in (0, 17) or y in (0, 9):
                fila += "#"
            elif 2 <= y <= 7 and ((10 <= x <= 15) if encendido else (2 <= x <= 7)):
                fila += boton
            else:
                fila += relleno
        filas.append(fila)
    return filas


INTERRUPTOR_NO = _interruptor(False)
INTERRUPTOR_SI = _interruptor(True)
FLECHA_ABAJO = [
    "wwwwwww",
    ".wwwww.",
    "..www..",
    "...w...",
]
FLECHA_DERECHA = [
    "w...",
    "ww..",
    "www.",
    "wwww",
    "www.",
    "ww..",
    "w...",
]
TIRADOR = [  # el del deslizador
    "######",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "#wwww#",
    "######",
]
MARCA = ["w", "w", "w", "w"]   # marca del deslizador (tick)


def _arregla(dibujo):
    """Todas las filas del mismo ancho (las sobrantes se recortan; las cortas se rellenan)."""
    ancho = len(dibujo[0])
    return [(f + "." * ancho)[:ancho] for f in dibujo]


def dibuja(nombre, dibujo, colores):
    dibujo = _arregla(dibujo)
    filas = []
    for f in dibujo:
        filas.append([rgba8(colores[ch]) if ch in colores else (0, 0, 0, 0) for ch in f])
    write_png_rgba(os.path.join(ICONOS, nombre + ".png"), len(dibujo[0]), len(dibujo), filas)


def espejo(dibujo):
    return [f[::-1] for f in _arregla(dibujo)]


def gira_arriba(dibujo):
    return list(reversed(dibujo))


def gira_izquierda(dibujo):
    return espejo(dibujo)


def iconos():
    os.makedirs(ICONOS, exist_ok=True)
    P = PALETA
    normal = {"#": P["borde_claro"], "d": P["superficie"], "o": P["acento"], "w": P["texto"], "k": P["texto_tenue"]}
    apagado = {"#": P["borde"], "d": P["fondo"], "o": P["borde"], "w": P["texto_desactivado"], "k": P["texto_desactivado"]}
    hover = dict(normal, w=P["acento"])
    for sufijo, pal in (("", normal), ("_desactivado", apagado)):
        dibuja("casilla_no" + sufijo, CASILLA_NO, pal)
        dibuja("casilla_si" + sufijo, CASILLA_SI, pal)
        dibuja("radio_no" + sufijo, RADIO_NO, pal)
        dibuja("radio_si" + sufijo, RADIO_SI, pal)
        dibuja("interruptor_no" + sufijo, INTERRUPTOR_NO, pal)
        dibuja("interruptor_si" + sufijo, INTERRUPTOR_SI, pal)
        dibuja("interruptor_no_espejo" + sufijo, espejo(INTERRUPTOR_NO), pal)
        dibuja("interruptor_si_espejo" + sufijo, espejo(INTERRUPTOR_SI), pal)
        dibuja("flecha_abajo" + sufijo, FLECHA_ABAJO, pal)
        dibuja("flecha_arriba" + sufijo, gira_arriba(FLECHA_ABAJO), pal)
    dibuja("flecha_abajo_hover", FLECHA_ABAJO, hover)
    dibuja("flecha_arriba_hover", gira_arriba(FLECHA_ABAJO), hover)
    dibuja("flecha_derecha", FLECHA_DERECHA, normal)
    dibuja("flecha_izquierda", gira_izquierda(FLECHA_DERECHA), normal)
    dibuja("flecha_derecha_hover", FLECHA_DERECHA, hover)
    dibuja("flecha_izquierda_hover", gira_izquierda(FLECHA_DERECHA), hover)
    dibuja("tirador", TIRADOR, {"#": P["borde_claro"], "w": P["texto"]})
    dibuja("tirador_hover", TIRADOR, {"#": P["texto"], "w": P["acento"]})
    dibuja("tirador_desactivado", TIRADOR, apagado)
    dibuja("marca", MARCA, {"w": P["borde_claro"]})


# --- El tema (texto .tres) ---------------------------------------------------------------------

class Tres:
    def __init__(self):
        self.ext = []        # (id, tipo, ruta)
        self.subs = []       # (id, texto)
        self.props = []      # líneas del [resource]
        self._estilos = {}

    def textura(self, nombre):
        rid = "icono_" + nombre
        if not any(e[0] == rid for e in self.ext):
            self.ext.append((rid, "Texture2D", "res://graphics/ui/theme/%s.png" % nombre))
        return 'ExtResource("%s")' % rid

    def estilo(self, rid, **kw):
        """StyleBoxFlat (o StyleBoxEmpty si no tiene fondo ni borde). Esquinas rectas y sin suavizado."""
        if rid in self._estilos:
            return 'SubResource("%s")' % rid
        margen = kw.pop("margen", (4, 2, 4, 2))
        lineas = []
        for lado, v in zip(("left", "top", "right", "bottom"), margen):
            lineas.append("content_margin_%s = %.1f" % (lado, v))
        if "fondo" not in kw and "borde" not in kw and "linea" not in kw:
            tipo = "StyleBoxEmpty"
        else:
            tipo = "StyleBoxLine" if "linea" in kw else "StyleBoxFlat"
        if tipo == "StyleBoxFlat":
            fondo = kw.get("fondo", (0, 0, 0, 0))
            lineas.append("bg_color = %s" % color(fondo))
            if "fondo" not in kw:
                lineas.append("draw_center = false")
            if "borde" in kw:
                ancho = kw.get("ancho", (1, 1, 1, 1))
                for lado, v in zip(("left", "top", "right", "bottom"), ancho):
                    if v:
                        lineas.append("border_width_%s = %d" % (lado, v))
                lineas.append("border_color = %s" % color(kw["borde"]))
            for lado, v in zip(("left", "top", "right", "bottom"), kw.get("expandir", (0, 0, 0, 0))):
                if v:
                    lineas.append("expand_margin_%s = %.1f" % (lado, v))
            lineas.append("anti_aliasing = false")
        elif tipo == "StyleBoxLine":
            lineas.append("color = %s" % color(kw["linea"]))
            lineas.append("thickness = %d" % kw.get("grosor", 1))
            if kw.get("vertical"):
                lineas.append("vertical = true")
        self.subs.append((rid, tipo, "\n".join(lineas)))
        self._estilos[rid] = True
        return 'SubResource("%s")' % rid

    def p(self, clave, valor):
        self.props.append("%s = %s" % (clave, valor))

    def variante(self, nombre, base):
        self.p("%s/base_type" % nombre, '&"%s"' % base)

    def texto(self):
        out = ['[gd_resource type="Theme" format=3]', ""]
        out.append('[ext_resource type="FontFile" path="%s" id="fuente"]' % FUENTE)
        for rid, tipo, ruta in self.ext:
            out.append('[ext_resource type="%s" path="%s" id="%s"]' % (tipo, ruta, rid))
        out.append("")
        for rid, tipo, cuerpo in self.subs:
            out.append('[sub_resource type="%s" id="%s"]' % (tipo, rid))
            out.append(cuerpo)
            out.append("")
        out.append("[resource]")
        out.append('default_font = ExtResource("fuente")')
        out.append("default_font_size = %d" % FUENTE_TAMANO)
        out.extend(sorted(self.props))
        return "\n".join(out) + "\n"


def color(c):
    if isinstance(c, str):
        c = PALETA[c]
    return "Color(%s)" % ", ".join(("%.3f" % v).rstrip("0").rstrip(".") if v not in (0, 1) else str(int(v)) for v in c)


def tema():
    t = Tres()
    P = PALETA
    E = t.estilo
    vacio = E("vacio", margen=(0, 0, 0, 0))

    # Paneles y contenedores.
    panel = E("panel", fondo="fondo", borde="borde", margen=(4, 4, 4, 4))
    t.p("Panel/styles/panel", panel)
    t.p("PanelContainer/styles/panel", panel)
    t.p("ScrollContainer/styles/panel", vacio)
    t.p("ScrollContainer/styles/focus", vacio)
    for c in ("VBoxContainer", "HBoxContainer"):
        t.p("%s/constants/separation" % c, 3)
    t.p("GridContainer/constants/h_separation", 3)
    t.p("GridContainer/constants/v_separation", 3)
    t.p("HSeparator/styles/separator", E("separador_h", linea=P["borde"], margen=(0, 0, 0, 0)))
    t.p("VSeparator/styles/separator", E("separador_v", linea=P["borde"], vertical=True, margen=(0, 0, 0, 0)))

    # Texto.
    t.p("Label/colors/font_color", color("texto"))
    t.p("Label/constants/line_spacing", 1)
    t.p("RichTextLabel/colors/default_color", color("texto"))
    t.p("TooltipPanel/styles/panel", E("tooltip", fondo="superficie", borde="acento", margen=(4, 2, 4, 2)))
    t.p("TooltipLabel/colors/font_color", color("texto"))

    # Botones (Button, MenuButton, OptionButton, CheckBox, CheckButton comparten colores).
    b_normal = E("boton", fondo="boton", borde="borde", margen=(6, 2, 6, 2))
    b_hover = E("boton_hover", fondo="boton_hover", borde="borde_claro", margen=(6, 2, 6, 2))
    b_pulsado = E("boton_pulsado", fondo="boton_pulsado", borde="acento", margen=(6, 2, 6, 2))
    b_desact = E("boton_desactivado", fondo="fondo", borde="borde", margen=(6, 2, 6, 2))
    foco = E("foco", borde="acento", margen=(0, 0, 0, 0))
    for tipo in ("Button", "MenuButton", "OptionButton"):
        t.p("%s/styles/normal" % tipo, b_normal)
        t.p("%s/styles/hover" % tipo, b_hover)
        t.p("%s/styles/pressed" % tipo, b_pulsado)
        t.p("%s/styles/disabled" % tipo, b_desact)
        t.p("%s/styles/focus" % tipo, foco)
    for tipo in ("Button", "MenuButton", "OptionButton", "CheckBox", "CheckButton"):
        t.p("%s/colors/font_color" % tipo, color("texto"))
        t.p("%s/colors/font_hover_color" % tipo, color("texto"))
        t.p("%s/colors/font_pressed_color" % tipo, color("texto"))
        t.p("%s/colors/font_hover_pressed_color" % tipo, color("texto"))
        t.p("%s/colors/font_focus_color" % tipo, color("texto"))
        t.p("%s/colors/font_disabled_color" % tipo, color("texto_desactivado"))
        t.p("%s/constants/h_separation" % tipo, 4)
    t.p("Button/styles/hover_pressed", b_pulsado)
    for estilo in ("normal_mirrored", "hover_mirrored", "pressed_mirrored", "disabled_mirrored"):
        t.p("OptionButton/styles/%s" % estilo, {"normal_mirrored": b_normal, "hover_mirrored": b_hover,
            "pressed_mirrored": b_pulsado, "disabled_mirrored": b_desact}[estilo])
    t.p("OptionButton/icons/arrow", t.textura("flecha_abajo"))
    t.p("OptionButton/constants/arrow_margin", 4)

    # Casillas e interruptores: sin caja, con un resalte al pasar por encima.
    c_normal = E("casilla", margen=(2, 1, 2, 1))
    c_hover = E("casilla_hover", fondo="superficie_hover", margen=(2, 1, 2, 1))
    for tipo in ("CheckBox", "CheckButton"):
        t.p("%s/styles/normal" % tipo, c_normal)
        t.p("%s/styles/pressed" % tipo, c_normal)
        t.p("%s/styles/disabled" % tipo, c_normal)
        t.p("%s/styles/hover" % tipo, c_hover)
        t.p("%s/styles/hover_pressed" % tipo, c_hover)
        t.p("%s/styles/focus" % tipo, foco)
    for estado in ("checked", "unchecked"):
        nombre = "casilla_si" if estado == "checked" else "casilla_no"
        radio = "radio_si" if estado == "checked" else "radio_no"
        t.p("CheckBox/icons/%s" % estado, t.textura(nombre))
        t.p("CheckBox/icons/%s_disabled" % estado, t.textura(nombre + "_desactivado"))
        t.p("CheckBox/icons/radio_%s" % estado, t.textura(radio))
        t.p("CheckBox/icons/radio_%s_disabled" % estado, t.textura(radio + "_desactivado"))
        t.p("PopupMenu/icons/%s" % estado, t.textura(nombre))
        t.p("PopupMenu/icons/%s_disabled" % estado, t.textura(nombre + "_desactivado"))
        t.p("PopupMenu/icons/radio_%s" % estado, t.textura(radio))
        t.p("PopupMenu/icons/radio_%s_disabled" % estado, t.textura(radio + "_desactivado"))
        sw = "interruptor_si" if estado == "checked" else "interruptor_no"
        t.p("CheckButton/icons/%s" % estado, t.textura(sw))
        t.p("CheckButton/icons/%s_disabled" % estado, t.textura(sw + "_desactivado"))
        t.p("CheckButton/icons/%s_mirrored" % estado, t.textura(sw + "_espejo"))
        t.p("CheckButton/icons/%s_disabled_mirrored" % estado, t.textura(sw + "_espejo_desactivado"))

    # Menú emergente (el de los desplegables).
    t.p("PopupMenu/styles/panel", E("menu", fondo="superficie", borde="acento", margen=(2, 2, 2, 2)))
    t.p("PopupMenu/styles/hover", E("menu_hover", fondo="boton_pulsado", margen=(2, 1, 2, 1)))
    t.p("PopupMenu/styles/separator", E("menu_separador", linea=P["borde"], margen=(0, 2, 0, 2)))
    t.p("PopupMenu/styles/labeled_separator_left", E("menu_separador", linea=P["borde"]))
    t.p("PopupMenu/styles/labeled_separator_right", E("menu_separador", linea=P["borde"]))
    t.p("PopupMenu/colors/font_color", color("texto"))
    t.p("PopupMenu/colors/font_hover_color", color("texto"))
    t.p("PopupMenu/colors/font_disabled_color", color("texto_desactivado"))
    t.p("PopupMenu/colors/font_accelerator_color", color("texto_tenue"))
    t.p("PopupMenu/colors/font_separator_color", color("texto_tenue"))
    t.p("PopupMenu/constants/v_separation", 2)
    t.p("PopupMenu/constants/h_separation", 4)
    t.p("PopupMenu/icons/submenu", t.textura("flecha_derecha"))
    t.p("PopupMenu/icons/submenu_mirrored", t.textura("flecha_izquierda"))

    # Campos de texto.
    campo = E("campo", fondo="superficie", borde="borde", margen=(4, 2, 4, 2))
    campo_foco = E("campo_foco", fondo="superficie", borde="acento", margen=(4, 2, 4, 2))
    campo_solo = E("campo_lectura", fondo="fondo", borde="borde", margen=(4, 2, 4, 2))
    for tipo in ("LineEdit", "TextEdit"):
        t.p("%s/styles/normal" % tipo, campo)
        t.p("%s/styles/focus" % tipo, campo_foco)
        t.p("%s/styles/read_only" % tipo, campo_solo)
        t.p("%s/colors/font_color" % tipo, color("texto"))
        t.p("%s/colors/font_selected_color" % tipo, color("texto"))
        t.p("%s/colors/font_placeholder_color" % tipo, color("texto_desactivado"))
        t.p("%s/colors/font_readonly_color" % tipo if tipo == "TextEdit" else "%s/colors/font_uneditable_color" % tipo,
            color("texto_tenue"))
        t.p("%s/colors/caret_color" % tipo, color("acento"))
        t.p("%s/colors/selection_color" % tipo, color("acento_suave"))
    t.p("LineEdit/constants/caret_width", 1)
    # El campo de dentro de un SpinBox (Godot le pone esta variante): como un LineEdit del tema.
    t.variante("SpinBoxInnerLineEdit", "LineEdit")
    t.p("SpinBoxInnerLineEdit/styles/normal", campo)
    t.p("SpinBoxInnerLineEdit/styles/focus", campo_foco)
    t.p("SpinBoxInnerLineEdit/styles/read_only", campo_solo)

    # SpinBox: el campo es un LineEdit (arriba); los botones, dos flechas.
    for lado in ("up", "down"):
        flecha = "flecha_arriba" if lado == "up" else "flecha_abajo"
        t.p("SpinBox/icons/%s" % lado, t.textura(flecha))
        t.p("SpinBox/icons/%s_hover" % lado, t.textura(flecha + "_hover"))
        t.p("SpinBox/icons/%s_pressed" % lado, t.textura(flecha + "_hover"))
        t.p("SpinBox/icons/%s_disabled" % lado, t.textura(flecha + "_desactivado"))
        t.p("SpinBox/styles/%s_background" % lado, E("spin_boton", fondo="boton", borde="borde", margen=(0, 0, 0, 0)))
        t.p("SpinBox/styles/%s_background_hovered" % lado, E("spin_boton_hover", fondo="boton_hover", borde="borde_claro", margen=(0, 0, 0, 0)))
        t.p("SpinBox/styles/%s_background_pressed" % lado, E("spin_boton_pulsado", fondo="boton_pulsado", borde="acento", margen=(0, 0, 0, 0)))
        t.p("SpinBox/styles/%s_background_disabled" % lado, E("spin_boton_desactivado", fondo="fondo", borde="borde", margen=(0, 0, 0, 0)))
    t.p("SpinBox/styles/field_and_buttons_separator", vacio)
    t.p("SpinBox/styles/up_down_buttons_separator", vacio)
    t.p("SpinBox/constants/buttons_width", 11)
    t.p("SpinBox/constants/field_and_buttons_separation", 1)
    t.p("SpinBox/constants/buttons_vertical_separation", 0)
    t.p("SpinBox/constants/set_min_buttons_width_from_icons", 0)

    # Deslizadores.
    for tipo in ("HSlider", "VSlider"):
        t.p("%s/styles/slider" % tipo, E("deslizador", fondo="superficie", borde="borde", margen=(0, 2, 0, 2)))
        t.p("%s/styles/grabber_area" % tipo, E("deslizador_lleno", fondo="boton_pulsado", margen=(0, 2, 0, 2)))
        t.p("%s/styles/grabber_area_highlight" % tipo, E("deslizador_lleno_hover", fondo="acento", margen=(0, 2, 0, 2)))
        t.p("%s/icons/grabber" % tipo, t.textura("tirador"))
        t.p("%s/icons/grabber_highlight" % tipo, t.textura("tirador_hover"))
        t.p("%s/icons/grabber_disabled" % tipo, t.textura("tirador_desactivado"))
        t.p("%s/icons/tick" % tipo, t.textura("marca"))

    # Barras de desplazamiento: finas, sin flechas.
    for tipo in ("HScrollBar", "VScrollBar"):
        t.p("%s/styles/scroll" % tipo, E("barra", fondo="superficie", margen=(2, 2, 2, 2)))
        t.p("%s/styles/scroll_focus" % tipo, E("barra", fondo="superficie"))
        t.p("%s/styles/grabber" % tipo, E("barra_tirador", fondo="borde", margen=(2, 2, 2, 2)))
        t.p("%s/styles/grabber_highlight" % tipo, E("barra_tirador_hover", fondo="borde_claro", margen=(2, 2, 2, 2)))
        t.p("%s/styles/grabber_pressed" % tipo, E("barra_tirador_pulsado", fondo="acento", margen=(2, 2, 2, 2)))

    # Listas.
    t.p("ItemList/styles/panel", E("lista", fondo="superficie", borde="borde", margen=(2, 2, 2, 2)))
    t.p("ItemList/styles/focus", E("foco", borde="acento"))
    t.p("ItemList/styles/hovered", E("lista_hover", fondo="superficie_hover", margen=(2, 1, 2, 1)))
    sel = E("lista_elegido", fondo="boton_pulsado", margen=(2, 1, 2, 1))
    t.p("ItemList/styles/selected", sel)
    t.p("ItemList/styles/selected_focus", sel)
    t.p("ItemList/styles/hovered_selected", sel)
    t.p("ItemList/styles/hovered_selected_focus", sel)
    t.p("ItemList/styles/cursor", E("lista_cursor", borde="acento", margen=(0, 0, 0, 0)))
    t.p("ItemList/styles/cursor_unfocused", E("lista_cursor_sin_foco", borde="borde_claro", margen=(0, 0, 0, 0)))
    t.p("ItemList/colors/font_color", color("texto"))
    t.p("ItemList/colors/font_hovered_color", color("texto"))
    t.p("ItemList/colors/font_selected_color", color("texto"))
    t.p("ItemList/colors/font_hovered_selected_color", color("texto"))
    t.p("ItemList/colors/guide_color", color((0.22, 0.32, 0.50, 0.4)))
    t.p("ItemList/constants/v_separation", 2)
    t.p("ItemList/constants/h_separation", 4)

    # Pestañas.
    pest = E("pestana", fondo="superficie", borde="borde", ancho=(1, 1, 1, 0), margen=(6, 2, 6, 2))
    pest_hover = E("pestana_hover", fondo="superficie_hover", borde="borde_claro", ancho=(1, 1, 1, 0), margen=(6, 2, 6, 2))
    pest_sel = E("pestana_elegida", fondo="boton_pulsado", borde="acento", ancho=(1, 2, 1, 0), margen=(6, 2, 6, 2))
    pest_desact = E("pestana_desactivada", fondo="fondo", borde="borde", ancho=(1, 1, 1, 0), margen=(6, 2, 6, 2))
    for tipo in ("TabContainer", "TabBar"):
        t.p("%s/styles/tab_unselected" % tipo, pest)
        t.p("%s/styles/tab_hovered" % tipo, pest_hover)
        t.p("%s/styles/tab_selected" % tipo, pest_sel)
        t.p("%s/styles/tab_disabled" % tipo, pest_desact)
        t.p("%s/styles/tab_focus" % tipo, foco)
        t.p("%s/colors/font_selected_color" % tipo, color("texto"))
        t.p("%s/colors/font_hovered_color" % tipo, color("texto"))
        t.p("%s/colors/font_unselected_color" % tipo, color("texto_tenue"))
        t.p("%s/colors/font_disabled_color" % tipo, color("texto_desactivado"))
        t.p("%s/icons/increment" % tipo, t.textura("flecha_derecha"))
        t.p("%s/icons/increment_highlight" % tipo, t.textura("flecha_derecha_hover"))
        t.p("%s/icons/decrement" % tipo, t.textura("flecha_izquierda"))
        t.p("%s/icons/decrement_highlight" % tipo, t.textura("flecha_izquierda_hover"))
    t.p("TabContainer/styles/panel", E("pestanas_panel", fondo=(0, 0, 0, 0.18), borde="acento", ancho=(0, 1, 0, 0), margen=(4, 4, 4, 2)))
    t.p("TabContainer/styles/tabbar_background", vacio)
    t.p("TabContainer/icons/menu", t.textura("flecha_abajo"))
    t.p("TabContainer/icons/menu_highlight", t.textura("flecha_abajo_hover"))
    t.p("TabContainer/constants/side_margin", 0)
    t.p("TabBar/constants/h_separation", 2)

    # Barra de progreso.
    t.p("ProgressBar/styles/background", E("progreso", fondo="superficie", borde="borde", margen=(1, 1, 1, 1)))
    t.p("ProgressBar/styles/fill", E("progreso_lleno", fondo="acento", margen=(1, 1, 1, 1)))
    t.p("ProgressBar/colors/font_color", color("texto"))

    # --- Variantes (theme_type_variation) ---
    # Ventana de herramienta (el menú de depuración): fondo oscuro y borde naranja de herramienta.
    t.variante("PanelHerramienta", "PanelContainer")
    t.p("PanelHerramienta/styles/panel", E("panel_herramienta", fondo="fondo", borde="herramienta", ancho=(2, 2, 2, 2), margen=(6, 4, 6, 4)))
    t.variante("TituloHerramienta", "Label")
    t.p("TituloHerramienta/colors/font_color", color("herramienta"))
    t.p("TituloHerramienta/font_sizes/font_size", TITULO_TAMANO)
    t.variante("EtiquetaTenue", "Label")
    t.p("EtiquetaTenue/colors/font_color", color("texto_tenue"))
    t.variante("EtiquetaEstado", "Label")
    t.p("EtiquetaEstado/colors/font_color", color("estado"))
    # Botón de la acción principal (Comenzar combate, Añadir...): relleno de acento.
    t.variante("BotonPrincipal", "Button")
    t.p("BotonPrincipal/styles/normal", E("boton_principal", fondo="boton_pulsado", borde="acento", margen=(6, 2, 6, 2)))
    t.p("BotonPrincipal/styles/hover", E("boton_principal_hover", fondo="acento", borde="texto", margen=(6, 2, 6, 2)))
    # Interruptor de una rejilla (climas, estaciones): marcado = acento.
    t.variante("BotonAlternar", "Button")
    t.p("BotonAlternar/styles/pressed", E("boton_alternar_pulsado", fondo="acento", borde="texto", margen=(6, 2, 6, 2)))
    t.p("BotonAlternar/styles/hover_pressed", E("boton_alternar_pulsado", fondo="acento", borde="texto"))
    # Panel de mensaje de la DS (tienda, guardar) y su texto.
    t.variante("PanelMensaje", "PanelContainer")
    t.p("PanelMensaje/styles/panel", E("panel_mensaje", fondo="mensaje_fondo", borde="mensaje_borde", ancho=(2, 2, 2, 2), margen=(6, 4, 6, 4)))
    t.variante("EtiquetaMensaje", "Label")
    t.p("EtiquetaMensaje/colors/font_color", color("mensaje_texto"))
    return t


def main():
    iconos()
    os.makedirs(os.path.dirname(TEMA), exist_ok=True)
    with open(TEMA, "w", encoding="utf-8") as f:
        f.write(tema().texto())
    print("Tema:", os.path.relpath(TEMA, RAIZ))
    print("Iconos:", os.path.relpath(ICONOS, RAIZ), len(os.listdir(ICONOS)))


if __name__ == "__main__":
    main()
