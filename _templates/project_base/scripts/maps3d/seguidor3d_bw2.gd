class_name Seguidor3DBW2
extends Jugador3DBW2
## Un Pokémon del equipo que sigue al jugador en un mapa 3D de B2W2, como los seguidores del mapa 2D
## (RpgFollowers, docs/FOLLOWERS.md): el mismo billboard, sombra y pasos que el jugador
## (Jugador3DBW2) con la hoja de mapa del Pokémon (OverworldSprites: 6 cuadros cuadrados en fila,
## abajo ×2, arriba ×2, izquierda ×2; la derecha es la izquierda volteada; 32 o 64 píxeles).
##
## No lee la cruceta: Campo3DBW2 lo mueve. Cuando el de delante (el jugador u otro seguidor) da un
## paso, este pisa la casilla que deja, a su misma velocidad (`seguir_a`). No ocupa casilla para el
## jugador (le pasa por encima, como en el 2D), pero sí para los NPC. Parado, se mueve en el sitio
## (como en HGSS).

## Fotogramas de cada cuadro del movimiento en el sitio, parado.
const FOTOGRAMAS_EN_EL_SITIO := 16

var pokemon: PartyPokemon
var _quieto := 0
## Fotograma de física en que empezó el paso: ese fotograma no avanza. El jugador da su paso en un
## fotograma y avanza desde el siguiente (Jugador3DBW2: intentar_paso y luego _avanzar); si el
## seguidor avanzara ya, iría un fotograma por delante todo el camino (1 unidad andando, 2
## corriendo) y al pararse parecería que retrocede.
var _fotograma_inicio := -1


func _ready() -> void:
	# Después del jugador en cada fotograma (pair_sys.c de B2W2: prioridad +1).
	process_priority = 1
	super._ready()
	if hoja != null:
		marco = int(hoja.get_height())
	_cuadro(0)


func _physics_process(_delta: float) -> void:
	if mapa == null:
		return
	if moviendo:
		_quieto = 0
		if Engine.get_physics_frames() != _fotograma_inicio:
			_avanzar()
		return
	_quieto += 1
	_cuadro(1 if (_quieto / FOTOGRAMAS_EN_EL_SITIO) % 2 == 1 else 0)


## Da un paso a `destino` (la casilla que deja el de delante), corriendo si él corre. Sin comprobar
## colisiones: va por donde ya ha pasado el jugador. Si `destino` no está al lado (el jugador se ha
## teletransportado o el seguidor estaba escondido), aparece allí.
func seguir_a(destino: Vector2i, rapido: bool) -> void:
	if destino == casilla and not moviendo:
		return
	# A mitad de un paso (el de delante corre más o va un fotograma por delante): lo acaba ya y
	# encadena el siguiente, sin saltar. Solo aparece de golpe si el destino no está al lado.
	if moviendo:
		_acabar_paso()
	var dif := destino - casilla
	if dif == Vector2i.ZERO:
		return
	if absi(dif.x) + absi(dif.y) != 1:
		colocar(destino, direccion)
		return
	var dir := RpgConst.DIR_SOUTH
	if dif.y < 0: dir = RpgConst.DIR_NORTH
	elif dif.x < 0: dir = RpgConst.DIR_WEST
	elif dif.x > 0: dir = RpgConst.DIR_EAST
	direccion = dir
	_desde = position
	_hasta = Mapa3DBW2.centro_casilla(destino)
	casilla = destino
	_paso = 0
	corriendo = rapido
	_duracion = FOTOGRAMAS_CORRER if rapido else FOTOGRAMAS_ANDAR
	_pie = 1 - _pie
	moviendo = true
	_fotograma_inicio = Engine.get_physics_frames()
	paso_empezado.emit(casilla - dif, casilla, dir)


## Termina el paso en curso en su casilla de destino.
func _acabar_paso() -> void:
	moviendo = false
	position = _suelo(_hasta)
	_sombra_de_casilla()
	paso_terminado.emit(casilla, direccion)


## Mira hacia `dir` sin moverse.
func mirar_a(dir: int) -> void:
	direccion = dir
	_cuadro(0)


## El cuadro de la hoja del Pokémon: 0 = quieto, 1 o 2 = paso (el mismo cuadro, la hoja solo tiene
## uno por dirección). La derecha, volteando la izquierda (región con ancho negativo).
func _cuadro(columna: int) -> void:
	if hoja == null or _material == null:
		return
	var t := int(hoja.get_height())
	var base := 0
	var voltear := false
	match direccion:
		RpgConst.DIR_SOUTH: base = 0
		RpgConst.DIR_NORTH: base = 2
		RpgConst.DIR_WEST: base = 4
		RpgConst.DIR_EAST:
			base = 4
			voltear = true
	var x := (base + (1 if columna > 0 else 0)) * t
	if voltear:
		_material.set_shader_parameter("region", Vector4(x + t - 0.001, 0, -t, t))
	else:
		_material.set_shader_parameter("region", Vector4(x, 0, t, t))
