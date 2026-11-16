class_name BagItemRow
extends PanelContainer
## Una fila de la lista de objetos de la mochila. Es una escena propia
## (scenes/ui/bag/bag_item_row.tscn): se puede cambiar su aspecto o sustituirla por otra con el
## mismo método setup() (BagScreen.item_row_scene).

## Fondo de la fila normal y de la seleccionada.
@export var normal_style: StyleBox
@export var selected_style: StyleBox
@export var text_color := Color(0.12, 0.16, 0.22)
@export var selected_text_color := Color(0.95, 0.97, 1.0)
@export var disabled_text_color := Color(0.55, 0.58, 0.62)

@onready var _cursor: Label = %Cursor
@onready var _icon: TextureRect = %Icon
@onready var _name: Label = %Name
@onready var _detail: Label = %Detail
@onready var _quantity: Label = %Quantity


## `info`: {"text", "detail", "quantity" (-1 = no se muestra), "icon", "selected", "enabled",
## "favorite", "registered"}. Una fila vacía (info vacío) se queda en blanco.
func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	var empty := info.is_empty()
	var selected := bool(info.get("selected", false))
	add_theme_stylebox_override("panel", selected_style if selected and selected_style else normal_style)
	var col := selected_text_color if selected else text_color
	if not bool(info.get("enabled", true)):
		col = disabled_text_color
	_cursor.text = "▶" if selected else ""
	_icon.texture = info.get("icon")
	_icon.modulate.a = 1.0 if not empty else 0.0
	var mark := ("★ " if info.get("favorite", false) else "") + ("◆ " if info.get("registered", false) else "")
	_name.text = mark + String(info.get("text", ""))
	_detail.text = String(info.get("detail", ""))
	var q := int(info.get("quantity", -1))
	_quantity.text = ("× %d" % q) if q >= 0 else ""
	for l in [_name, _detail, _quantity]:
		l.add_theme_color_override("font_color", col)
