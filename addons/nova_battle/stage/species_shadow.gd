@tool
class_name SpeciesShadow
extends Sprite2D
## Sombra de un Pokémon en combate: una copia de su sprite (el mismo fotograma de la hoja animada,
## o el estático) en negro translúcido, volteada desde los pies, aplastada contra el suelo e
## inclinada, como si la luz viniera de arriba. Sigue al sprite cada fotograma (animación, recorte
## al debilitarse, escala de Dinamax). Se ajusta con las propiedades `shadow_*` de BattleStageView.

## Sprite al que copia.
var source: Sprite2D
## Color (y opacidad) de la sombra.
var color := Color(0, 0, 0, 0.35)
## Alto de la sombra respecto al sprite (0..1; negativo = hacia arriba en vez de hacia la cámara).
var squash := 0.3
## Inclinación (radianes).
var lean := -0.5
## Desplazamiento desde los pies (píxeles).
var shift := Vector2.ZERO


func _init() -> void:
	name = "Shadow"


func _process(_delta: float) -> void:
	sync()


func sync() -> void:
	if source == null or not is_instance_valid(source):
		visible = false
		return
	texture = source.texture
	centered = source.centered
	offset = source.offset
	hframes = source.hframes
	vframes = source.vframes
	frame = source.frame
	region_enabled = source.region_enabled
	region_rect = source.region_rect
	flip_h = source.flip_h
	self_modulate = Color(color.r, color.g, color.b, color.a * source.modulate.a)
	visible = source.visible and texture != null
	# Volteada desde los pies (el origen del sprite está en ellos), aplastada e inclinada.
	position = source.position + shift
	scale = Vector2(source.scale.x, -source.scale.y * squash)
	skew = lean
