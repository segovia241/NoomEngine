class_name RpgStartMenu
extends CanvasLayer
## Menú de Start del overworld (start_menu.c de pokeemerald, simplificado): ventana arriba a la
## derecha con una flecha; arriba/abajo mueven (con vuelta), A elige, B o Start cierran.
## RpgMap lo abre al pulsar Start (ProcessPlayerFieldInput) y emite `start_menu_selected`.

signal selected(index: int, label: String)
signal closed

var items: PackedStringArray = []
var cursor: int = 0
var _panel: PanelContainer
var _box: VBoxContainer
var _labels: Array[Label] = []
var _open: bool = false
## El Start que abre el menú no debe cerrarlo en el mismo fotograma.
var _just_opened: bool = false


func _ready() -> void:
	layer = 11
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.97)
	style.border_color = Color(0.29, 0.39, 0.53)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(6)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.anchor_left = 1.0
	_panel.anchor_right = 1.0
	_panel.offset_right = -4
	_panel.offset_top = 4
	_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(_panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 2)
	_panel.add_child(_box)
	_panel.visible = false


func is_open() -> bool:
	return _open


func open(entries: PackedStringArray) -> void:
	items = entries
	for l in _labels:
		l.queue_free()
	_labels.clear()
	for e in items:
		var l := Label.new()
		l.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
		l.add_theme_font_size_override("font_size", 10)
		_box.add_child(l)
		_labels.append(l)
	_open = true
	_just_opened = true
	_panel.visible = true
	_refresh()


func close() -> void:
	_open = false
	_panel.visible = false
	closed.emit()


func _refresh() -> void:
	for i in _labels.size():
		_labels[i].text = ("▶ " if i == cursor else "   ") + items[i]


## Un fotograma con los botones recién pulsados (máscaras de RpgInput).
func update(new_keys: int) -> void:
	if not _open or items.is_empty():
		return
	if _just_opened:
		_just_opened = false
		return
	if new_keys & RpgInput.UP:
		cursor = (cursor - 1 + items.size()) % items.size()
		_refresh()
	elif new_keys & RpgInput.DOWN:
		cursor = (cursor + 1) % items.size()
		_refresh()
	elif new_keys & RpgInput.A:
		var i := cursor
		close()
		selected.emit(i, items[i])
	elif new_keys & (RpgInput.B | RpgInput.START):
		close()
