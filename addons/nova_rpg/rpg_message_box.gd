class_name RpgMessageBox
extends CanvasLayer
## Caja de mensajes del RPG base (msgbox de los scripts): muestra el texto abajo de la
## pantalla, letra a letra, y se cierra con A o B. Un párrafo en blanco ("\n\n") separa páginas.
## La velocidad es la de Opciones (GameSettings: 1, 2 o 4 letras por fotograma).
##
## Con `hold` (show_message(texto, true), el «message» de los scripts) la última página no se
## cierra con A: se queda escrita (is_printed) hasta close(), para preguntar Sí/No debajo.

signal closed

var _panel: PanelContainer
var _label: Label
var _pages: PackedStringArray = []
var _page: int = 0
var _shown: int = 0
var _open: bool = false
var _hold := false


func _ready() -> void:
	layer = 10
	_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.97, 0.97, 0.97)
	style.border_color = Color(0.29, 0.39, 0.53)
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(6)
	_panel.add_theme_stylebox_override("panel", style)
	_panel.anchor_left = 0.0
	_panel.anchor_right = 1.0
	_panel.anchor_top = 1.0
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 4
	_panel.offset_right = -4
	_panel.offset_top = -52
	_panel.offset_bottom = -4
	add_child(_panel)
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.add_theme_color_override("font_color", Color(0.25, 0.25, 0.25))
	_label.add_theme_font_size_override("font_size", 10)
	_panel.add_child(_label)
	_panel.visible = false


func is_open() -> bool:
	return _open


func show_message(text: String, hold := false) -> void:
	_hold = hold
	_pages = text.split("\n\n")
	_page = 0
	_shown = 0
	_open = true
	_panel.visible = true
	_label.text = ""


## Un fotograma (lo llama RpgMap.step con los botones recién pulsados).
func update(new_keys: int) -> void:
	if not _open:
		return
	var page := _pages[_page]
	if _shown < page.length():
		_shown = mini(page.length(), _shown + GameSettings.text_chars_per_tick())
		if new_keys & (RpgInput.A | RpgInput.B):
			_shown = page.length()
		_label.text = page.substr(0, _shown)
		return
	if _hold and _page >= _pages.size() - 1:
		return   # última página escrita: espera a close()
	if new_keys & (RpgInput.A | RpgInput.B):
		_page += 1
		if _page >= _pages.size():
			_open = false
			_panel.visible = false
			closed.emit()
		else:
			_shown = 0
			_label.text = ""


## ¿Mensaje retenido (hold)?
func is_holding() -> bool:
	return _open and _hold


## ¿Ya se ha escrito entero (la última página)? (waitmessage)
func is_printed() -> bool:
	return _open and _page >= _pages.size() - 1 and _shown >= _pages[_page].length()


## Cierra el mensaje (closemessage, o al soltar un script).
func close() -> void:
	if not _open:
		return
	_open = false
	_hold = false
	_panel.visible = false
	closed.emit()
