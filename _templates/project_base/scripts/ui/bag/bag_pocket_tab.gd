class_name BagPocketTab
extends PanelContainer
## Pestaña de un bolsillo de la mochila (scenes/ui/bag/bag_pocket_tab.tscn). Sustituible con
## BagScreen.pocket_tab_scene (cualquier escena con setup()).

@export var normal_style: StyleBox
@export var selected_style: StyleBox
@export var text_color := Color(0.8, 0.86, 0.92)
@export var selected_text_color := Color(0.35, 0.75, 1.0)

@onready var _icon: TextureRect = %Icon
@onready var _label: Label = %Label


func setup(pocket_name: String, icon: Texture2D, selected: bool) -> void:
	if not is_node_ready():
		await ready
	add_theme_stylebox_override("panel", selected_style if selected and selected_style else normal_style)
	_icon.texture = icon
	_icon.visible = icon != null
	_label.text = pocket_name.to_upper()
	_label.add_theme_color_override("font_color", selected_text_color if selected else text_color)
