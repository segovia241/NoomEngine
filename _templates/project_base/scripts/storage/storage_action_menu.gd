@tool
class_name StorageActionMenu
extends PanelContainer
## Menú de acciones del PC (scenes/storage/storage_action_menu.tscn): una lista de botones
## TranslatedButton (la escena `button_scene`) con las claves del CSV que se le den. Se maneja con
## el mando (move / current) desde StorageScreen, o con el ratón.
##   menu.open(["STORAGE_MOVE", "STORAGE_SUMMARY", "STORAGE_CANCEL"], "STORAGE_WHAT", ["Pikachu"])

signal chosen(key: String)
signal canceled

@export var button_scene: PackedScene = preload("res://scenes/ui/common/translated_button.tscn")

var keys: Array = []
var cursor := 0
var _buttons: Array[TranslatedButton] = []


## Pone las opciones (claves del CSV). `title_key`/`title_args`: texto de arriba (opcional).
func open(option_keys: Array, title_key: String = "", title_args: Array = []) -> void:
	keys = option_keys.duplicate()
	cursor = 0
	var box: VBoxContainer = %Options
	for b in _buttons:
		b.queue_free()
	_buttons.clear()
	for k in keys:
		var b: TranslatedButton = button_scene.instantiate()
		b.text_key = String(k)
		b.pressed.connect(func() -> void: chosen.emit(String(k)))
		box.add_child(b)
		_buttons.append(b)
	var title: Label = %Title
	title.visible = not title_key.is_empty()
	if not title_key.is_empty():
		var t := tr(title_key)
		title.text = t % title_args if not title_args.is_empty() and t.contains("%") else t
	_highlight()
	visible = true


func close() -> void:
	visible = false


func move(step: int) -> void:
	if keys.is_empty():
		return
	cursor = (cursor + step + keys.size()) % keys.size()
	_highlight()


func current() -> String:
	return String(keys[cursor]) if cursor >= 0 and cursor < keys.size() else ""


func _highlight() -> void:
	for i in _buttons.size():
		_buttons[i].highlighted = i == cursor
