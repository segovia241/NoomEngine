@tool
class_name BattleMoveButton
extends Control
## Casilla de un movimiento de la pantalla táctil del combate de B2W2 (BtlvInput_DrawMoveTiles de
## btlv_input.c): la casilla con la paleta de su tipo (graphics/ui/battle/touch/movimiento_<tipo>.png),
## el nombre centrado arriba, la insignia del tipo, «PP» y los PP que quedan / los máximos, con el
## color de BtlvInput_GetPPColor. Las posiciones son las de B2W2 (MOVE_NAME_POS, ppLabelPos, ppPos,
## MOVE_TYPE_ICON_POS) respecto a la casilla, y se cambian moviendo los nodos en el editor.
## Escena: scenes/battle/battle_move_button.tscn.

signal pressed

## Carpeta y patrón de las casillas por tipo (el tipo en minúsculas, como Showdown: fire, water...).
@export var tile_pattern := "res://graphics/ui/battle/touch/movimiento_%s.png"
## Casilla sin movimiento (o de un tipo sin casilla).
@export var empty_tile: Texture2D
## Carpeta y patrón de las insignias de tipo (las de la ficha de B2W2).
@export var type_icon_pattern := "res://graphics/ui/resumen/tipos/%s.png"
@export_group("Colores")
## Nombre y «PP» (PRINT_COLOR(1, 2) de la paleta 13).
@export var text_color := Color8(255, 255, 255)
@export var shadow_color := Color8(115, 115, 115)
## PP: llenos o más de la mitad; la mitad o menos; un cuarto o menos; ninguno (BtlvInput_GetPPColor).
@export var pp_colors: Array[Color] = [Color8(255, 255, 255), Color8(255, 213, 0), Color8(255, 115, 0), Color8(255, 8, 74)]
@export var pp_shadow_colors: Array[Color] = [Color8(115, 115, 115), Color8(123, 98, 0), Color8(115, 57, 0), Color8(123, 8, 49)]
@export var disabled_modulate := Color(0.45, 0.45, 0.5)
@export var cursor_rect := Rect2()

var disabled := false
var move_type := ""

@onready var _casilla: TextureRect = $Casilla
@onready var _tipo: TextureRect = $Tipo
@onready var _nombre: Label = $Nombre
@onready var _pp_texto: Label = $PPTexto
@onready var _pp: Label = $PP


## info: {text, type ("Fire"), pp, maxpp, disabled} (las entradas de _move_entries).
func setup(info: Dictionary) -> void:
	if not is_node_ready():
		await ready
	disabled = bool(info.get("disabled", false))
	move_type = String(info.get("type", "")).to_lower()
	var tex: Texture2D = null
	var ruta := tile_pattern % move_type if not move_type.is_empty() else ""
	if not ruta.is_empty() and ResourceLoader.exists(ruta):
		tex = load(ruta)
	_casilla.texture = tex if tex != null else empty_tile
	var icono := type_icon_pattern % move_type if not move_type.is_empty() else ""
	_tipo.texture = load(icono) if not icono.is_empty() and ResourceLoader.exists(icono) else info.get("icon", null)
	_nombre.text = String(info.get("text", ""))
	var tiene_pp := info.has("pp") and info.has("maxpp")
	_pp_texto.visible = tiene_pp
	_pp.visible = tiene_pp
	if tiene_pp:
		var pp := int(info["pp"])
		var maxpp := int(info["maxpp"])
		_pp.text = "%d/%d" % [pp, maxpp]
		var nivel := pp_level(pp, maxpp)
		_color(_pp, pp_colors[nivel], pp_shadow_colors[nivel])
		_color(_pp_texto, pp_colors[nivel], pp_shadow_colors[nivel])
	_color(_nombre, text_color, shadow_color)
	modulate = disabled_modulate if disabled else Color.WHITE


## El color de los PP (BtlvInput_GetPPColor): 0 normal, 1 la mitad, 2 un cuarto, 3 ninguno.
static func pp_level(pp: int, maxpp: int) -> int:
	if pp == 0:
		return 3
	if pp == maxpp:
		return 0
	if maxpp <= 2:
		return 2 if pp == 1 else 0
	if maxpp <= 7:
		return 2 if pp == 1 else (1 if pp == 2 else 0)
	if pp <= maxpp / 4:
		return 2
	if pp <= maxpp / 2:
		return 1
	return 0


func cursor_area() -> Rect2:
	var r := cursor_rect if cursor_rect.has_area() else Rect2(Vector2.ZERO, size)
	return Rect2(position + r.position * scale, r.size * scale)


func _color(l: Label, letra: Color, sombra: Color) -> void:
	var m := l.material as ShaderMaterial
	if m != null:
		m.set_shader_parameter("letra", letra)
		m.set_shader_parameter("sombra", sombra)


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
			or (event is InputEventScreenTouch and event.pressed):
		accept_event()
		pressed.emit()
