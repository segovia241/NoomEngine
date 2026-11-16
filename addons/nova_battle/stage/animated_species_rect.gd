class_name AnimatedSpeciesRect
extends TextureRect
## Sprite de una especie en la interfaz (evolución, Pokédex): anima la hoja de SpeciesSprites con
## una AtlasTexture recortada a lo que ocupa el Pokémon (sin el hueco del fotograma).
## `display_scale` es la escala extra que pide la pantalla; la de la hoja (animados ×2) se suma sola.

@export var playing := true
@export var speed := 1.0
@export var display_scale := 1.0

var info: Dictionary = {}
var sheet: Texture2D
var _atlas: AtlasTexture
var _t := 0.0
var _frame := 0


## Pone la especie. Devuelve el tamaño en pantalla (con todas las escalas).
func set_species(species: String, back := false, shiny := false, female := false) -> Vector2:
	return set_sheet(SpeciesSprites.texture(species, back, shiny, female))


func set_sheet(tex: Texture2D) -> Vector2:
	sheet = tex
	_frame = 0
	_t = 0.0
	info = SpeciesSprites.sheet_info(tex)
	if tex == null or info.is_empty():
		texture = null
		return Vector2.ZERO
	if info["animated"]:
		_atlas = AtlasTexture.new()
		_atlas.atlas = tex
		texture = _atlas
		_show_frame()
	else:
		texture = tex
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_SCALE
	var used: Rect2i = info["used"] if info["animated"] else Rect2i(Vector2i.ZERO, info["size"])
	size = Vector2(used.size)
	scale = Vector2.ONE * float(info["scale"]) * display_scale
	pivot_offset = Vector2(size.x / 2.0, size.y)
	return size * scale


## Tamaño sin escalar de lo que se ve.
func content_size() -> Vector2:
	return size


func _show_frame() -> void:
	var r := SpeciesSprites.frame_rect(info, _frame)
	var used: Rect2i = info["used"]
	_atlas.region = Rect2(r.position + Vector2(used.position), Vector2(used.size))


func _process(delta: float) -> void:
	if not playing or info.is_empty() or not info["animated"] or int(info["frames"]) <= 1:
		return
	_t += delta * speed
	var ft := SpeciesSprites.frame_time
	var moved := false
	while _t >= ft:
		_t -= ft
		_frame = (_frame + 1) % int(info["frames"])
		moved = true
	if moved:
		_show_frame()
