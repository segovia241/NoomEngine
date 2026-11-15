@tool
class_name RpgObjectGraphics
extends Resource
## Gráfico de un objeto del mapa: equivale a `struct ObjectEventGraphicsInfo` de pokeemerald
## (src/data/object_events/object_event_graphics_info.h) más su tabla de imágenes.
##
## `texture` es una hoja de fotogramas de `frame_size` (izquierda a derecha, luego filas).
## `frame_map` traduce cada imagen de la tabla de animación al fotograma de la hoja
## (vacío = identidad), como `sPicTable_*` con `overworld_frame(..., n)`.
##
## Hojas 3×4 estilo PokeDestiny/RPG Maker (32×32: filas abajo, izquierda, derecha, arriba;
## columnas paso, quieto, paso): `from_rpg_maker_sheet()` crea el `frame_map` equivalente al de
## pokeemerald y usa la fila "derecha" en lugar de voltear la izquierda (`east_frame_map`).

enum AnimTable { INANIMATE, STANDARD, BRENDAN_MAY_NORMAL, ACRO_BIKE, SURFING, FIELD_MOVE }
enum ShadowSize { S, M, L, XL }

@export var texture: Texture2D
@export var frame_size: Vector2i = Vector2i(16, 32)
@export var frame_map: PackedInt32Array = PackedInt32Array()
## Imagen -> fotograma a usar cuando la animación pide volteo horizontal (vacío = voltear).
@export var east_frame_map: Dictionary = {}
@export var anim_table: AnimTable = AnimTable.STANDARD
@export var shadow_size: ShadowSize = ShadowSize.M
@export var inanimate: bool = false


func get_anims() -> Array:
	match anim_table:
		AnimTable.INANIMATE: return RpgAnims.INANIMATE
		AnimTable.BRENDAN_MAY_NORMAL: return RpgAnims.BRENDAN_MAY_NORMAL
		AnimTable.ACRO_BIKE: return RpgAnims.ACRO_BIKE
		AnimTable.SURFING: return RpgAnims.SURFING
		AnimTable.FIELD_MOVE: return RpgAnims.FIELD_MOVE
	return RpgAnims.STANDARD


## ¿Usa alternancia de pasos (sStepAnimTables)?
func has_step_anim_table() -> bool:
	return anim_table in [AnimTable.STANDARD, AnimTable.BRENDAN_MAY_NORMAL, AnimTable.ACRO_BIKE, AnimTable.SURFING]


## Región de la hoja para una imagen. Devuelve [Rect2, voltear].
func frame_region(image: int, h_flip: bool) -> Array:
	var frame := image
	var flip := h_flip
	if h_flip and east_frame_map.has(image):
		frame = east_frame_map[image]
		flip = false
	elif image < frame_map.size():
		frame = frame_map[image]
	var cols := 1
	if texture != null and frame_size.x > 0:
		cols = maxi(1, int(texture.get_width()) / frame_size.x)
	var pos := Vector2i((frame % cols) * frame_size.x, (frame / cols) * frame_size.y)
	return [Rect2(pos, frame_size), flip]


## Crea el gráfico de una hoja 3×4 (PokeDestiny / RPG Maker) con las animaciones estándar.
static func from_rpg_maker_sheet(sheet: Texture2D) -> RpgObjectGraphics:
	var g := RpgObjectGraphics.new()
	g.texture = sheet
	g.frame_size = Vector2i(int(sheet.get_width()) / 3, int(sheet.get_height()) / 4)
	g.anim_table = AnimTable.STANDARD
	g.frame_map = rpg_maker_frame_map()
	g.east_frame_map = rpg_maker_east_frame_map()
	return g


## Imágenes estándar de pokeemerald (0 S, 1 N, 2 O, 3-4 andar S, 5-6 andar N, 7-8 andar O)
## sobre una hoja 3 columnas × 4 filas (abajo, izquierda, derecha, arriba).
static func rpg_maker_frame_map() -> PackedInt32Array:
	return PackedInt32Array([1, 10, 4, 0, 2, 9, 11, 3, 5])


static func rpg_maker_east_frame_map() -> Dictionary:
	return {2: 7, 7: 6, 8: 8}
