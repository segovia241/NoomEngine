class_name PksChoiceBox
extends CanvasLayer
## Caja de elección de los scripts (yesnobox, multichoice, MSGBOX_YESNO): una lista con cursor a
## la derecha, encima de la caja de mensajes, como la de Sí/No de pokeemerald. ↑/↓ mueven, A
## elige y B cancela. La maneja PksScriptContext con las teclas del mapa (update).

## Opción elegida; -1 mientras se elige; `cancel_value` si se pulsa B (y se puede).
var result := -1
var options: PackedStringArray = []
var cursor := 0
var can_cancel := true
var cancel_value := 127   # MULTI_B_PRESSED

var _panel: PanelContainer
var _labels: Array[Label] = []


func _init(opts: PackedStringArray, default_cursor := 0, cancellable := true, on_cancel := 127) -> void:
	options = opts
	cursor = clampi(default_cursor, 0, maxi(0, opts.size() - 1))
	can_cancel = cancellable
	cancel_value = on_cancel
	layer = 11


func _ready() -> void:
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.97)
	style.border_color = Color(0.29, 0.39, 0.53)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(5)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.offset_right = -4
	_panel.offset_bottom = -56
	add_child(_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	_panel.add_child(box)
	for o in options:
		var l := Label.new()
		l.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
		l.add_theme_font_size_override("font_size", 10)
		box.add_child(l)
		_labels.append(l)
	_refresh()


func _refresh() -> void:
	for i in _labels.size():
		_labels[i].text = ("▶ " if i == cursor else "   ") + options[i]


## Un fotograma con los botones recién pulsados. Devuelve true al elegir.
func update(new_keys: int) -> bool:
	if result >= 0:
		return true
	if new_keys & RpgInput.UP and options.size() > 0:
		cursor = (cursor - 1 + options.size()) % options.size()
		_refresh()
	elif new_keys & RpgInput.DOWN and options.size() > 0:
		cursor = (cursor + 1) % options.size()
		_refresh()
	elif new_keys & RpgInput.A:
		result = cursor
	elif new_keys & RpgInput.B and can_cancel:
		result = cancel_value
	return result >= 0
