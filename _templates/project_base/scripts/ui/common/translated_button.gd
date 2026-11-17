@tool
class_name TranslatedButton
extends Button
## Botón reutilizable con el texto del CSV de idiomas (res://translations/nova.csv): `text_key` es
## la clave («STORAGE_MOVE») y `text_args` lo que sustituye a los %s / %d. Cambia solo al cambiar
## de idioma. Para menús manejados con el mando, `highlighted` lo marca como elegido con
## `highlight_style` (sin necesitar el foco).
##
##   var b: TranslatedButton = preload("res://scenes/ui/common/translated_button.tscn").instantiate()
##   b.text_key = "STORAGE_RELEASE"
##   b.highlighted = true

## Pulsado con A desde un menú de mando (también emite `pressed`).
signal activated(key: String)

@export var text_key := "":
	set(v):
		text_key = v
		_refresh()
@export var text_args: Array = []:
	set(v):
		text_args = v
		_refresh()
## Elegido por el cursor del menú.
@export var highlighted := false:
	set(v):
		highlighted = v
		_apply_style()
## Estilo cuando está elegido (vacío = el «hover» del tema).
@export var highlight_style: StyleBox
## Estilo normal (vacío = el del tema).
@export var normal_style: StyleBox
@export var highlight_font_color := Color(1, 1, 1)
@export var normal_font_color := Color(0.85, 0.88, 0.95)


func _ready() -> void:
	if not Engine.is_editor_hint():
		NovaLanguage.ensure()
	pressed.connect(func() -> void: activated.emit(text_key))
	_refresh()
	_apply_style()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		_refresh()


func _refresh() -> void:
	if text_key.is_empty():
		return
	var t := tr(text_key)
	if not text_args.is_empty() and t.contains("%"):
		t = t % text_args
	text = t


func _apply_style() -> void:
	var s: StyleBox = highlight_style if highlighted else normal_style
	if highlighted and s == null:
		s = get_theme_stylebox("hover")
	if s != null:
		add_theme_stylebox_override("normal", s)
	else:
		remove_theme_stylebox_override("normal")
	add_theme_color_override("font_color", highlight_font_color if highlighted else normal_font_color)


## Lo pulsa desde un menú de mando.
func activate() -> void:
	pressed.emit()
