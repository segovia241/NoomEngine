class_name AnimatedSpeciesSprite
extends Sprite2D
## Sprite de una especie en el mundo (combate, vista previa de escenarios): anima la hoja de
## SpeciesSprites fotograma a fotograma y pone los pies del Pokémon en el origen del nodo.
## Con un sprite estático se comporta como un Sprite2D normal.

@export var playing := true
## Multiplica la velocidad (frame_time de SpeciesSprites).
@export var speed := 1.0

var info: Dictionary = {}
## Vueltas completas de la animación desde el último restart().
var loops := 0
var _t := 0.0


## Pone la hoja (o el sprite estático) y la coloca con los pies en (0, 0) + `extra_offset`.
func setup(tex: Texture2D, extra_offset: Vector2 = Vector2.ZERO) -> void:
	texture = tex
	centered = false
	info = SpeciesSprites.sheet_info(tex)
	if info.is_empty():
		return
	hframes = info["hframes"]
	vframes = info["vframes"]
	frame = 0
	_t = 0.0
	loops = 0
	scale = Vector2.ONE * float(info["scale"])
	var used: Rect2i = info["used"]
	var fs: Vector2i = info["size"]
	if info["animated"]:
		# Pies (abajo de lo usado) en el origen, centrado en horizontal por lo usado.
		offset = Vector2(-(used.position.x + used.size.x / 2.0), -(used.position.y + used.size.y))
	else:
		offset = Vector2(-fs.x / 2.0, -fs.y) + extra_offset


func is_animated() -> bool:
	return not info.is_empty() and info["animated"]


## Tamaño en pantalla de lo que se ve del Pokémon y su centro respecto al nodo padre.
func visible_size() -> Vector2:
	if info.is_empty():
		return Vector2.ZERO
	var r: Rect2i = info["used"] if info["animated"] else Rect2i(Vector2i.ZERO, info["size"])
	return Vector2(r.size) * scale


func visible_center() -> Vector2:
	if info.is_empty():
		return position
	var r: Rect2i = info["used"] if info["animated"] else Rect2i(Vector2i.ZERO, info["size"])
	return position + (offset + Vector2(r.position) + Vector2(r.size) / 2.0) * scale


func _process(delta: float) -> void:
	if not playing or info.is_empty() or int(info["frames"]) <= 1:
		return
	# Tiempo desde que empezó: SpeciesSprites.frame_at sabe el ritmo (B2W2 o uno cada frame_time).
	_t += delta * speed
	var f := SpeciesSprites.frame_at(info, _t)
	if f != frame:
		frame = f
	loops = int(_t / maxf(0.001, SpeciesSprites.cycle_time(info)))


## Vuelve al primer fotograma y empieza la animación desde el principio.
func restart() -> void:
	_t = 0.0
	loops = 0
	frame = 0


## Para la animación y deja el fotograma actual como imagen única (para recortarlo al debilitarse).
func freeze() -> void:
	playing = false
	if is_animated():
		var r := SpeciesSprites.frame_rect(info, frame)
		hframes = 1
		vframes = 1
		frame = 0
		region_enabled = true
		region_rect = r
