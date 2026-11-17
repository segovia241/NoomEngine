@tool
class_name RpgCameraSettings
extends Resource
## Cámara del mapa como la de Black 2 / White 2 (pokebw2 res/field/cameras/setups/000.json, la de
## las rutas, que aplica FieldCamera_CoordsLoadDefaults): a `distance` unidades del jugador,
## inclinada `pitch_degrees` y con medio campo de visión `fov_half_degrees`. En B2W2 una casilla
## mide 16 unidades, igual que los 16 px de una casilla de Nova, así que 1 unidad = 1 px.
##
## Nova dibuja el mapa en 2D con TileMapLayers; RpgFieldCamera lo acerca como se vería a esa
## distancia (B2W2: ×2,09 en la fila del jugador) con el zoom de la Camera2D redondeado a un entero
## (×2), para que cada píxel del mapa sea un bloque exacto de píxeles de pantalla. Se mantiene la
## proporción de la pantalla del juego (16:9): sale más mapa a los lados que en la DS (4:3).
## La perspectiva de la inclinación es opcional y viene apagada: remuestrea la imagen a escalas no
## enteras y deforma las casillas 2D.

## Distancia de la cámara al jugador (B2W2: 237).
@export_range(32.0, 2000.0, 1.0) var distance := 237.0
## Inclinación hacia el suelo (B2W2: 9688/65536 de vuelta = 53,2°).
@export_range(5.0, 90.0, 0.1) var pitch_degrees := 53.2
## Medio campo de visión vertical (B2W2: 3640/65536 de vuelta = 20°).
@export_range(5.0, 60.0, 0.1) var fov_half_degrees := 20.0
## Unidades de la cámara por píxel del mapa (B2W2: casilla de 16 unidades = 16 px).
@export var units_per_pixel := 1.0
## Redondear el zoom a un entero (píxeles nítidos, todos iguales). Recomendado con casillas 2D.
@export var integer_zoom := true
## Perspectiva por la inclinación (0 = sin perspectiva, 1 = la de B2W2). No recomendada con
## casillas 2D: remuestrea la imagen y se ve borrosa y deformada.
@export_range(0.0, 1.5, 0.05) var perspective := 0.0
## Zoom fijo en vez del calculado (0 = el de B2W2).
@export_range(0.0, 6.0, 0.05) var zoom_override := 0.0
## No enseñar lo que hay fuera del mapa (la cámara de B2W2 se queda dentro de la zona).
@export var keep_inside_map := true
## Desplazamiento vertical del jugador en pantalla (px; positivo = más abajo).
@export var center_offset := 0.0


## Píxeles de pantalla por píxel del mapa en la fila del jugador, para una pantalla de `height` px.
func zoom_for(height: float) -> float:
	var z := zoom_override if zoom_override > 0.0 \
		else (height / 2.0) / (distance * tan(deg_to_rad(fov_half_degrees)) * units_per_pixel)
	return maxf(1.0, roundf(z)) if integer_zoom else z


## Cuánto cambia la escala por píxel de pantalla hacia abajo: s(y) = zoom * (1 + k * y).
## En un plano inclinado `pitch` visto con medio campo `fov`, la escala relativa en la fila
## normalizada n (-1 arriba, 1 abajo) es 1 + n * tan(fov) / tan(pitch).
func slope_for(height: float) -> float:
	var k := tan(deg_to_rad(fov_half_degrees)) / tan(deg_to_rad(pitch_degrees)) / (height / 2.0)
	# Que la fila de arriba no llegue a escala 0.
	return minf(k * perspective, 0.95 / (height / 2.0))
