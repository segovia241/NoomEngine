extends Button
class_name BattleSearchPicker
## Botón que abre una lista filtrable (especies, movimientos, objetos…). Las entradas son
## diccionarios {id, text, hint?, top?}: las marcadas con `top` salen primero (p. ej. los
## movimientos que la especie aprende) y `hint` se muestra en gris a la derecha.

signal picked(id: String)

const MAX_SHOWN := 400

var entries: Array = []
var empty_text: String = "(ninguno)"
var allow_empty: bool = true
var value: String = ""

var _popup: PopupPanel
var _filter: LineEdit
var _list: ItemList
var _shown: Array = []


func _init() -> void:
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	alignment = HORIZONTAL_ALIGNMENT_LEFT
	clip_text = true
	pressed.connect(_open)


func set_value(id: String, label: String = "") -> void:
	value = id
	text = label if not label.is_empty() else (id if not id.is_empty() else empty_text)


func _build_popup() -> void:
	_popup = PopupPanel.new()
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.13, 0.14, 0.16)
	bg.border_color = Color(0.35, 0.37, 0.42)
	bg.set_border_width_all(1)
	bg.set_content_margin_all(6)
	_popup.add_theme_stylebox_override("panel", bg)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(380, 420)
	_popup.add_child(v)
	_filter = LineEdit.new()
	_filter.placeholder_text = "Buscar…"
	_filter.clear_button_enabled = true
	_filter.text_changed.connect(func(_t: String) -> void: _refill())
	_filter.text_submitted.connect(func(_t: String) -> void:
		if not _shown.is_empty():
			_choose(0))
	v.add_child(_filter)
	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.item_activated.connect(_choose)
	_list.item_clicked.connect(func(i: int, _p: Vector2, _b: int) -> void: _choose(i))
	v.add_child(_list)
	add_child(_popup)


func _open() -> void:
	if _popup == null:
		_build_popup()
	_filter.text = ""
	_refill()
	var r := get_global_rect()
	_popup.popup(Rect2i(Vector2i(r.position + Vector2(0, r.size.y)), Vector2i(380, 420)))
	_filter.grab_focus()


func _refill() -> void:
	_list.clear()
	_shown = []
	var q := _filter.text.strip_edges().to_lower().replace(" ", "").replace("-", "")
	if allow_empty and q.is_empty():
		_shown.append({"id": "", "text": empty_text})
	var top: Array = []
	var rest: Array = []
	for e in entries:
		var d: Dictionary = e
		if not q.is_empty() and not String(d.get("key", d["text"])).contains(q):
			continue
		(top if d.get("top", false) else rest).append(d)
	for d in top + rest:
		if _shown.size() >= MAX_SHOWN:
			break
		_shown.append(d)
	for d in _shown:
		var t: String = d["text"]
		var other: bool = d.has("top") and not d["top"]
		if d.get("top", false):
			t = "✓ " + t
		if d.has("hint"):
			t += "    · " + String(d["hint"])
		var i := _list.add_item(t)
		if other:
			_list.set_item_custom_fg_color(i, Color(0.5, 0.5, 0.55))


func _choose(i: int) -> void:
	if i < 0 or i >= _shown.size():
		return
	var d: Dictionary = _shown[i]
	_popup.hide()
	set_value(d["id"], d["text"] if not String(d["id"]).is_empty() else "")
	picked.emit(d["id"])


## Clave de búsqueda normalizada para una entrada.
static func key_of(s: String) -> String:
	return s.to_lower().replace(" ", "").replace("-", "")
