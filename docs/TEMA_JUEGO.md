# Tema del juego (`themes/juego.tres`)

El juego de la plantilla tiene un **tema de Godot** para los menús de herramientas (el menú de
depuración, F6 o Start > DEBUG) y los paneles internos que se construyen por código (la tienda y
la pantalla de guardar). Antes, esos menús usaban los controles por defecto de Godot (botones
grises, letra suavizada, casillas y desplegables del editor); ahora siguen la estética del juego:
pixel art a 640×360, sin suavizado, la letra de la DS (`fonts/power_clear.ttf`) y la paleta azul
marino de la mochila y el PC.

Las pantallas diseñadas a mano (mochila, PC, Pokédex, menú de inicio, opciones, combate,
presentación...) llevan su propio estilo en sus escenas y **no** usan este tema.

## Dónde está

| Qué | Dónde (en el proyecto) |
|---|---|
| El tema | `themes/juego.tres` |
| Sus iconos (casillas, interruptores, flechas, tirador del deslizador) | `graphics/ui/theme/*.png` |
| Cómo se carga y se aplica | `scripts/ui/common/game_theme.gd` (`GameTheme`) |
| Quién lo usa | `scripts/ui/debug/debug_menu.gd`, `scripts/ui/shop/shop_screen.gd`, `scripts/ui/save/save_screen.gd` |

En Nova, el tema y los iconos los genera `tools/rpg/build_game_theme.py` (la paleta y las medidas
están al principio del archivo). Prueba: `tests/test_game_theme.tscn`.

## Qué estiliza

Todos los controles que usan las herramientas: `Button`, `MenuButton`, `OptionButton` y su
`PopupMenu`, `CheckBox`, `CheckButton`, `LineEdit`, `TextEdit`, `SpinBox` (y su campo,
`SpinBoxInnerLineEdit`), `HSlider`/`VSlider`, `HScrollBar`/`VScrollBar`, `ItemList`,
`TabContainer`/`TabBar`, `Panel`/`PanelContainer`, `ScrollContainer`, `ProgressBar`, separadores,
`Label`, `RichTextLabel` y los tooltips (`TooltipPanel`, `TooltipLabel`).

- **Sin suavizado:** los `StyleBoxFlat` tienen `anti_aliasing = false` y esquinas rectas; los iconos
  son PNG dibujados en píxeles (el proyecto filtra con *nearest*).
- **La letra:** `default_font` es `fonts/power_clear.ttf` a 13 (`default_font_size`), el tamaño al
  que se ve nítida (16 también). `GameTheme.get_theme()` la deja sin suavizado, sin *hinting* y sin
  posicionamiento de subpíxel al cargarla, como hace el HUD de combate.

## Variantes (`theme_type_variation`)

| Variante | Tipo base | Para qué |
|---|---|---|
| `PanelHerramienta` | `PanelContainer` | La ventana de una herramienta (el menú de depuración): fondo oscuro y borde naranja |
| `TituloHerramienta` | `Label` | El título de la herramienta («DEBUG»), naranja y a 16 |
| `EtiquetaTenue` | `Label` | Explicaciones y texto secundario |
| `EtiquetaEstado` | `Label` | La línea de estado («Añadido: ...»), en verde |
| `BotonPrincipal` | `Button` | La acción principal de una pestaña («Comenzar combate», «Añadir a la mochila») |
| `BotonAlternar` | `Button` | Botones de una rejilla que se quedan marcados (climas, estaciones) |
| `PanelMensaje` | `PanelContainer` | La caja blanca de la DS (tienda, guardar) |
| `EtiquetaMensaje` | `Label` | El texto oscuro de `PanelMensaje` |

Las constantes están en `GameTheme` (`GameTheme.TITULO`, `GameTheme.PANEL_MENSAJE`...).

## Usarlo en un menú nuevo

```gdscript
func _ready() -> void:
	GameTheme.apply(self)                      # este control y todos sus hijos
	var titulo := Label.new()
	titulo.theme_type_variation = GameTheme.TITULO
```

Si el menú está en un `CanvasLayer`, aplícalo al primer `Control` (el tema no pasa de un
`CanvasLayer` a sus hijos). Los menús emergentes (`PopupMenu` de un `OptionButton`, tooltips)
heredan el tema del control que los abre. No pongas tamaños ni colores sueltos
(`add_theme_font_size_override`...): usa una variante o crea una.

## Cambiarlo en un fangame

Cada proyecto tiene su copia, así que se cambia allí sin tocar Nova:
- **Colores, bordes, márgenes, tamaño de letra y variantes:** abre `themes/juego.tres` en el
  editor de Godot (panel *Tema*). Las variantes nuevas se añaden ahí con su *tipo base*.
- **Iconos:** sustituye los PNG de `graphics/ui/theme/` (mismo nombre).
- **Otra letra:** cambia `default_font` del tema (se le quita el suavizado si es un `FontFile`).
- **Otro tema entero:** cambia `GameTheme.PATH` o asigna `GameTheme.override = load("res://mi_tema.tres")`
  antes de abrir los menús.

## Cambiarlo en la plantilla (Nova)

Edita `tools/rpg/build_game_theme.py` (`PALETA`, `FUENTE_TAMANO`, los dibujos de los iconos, la
función `tema()`), lánzalo y regenera la plantilla:

```
python3 tools/rpg/build_game_theme.py
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

No edites `_templates/project_base/themes/juego.tres` a mano: la herramienta lo pisa.
