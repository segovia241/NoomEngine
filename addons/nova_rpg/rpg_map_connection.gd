@tool
class_name RpgMapConnection
extends Resource
## Conexión de un mapa con el de al lado (struct MapConnection de pokeemerald, las «connections» de
## Porymap): el otro mapa se dibuja pegado a este por su lado y se puede cruzar andando sin
## pantalla negra. Al cruzar, el juego pasa al otro mapa (su música, su nombre, sus NPC...).
##
## El otro mapa debe tener la conexión de vuelta (dirección contraria, desplazamiento cambiado de
## signo), como en pokeemerald.

enum Direction { SOUTH = 1, NORTH = 2, WEST = 3, EAST = 4 }

## Lado de este mapa por el que se pega el otro.
@export var direction: Direction = Direction.NORTH
## Escena del otro mapa.
@export_file("*.tscn") var map := ""
## Desplazamiento en casillas a lo largo del borde: en norte/sur, la x del otro mapa respecto a
## este; en este/oeste, la y.
@export var offset := 0


static func make(dir: Direction, scene: String, off: int = 0) -> RpgMapConnection:
	var c := RpgMapConnection.new()
	c.direction = dir
	c.map = scene
	c.offset = off
	return c
