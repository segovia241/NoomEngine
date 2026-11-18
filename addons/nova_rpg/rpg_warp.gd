@tool
class_name RpgWarp
extends Node2D
## Un warp del mapa (las warp_events de pokeemerald): una casilla que lleva a otro mapa. Se coloca
## en la escena del mapa (en cualquier nodo) sobre su casilla; en el editor se ve como un recuadro
## con su destino.
##
## A dónde lleva: `target_map` (la escena) y `target_warp` (el `id` del warp de llegada allí). Al
## llegar, el jugador aparece en la casilla de ese warp.
##
## Tipos (`kind`), como los comportamientos de casilla de pokeemerald:
##   DOOR   puerta animada (MB_ANIMATED_DOOR, field_door.c): se entra pulsando hacia ella
##          (`enter_direction`, arriba por defecto) desde la casilla de al lado. La puerta se abre
##          (`door_frames`), el jugador entra, se cierra, se funde la pantalla y se cambia de mapa.
##          Al llegar por una puerta, se abre, el jugador sale hacia `exit_direction` y se cierra.
##   ARROW  felpudo con flecha (MB_SOUTH_ARROW_WARP...): estando encima, se pulsa
##          `enter_direction` (abajo en las salidas de los edificios).
##   STEP   se cambia de mapa al pisarlo (escaleras, agujeros).
##   NONE   solo de llegada.

enum Kind { DOOR, ARROW, STEP, NONE }

## Para que otros warps lleguen aquí (target_warp).
@export var id: StringName = &"door"
@export var kind: Kind = Kind.DOOR
## Escena del mapa de destino.
@export_file("*.tscn") var target_map := ""
## `id` del warp de llegada en el mapa de destino.
@export var target_warp: StringName = &""
## Dirección que hay que pulsar para entrar (RpgConst.DIR_*: 1 sur, 2 norte, 3 oeste, 4 este).
@export_enum("Ninguna:0", "Sur:1", "Norte:2", "Oeste:3", "Este:4") var enter_direction := 2
## Dirección hacia la que sale el jugador al llegar por aquí (DOOR: da un paso; otros: mira).
@export_enum("Ninguna:0", "Sur:1", "Norte:2", "Oeste:3", "Este:4") var exit_direction := 1

@export_group("Puerta")
## Hoja de la animación: columnas = estilos de puerta, filas = fotogramas (0 cerrada .. abierta),
## de `door_size` píxeles (pokeemerald: 3 fotogramas de apertura sobre el metatile cerrado).
@export var door_frames: Texture2D
@export var door_column := 0
@export var door_size := Vector2i(16, 16)
## Desplazamiento en píxeles del dibujo de la puerta respecto a la casilla (puertas que no caen
## justo en la rejilla de 16 px).
@export var door_offset := Vector2i.ZERO
## Fotogramas del juego que dura cada fotograma de la puerta (sDoorOpenAnimFrames: 4).
@export var door_frame_ticks := 4
@export var sound_open: AudioStream
@export var sound_close: AudioStream

## Fundido a negro al salir y al llegar (segundos).
@export var fade_time := 0.25


## La casilla del warp (de su posición en el mapa).
func tile() -> Vector2i:
	return Vector2i(floori((position.x + 0.01) / RpgMap.TILE), floori((position.y + 0.01) / RpgMap.TILE))


## Coloca el warp en una casilla.
func set_tile(t: Vector2i) -> void:
	position = Vector2(t * RpgMap.TILE)


## Número de fotogramas de la hoja de la puerta.
func door_frame_count() -> int:
	if door_frames == null:
		return 0
	return int(door_frames.get_height()) / door_size.y


## Fotograma `i` de la puerta (0 cerrada) como AtlasTexture.
func door_frame(i: int) -> Texture2D:
	if door_frames == null:
		return null
	var at := AtlasTexture.new()
	at.atlas = door_frames
	at.region = Rect2(door_column * door_size.x, i * door_size.y, door_size.x, door_size.y)
	return at


func _ready() -> void:
	if Engine.is_editor_hint():
		queue_redraw()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var colors := {Kind.DOOR: Color(1, 0.6, 0.1), Kind.ARROW: Color(0.2, 0.8, 1), Kind.STEP: Color(0.7, 0.4, 1), Kind.NONE: Color(0.6, 0.6, 0.6)}
	var c: Color = colors[kind]
	var r := Rect2(Vector2.ZERO, Vector2(RpgMap.TILE, RpgMap.TILE))
	draw_rect(r, Color(c, 0.25))
	draw_rect(r, c, false, 1.0)
	if enter_direction != 0:
		var v := Vector2(ObjectEvent.dir_vector(enter_direction)) * 5.0
		var mid := r.get_center()
		draw_line(mid - v, mid + v, c, 1.5)
		draw_circle(mid + v, 1.5, c)
	var font := ThemeDB.fallback_font
	var label := "%s → %s:%s" % [id, target_map.get_file().get_basename(), target_warp]
	draw_string(font, Vector2(0, -2), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 6, c)
