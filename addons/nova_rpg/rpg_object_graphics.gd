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
## Hojas 3×4 de personaje de Nova/PokeDestiny (96×128: filas arriba, abajo, izquierda,
## derecha; columna 0 quieto, 1 y 2 pasos): `from_sheet_3x4()` crea el `frame_map` equivalente al
## de pokeemerald y usa la fila "derecha" en lugar de voltear la izquierda (`east_frame_map`).
## Los sprites del mapa de B2W2 vienen así (graphics/characters/bw2/, tools/rpg/build_bw2_overworld.py);
## el jugador, en 3×8 con las filas de correr debajo.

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


## Hoja 3×4 de personaje de Nova / PokeDestiny (96×128, fotogramas de 32×32), de izquierda a
## derecha y de arriba abajo:
##   0 walk_up_0     1 walk_up_1     2 walk_up_2
##   3 walk_down_0   4 walk_down_1   5 walk_down_2
##   6 walk_left_0   7 walk_left_1   8 walk_left_2
##   9 walk_right_0 10 walk_right_1 11 walk_right_2
## (el _0 de cada fila es la pose quieta; _1 y _2, los dos pasos). `for_player` usa la tabla de
## animaciones del jugador de pokeemerald (con correr), que reutiliza los fotogramas de andar; si la
## hoja tiene 8 filas (3×8, como `andar_correr.png` de los sprites de B2W2, docs/EXTRACTOR_BW2.md),
## las 4 de abajo son las de correr, en el mismo orden.
static func from_sheet_3x4(sheet: Texture2D, for_player: bool = false) -> RpgObjectGraphics:
	var g := RpgObjectGraphics.new()
	g.texture = sheet
	var cell := int(sheet.get_width()) / 3
	var run := for_player and int(sheet.get_height()) >= cell * 8
	g.frame_size = Vector2i(cell, cell if run else int(sheet.get_height()) / 4)
	g.anim_table = AnimTable.BRENDAN_MAY_NORMAL if for_player else AnimTable.STANDARD
	g.frame_map = sheet_3x4_frame_map(for_player, run)
	g.east_frame_map = sheet_3x4_east_frame_map(for_player, run)
	return g


## Imágenes de pokeemerald -> fotograma de la hoja 3×4:
##   0 mira S, 1 mira N, 2 mira O, 3-4 anda S, 5-6 anda N, 7-8 anda O
##   (jugador, correr) 9 S, 10 N, 11 O, 12-13 corre S, 14-15 N, 16-17 O
## `run`: la hoja tiene filas de correr (4-7) y el correr las usa (fotograma + 12).
static func sheet_3x4_frame_map(for_player: bool = false, run: bool = false) -> PackedInt32Array:
	var walk := [3, 0, 6, 4, 5, 1, 2, 7, 8]
	if not for_player:
		return PackedInt32Array(walk)
	return PackedInt32Array(walk + walk.map(func(f: int) -> int: return f + 12) if run else walk + walk)


## El este no se voltea: usa la fila de la derecha.
static func sheet_3x4_east_frame_map(for_player: bool = false, run: bool = false) -> Dictionary:
	var d := {2: 9, 7: 10, 8: 11}
	if for_player:
		d.merge({11: 21, 16: 22, 17: 23} if run else {11: 9, 16: 10, 17: 11})
	return d
