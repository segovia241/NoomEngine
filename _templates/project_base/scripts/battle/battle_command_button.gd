class_name BattleCommandButton
extends PanelContainer
## Botón del menú de combate (LUCHAR, MOCHILA, POKéMON, HUIR y los movimientos), con forma de
## paralelogramo: icono, texto y una flecha cuando está elegido. Escena plantilla:
## scenes/battle/battle_command_button.tscn. Sustituible por cualquier escena con setup(info).

@export var normal_style: StyleBox
@export var selected_style: StyleBox
@export var disabled_style: StyleBox
@export var text_color := Color(0.88, 0.93, 1.0)
@export var selected_text_color := Color(1, 1, 1)
@export var disabled_text_color := Color(0.45, 0.5, 0.6)

@onready var _arrow: Label = %Arrow
@onready var _icon: TextureRect = %Icon
@onready var _label: Label = %Label
@onready var _detail: Label = %Detail


## info: {text, icon (Texture2D), detail (p. ej. "PP 10/15"), selected, disabled}.
func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	var selected: bool = info.get("selected", false)
	var disabled: bool = info.get("disabled", false)
	add_theme_stylebox_override("panel", disabled_style if disabled and disabled_style else (selected_style if selected else normal_style))
	_label.text = String(info.get("text", ""))
	var col := disabled_text_color if disabled else (selected_text_color if selected else text_color)
	_label.add_theme_color_override("font_color", col)
	_detail.text = String(info.get("detail", ""))
	_detail.visible = not _detail.text.is_empty()
	_detail.add_theme_color_override("font_color", col)
	var icon: Texture2D = info.get("icon", null)
	_icon.texture = icon
	_icon.visible = icon != null
	_arrow.modulate.a = 1.0 if selected else 0.0
