@tool
class_name SpeciesShadow
extends Sprite2D
## Sombra de un Pokémon en combate, como la de B2W2 (mcss.c: el mismo sprite con la paleta 355, negra,
## a la mitad de su opacidad, tumbado hacia el fondo desde los pies con un giro en X de 0xc400): una
## copia de su sprite (el mismo fotograma de la hoja animada, o el estático) en negro translúcido que
## sale de los pies **hacia arriba y hacia la derecha** (así se ve, con la cámara de combate de B2W2, el
## sprite tumbado detrás del Pokémon), aplastada e inclinada. Sigue al sprite cada fotograma
## (animación, recorte al debilitarse, escala de Dinamax). Se ajusta con `shadow_*` de BattleStageView.

## Sprite al que copia.
var source: Sprite2D
## Color (y opacidad) de la sombra.
var color := Color(0, 0, 0, 0.35)
## Alto de la sombra respecto al sprite (0..1), hacia arriba (el fondo); negativo = hacia la cámara.
var squash := 0.65
## Inclinación (radianes): positivo, hacia la derecha según sube.
var lean := 0.74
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
	# Desde los pies (el origen del sprite está en ellos) hacia arriba, aplastada e inclinada.
	position = source.position + shift
	scale = Vector2(source.scale.x, source.scale.y * squash)
	skew = lean
