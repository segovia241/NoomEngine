@tool
class_name BattleCommandButton
extends Control
## Botón de la pantalla táctil del combate de B2W2 (LUCHAR, MOCHILA, POKéMON, HUIR, volver y los de
## sí / no y objetivos): la imagen de su placa (graphics/ui/battle/touch/, de
## tools/battle/build_b2w2_battle_ui.py, sin las letras de la versión americana) y el texto encima,
## con la fuente de B2W2 y su sombra. Todo se cambia en el inspector: imagen, texto, dónde va el texto,
## colores y el rectángulo que rodea el cursor de esquinas. Escena: scenes/battle/battle_command_button.tscn.
## Se pulsa con el ratón o el dedo (como la pantalla táctil): `pressed`.

signal pressed

## La placa del botón.
@export var texture: Texture2D:
	set(v):
		texture = v
		_refrescar()
@export var text := "":
	set(v):
		text = v
		_refrescar()
## Dónde va el texto (en píxeles del botón; el texto se centra en él).
@export var text_rect := Rect2(0, 0, 64, 16):
	set(v):
		text_rect = v
		_refrescar()
## Colores de la letra y de la sombra (los de la placa de B2W2).
@export var text_color := Color8(255, 255, 255):
	set(v):
		text_color = v
		_refrescar()
@export var shadow_color := Color8(115, 115, 115):
	set(v):
		shadow_color = v
		_refrescar()
## Cómo se ve desactivado (B2W2 oscurece la paleta).
@export var disabled_modulate := Color(0.45, 0.45, 0.5)
## El rectángulo que rodea el cursor de esquinas (vacío = todo el botón), como los TouchRect de
## btlv_input.c.
@export var cursor_rect := Rect2()

var disabled := false
var selected := false

@onready var _imagen: TextureRect = $Imagen
@onready var _texto: Label = $Texto


func _ready() -> void:
	_refrescar()


## info: {text, selected, disabled, texture} (la API del menú del combate). Con `texture` (las
## casillas de objetivo y de sí / no), el texto va centrado en toda la placa.
func setup(info: Dictionary) -> void:
	var tex: Texture2D = info.get("texture", null)
	if tex != null:
		texture = tex
		text_rect = Rect2(Vector2.ZERO, tex.get_size())
	if info.has("text") and not String(info["text"]).is_empty():
		text = String(info["text"])
	selected = bool(info.get("selected", false))
	disabled = bool(info.get("disabled", false))
	_refrescar()


## El rectángulo del cursor en coordenadas del padre de este botón.
func cursor_area() -> Rect2:
	var r := cursor_rect if cursor_rect.has_area() else Rect2(Vector2.ZERO, size)
	return Rect2(position + r.position * scale, r.size * scale)


func _refrescar() -> void:
	if not is_node_ready():
		return
	_imagen.texture = texture
	if texture != null:
		custom_minimum_size = texture.get_size()
		size = texture.get_size()
	_texto.text = text
	_texto.visible = not text.is_empty()
	_texto.position = text_rect.position
	_texto.size = text_rect.size
	var m := _texto.material as ShaderMaterial
	if m != null:
		m.set_shader_parameter("letra", text_color)
		m.set_shader_parameter("sombra", shadow_color)
	modulate = disabled_modulate if disabled else Color.WHITE


func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed):
		accept_event()
		pressed.emit()
