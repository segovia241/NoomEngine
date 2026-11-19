class_name NameInputScreen
extends CanvasLayer
## Escribir un nombre (name_input.c de B2W2, simplificado): el del jugador al empezar y el mote de
## un Pokémon. Una cuadrícula de letras con el cursor: ↑↓←→ mueven, A escribe, B borra la última
## letra, Select cambia de página (MAYÚSCULAS, minúsculas, números y signos) y Start acepta. Las
## casillas BORRAR y OK del final de la página hacen lo mismo con A.
##
##   var s := NameInputScreen.open_overlay(self, "¿Cómo te llamas?", 10, "Jugador")
##   s.finished.connect(func(name: String): ...)
##
## Si se acepta con el nombre vacío se devuelve `default_name`.

signal finished(name: String)

const COLUMNS := 10
const PAGES := [
	"ABCDEFGHIJKLMNÑOPQRSTUVWXYZ",
	"abcdefghijklmnñopqrstuvwxyz",
	"0123456789áéíóúüÁÉÍÓÚÜ.,!?¡¿-'",
]
const PAGE_NAMES := ["MAYÚSCULAS", "minúsculas", "NÚMEROS Y SIGNOS"]
const CELL_BACK := "BORRAR"
const CELL_OK := "OK"

var title := ""
var max_length := 10
var default_name := ""
var text := ""
var page := 0
var cursor := 0
var _prev := 0
var _hold := 0
var _done := false
var _title_label: Label
var _name_label: Label
var _grid_label: Label
var _page_label: Label


static func open_overlay(host: Node, prompt: String = "¿Cómo te llamas?", length: int = 10,
		default_text: String = "") -> NameInputScreen:
	var s := NameInputScreen.new()
	s.title = prompt
	s.max_length = length
	s.default_name = default_text
	host.add_child(s)
	return s


func _init() -> void:
	layer = 40


func _ready() -> void:
	RpgInput.ensure_actions()
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.12, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.97)
	style.border_color = Color(0.29, 0.39, 0.53)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	_title_label = _make_label(box)
	_name_label = _make_label(box)
	_name_label.add_theme_font_size_override("font_size", 14)
	_grid_label = _make_label(box)
	_page_label = _make_label(box)
	_prev = RpgInput.read_held()
	_refresh()


func _make_label(parent: Node) -> Label:
	var l := Label.new()
	l.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
	l.add_theme_font_size_override("font_size", 10)
	parent.add_child(l)
	return l


## Las casillas de la página: sus letras y, al final, BORRAR y OK.
func cells() -> Array[String]:
	var out: Array[String] = []
	for ch in PAGES[page]:
		out.append(ch)
	out.append(CELL_BACK)
	out.append(CELL_OK)
	return out


func _refresh() -> void:
	_title_label.text = title
	var shown := text
	for i in max_length - text.length():
		shown += "_"
	_name_label.text = " ".join(shown.split(""))
	var c := cells()
	var out := ""
	for i in c.size():
		var cell := c[i]
		var sel := i == cursor
		out += ("[%s]" % cell) if sel else (" %s " % cell)
		if (i + 1) % COLUMNS == 0 or i == c.size() - 1:
			out += "\n"
		else:
			out += " "
	_grid_label.text = out.strip_edges()
	_page_label.text = "Select: %s   B: borrar   Start: aceptar" % PAGE_NAMES[page]


func _physics_process(_d: float) -> void:
	if _done:
		return
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	var dirs := RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT
	if held & dirs and held == _prev:
		_hold += 1
		if _hold > 14 and (_hold - 14) % 4 == 0:
			keys |= held & dirs
	else:
		_hold = 0
	_prev = held
	if keys == 0:
		return
	press(keys)


## Un fotograma con los botones recién pulsados (máscaras de RpgInput); también lo usan las pruebas.
func press(keys: int) -> void:
	var n := cells().size()
	if keys & RpgInput.RIGHT:
		cursor = (cursor + 1) % n
	elif keys & RpgInput.LEFT:
		cursor = (cursor - 1 + n) % n
	elif keys & RpgInput.DOWN:
		cursor = cursor + COLUMNS if cursor + COLUMNS < n else cursor % COLUMNS
	elif keys & RpgInput.UP:
		cursor = cursor - COLUMNS if cursor >= COLUMNS else mini(n - 1, ((n - 1) / COLUMNS) * COLUMNS + cursor % COLUMNS)
	elif keys & RpgInput.SELECT:
		page = (page + 1) % PAGES.size()
		cursor = mini(cursor, cells().size() - 1)
	elif keys & RpgInput.B:
		_erase()
	elif keys & RpgInput.START:
		_accept()
		return
	elif keys & RpgInput.A:
		var cell := cells()[cursor]
		if cell == CELL_BACK:
			_erase()
		elif cell == CELL_OK:
			_accept()
			return
		elif text.length() < max_length:
			text += cell
	_refresh()


func _erase() -> void:
	text = text.left(maxi(0, text.length() - 1))


func _accept() -> void:
	_done = true
	var result := text.strip_edges()
	if result.is_empty():
		result = default_name
	finished.emit(result)
	queue_free()
