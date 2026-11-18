class_name StartMenuItem
extends Control
## Una opción del menú de inicio (scenes/system/start_menu/start_menu_item.tscn): un marco con
## sus tres estados de B2W2 (normal, con el cursor y el parpadeo al elegirla; pokebw2
## src/ov162/startmenu.c, ITEM_PALETTE_*) y el texto. Para otra forma de opción, una escena
## con este script (o uno que lo extienda, como StartMenuContinueItem) y sus nodos:
##   %Frame  TextureRect del marco
##   %Label  Label del texto
##   %New    (opcional) la marca de novedad

@export var frame_normal: Texture2D
@export var frame_cursor: Texture2D
@export var frame_blink: Texture2D

var entry: StartMenuEntry
var menu: Node
var selected := false


## La prepara para su opción (la llama StartMenu al montar la lista).
func setup(menu_entry: StartMenuEntry, owner_menu: Node) -> void:
	entry = menu_entry
	menu = owner_menu
	refresh()
	set_selected(false)


## Vuelve a escribir los textos (al montar la lista y al cambiar de idioma).
func refresh() -> void:
	var label := get_node_or_null("%Label") as Label
	if label != null and entry != null:
		label.text = tr(entry.text)
	var new_mark := get_node_or_null("%New") as CanvasItem
	if new_mark != null:
		new_mark.visible = entry != null and entry.is_new


func set_selected(on: bool) -> void:
	selected = on
	_set_frame(frame_cursor if on else frame_normal)


## Un paso del parpadeo al elegirla (on = color de parpadeo).
func set_blink(on: bool) -> void:
	_set_frame(frame_blink if on else frame_cursor)


func _set_frame(tex: Texture2D) -> void:
	var frame := get_node_or_null("%Frame") as TextureRect
	if frame != null and tex != null:
		frame.texture = tex
