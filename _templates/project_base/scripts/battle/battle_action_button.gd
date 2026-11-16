class_name BattleActionButton
extends Control
## Botón de las mecánicas especiales en el menú de movimientos (scenes/battle/battle_action_button.tscn).
## Se ve cuando el Pokémon puede usar alguna en este turno; Select (o un clic) la activa y el
## movimiento que se elija la usa. Sustituible: cualquier escena con setup(kind, active) y la
## señal pressed.
##
## kind: "mega", "megax", "megay", "ultra" (Ultraexplosión), "zmove", "dynamax", "tera".
## La imagen por defecto es el botón ACCIÓN de Essentials (Graphics/UI/Battle/cursor_mega.png:
## arriba apagado, abajo activo); cada mecánica puede tener la suya y su color.

signal pressed

## Imagen con los dos estados uno encima del otro (apagado arriba, activo abajo).
@export var default_texture: Texture2D
## Imágenes propias por mecánica (misma disposición), p. ej. {"zmove": preload(...)}.
@export var textures: Dictionary = {}
## Tinte por mecánica sobre la imagen por defecto (blanco = sin tinte).
@export var tints: Dictionary = {"mega": Color.WHITE, "megax": Color.WHITE, "megay": Color.WHITE,
	"ultra": Color(1.0, 0.95, 0.6), "zmove": Color(1.0, 0.85, 0.35), "dynamax": Color(1.0, 0.5, 0.5),
	"tera": Color(0.6, 0.95, 1.0)}
## Texto de cada mecánica (se ve en la etiqueta encima del botón).
@export var names: Dictionary = {"mega": "Megaevolución", "megax": "Megaevolución X", "megay": "Megaevolución Y",
	"ultra": "Ultraexplosión", "zmove": "Movimiento Z", "dynamax": "Dinamax", "tera": "Teracristalización"}

@onready var _image: TextureRect = %Image
@onready var _label: Label = %KindLabel

var kind := ""
var active := false


func setup(new_kind: String, is_active: bool) -> void:
	if not is_node_ready():
		await ready
	kind = new_kind
	active = is_active
	visible = not kind.is_empty()
	if kind.is_empty():
		return
	var tex: Texture2D = textures.get(kind, default_texture)
	if tex != null:
		var at := AtlasTexture.new()
		at.atlas = tex
		var h := tex.get_height() / 2.0
		at.region = Rect2(0, h if active else 0.0, tex.get_width(), h)
		_image.texture = at
	_image.modulate = tints.get(kind, Color.WHITE) if not textures.has(kind) else Color.WHITE
	_label.text = names.get(kind, kind)
	_label.modulate.a = 1.0 if active else 0.75


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()
		accept_event()
