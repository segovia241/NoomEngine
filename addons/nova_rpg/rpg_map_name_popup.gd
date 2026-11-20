class_name RpgMapNamePopup
extends CanvasLayer
## Cartel con el nombre del lugar al entrar en un mapa: el de Pokémon Black 2 / White 2 (pokebw2
## src/ov036/field_place_name.c y place_name_letter.c). La placa oscura de puntos con el escudo del
## tipo de lugar (ciudad, ruta N...) y el nombre baja desde arriba (10 fotogramas: el 60 % se
## desplaza y el 40 % se balancea), se queda 30 más (PlaceName_StateFadeInWait: el contador vuelve
## a 0 en cada fase, `timer > 30`), sube y se va (12) y se oculta a los 5. Son fotogramas del mapa
## de B2W2, que va a 30 por segundo (fieldmap.c: GCTX_HIDChangeFPS(30)): en total ~2 s. La plantilla trae la escena con los gráficos de pokebw2
## (scenes/ui/map_name_popup.tscn; tools/rpg/build_place_name.py).
##
## Nodos:
##   %Sign   Control que se mueve (placa, escudo y nombre)
##   %Plate  la placa (RpgNamePlate: textura de puntos con el final en diagonal)
##   %Icon   TextureRect del escudo
##   %Name   Label del nombre
## RpgMap lo enseña al entrar en un mapa con otro nombre (`map_name`, `name_icon`).

signal finished

## Fotogramas de cada parte, los de B2W2 (field_place_name.c; cada fase acaba un fotograma después
## de su límite: `timer > N`).
@export var slide_in_frames := 10
## Lo que se queda quieto, desde que ha acabado de entrar.
@export var hold_frames := 30
@export var slide_out_frames := 12
@export var hide_frames := 5
## Fotogramas por segundo de esos fotogramas: el mapa de B2W2 va a 30.
@export var frames_per_second := 30.0
## Píxeles que baja al entrar y sube al salir (PLACE_NAME_LETTER_TEXT_ANIM_IN: -0x20; MOVE_OUT: -0x40),
## en píxeles de pantalla.
@export var slide_in_distance := 64.0
@export var slide_out_distance := 128.0
## Balanceo al acabar de entrar (ampY -3), en píxeles de pantalla.
@export var swing_amplitude := 6.0
## Margen a la derecha del nombre dentro de la placa.
@export var plate_padding := 40.0

var _tween: Tween
var _home := Vector2.ZERO


func _ready() -> void:
	layer = 9
	var sign_node := get_node_or_null("%Sign") as Control
	if sign_node != null:
		_home = sign_node.position
		sign_node.visible = false


## Enseña el cartel con un nombre y un escudo (null = el que tenga la escena).
func show_name(text: String, icon: Texture2D = null) -> void:
	var sign_node := get_node_or_null("%Sign") as Control
	if sign_node == null:
		return
	var label := get_node_or_null("%Name") as Label
	if label != null:
		label.text = text
	var icon_node := get_node_or_null("%Icon") as TextureRect
	if icon_node != null and icon != null:
		icon_node.texture = icon
	var plate := get_node_or_null("%Plate") as Control
	if plate != null and label != null:
		var font := label.get_theme_font("font")
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x
		plate.size.x = label.position.x + w + plate_padding
	if _tween != null:
		_tween.kill()
	var f := 1.0 / frames_per_second
	sign_node.visible = true
	sign_node.position = _home + Vector2(0, -slide_in_distance)
	_tween = create_tween()
	var move := slide_in_frames * 0.6 * f
	var swing := slide_in_frames * 0.4 * f
	_tween.tween_property(sign_node, "position", _home, move)
	_tween.tween_property(sign_node, "position", _home + Vector2(0, swing_amplitude), swing * 0.5).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(sign_node, "position", _home, swing * 0.5).set_trans(Tween.TRANS_SINE)
	# LETTERS_LAUNCH dura un fotograma; las demás, uno más que su límite (`timer > N`).
	_tween.tween_interval((1 + hold_frames + 1 + 1) * f)
	_tween.tween_property(sign_node, "position", _home + Vector2(0, -slide_out_distance), (slide_out_frames + 1) * f)
	_tween.tween_interval((hide_frames + 1) * f)
	_tween.tween_callback(func() -> void:
		sign_node.visible = false
		finished.emit())


func is_showing() -> bool:
	var sign_node := get_node_or_null("%Sign") as Control
	return sign_node != null and sign_node.visible

