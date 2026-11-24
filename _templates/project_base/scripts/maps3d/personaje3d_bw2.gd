class_name Personaje3DBW2
extends Jugador3DBW2
## Un personaje del mapa (NPC) en un mapa 3D de B2W2: el mismo billboard, la misma sombra y los
## mismos pasos que el jugador (Jugador3DBW2), con un gráfico de personaje de la plantilla
## (RpgObjectGraphics de data/characters/bw2/, hoja 3×4: andar arriba, abajo, izquierda y derecha)
## y un comportamiento como los MOVE_CODE de los actores de B2W2:
## - QUIETO (MOVE_CODE_NONE): mira siempre a `mirando`.
## - MIRAR (mirar alrededor): cada poco se gira a una dirección al azar.
## - DEAMBULAR (MOVE_CODE_WALK_RANDOM): cada poco da un paso al azar sin salir de `radio` casillas de
##   donde empezó (si no puede, solo se gira).
## Ocupa su casilla (y la que deja mientras anda): ni el jugador ni otros NPC la atraviesan
## (Mapa3DBW2.puede_pasar). Al hablarle (A mirándole) se gira hacia el jugador y dice `mensaje`
## (Campo3DBW2). Van en la escena del mapa bajo el nodo `Personajes` (no en `Props`, que es lo que
## edita el editor 3D de Nova); el mapa los coloca en su casilla al empezar.

enum Comportamiento { QUIETO, MIRAR, DEAMBULAR }
## Esperas entre movimientos, en fotogramas (sMovementDelaysMedium de pokeemerald: 32 a 128).
const ESPERAS := [32, 64, 96, 128]

@export var graficos: RpgObjectGraphics
## Casilla del mundo (columna, fila) donde empieza.
@export var en_casilla := Vector2i.ZERO
@export_enum("Abajo:1", "Arriba:2", "Izquierda:3", "Derecha:4") var mirando := 1
@export var comportamiento := Comportamiento.QUIETO
## Casillas que se aleja como mucho de donde empieza (DEAMBULAR).
@export_range(0, 8) var radio := 2
## Lo que dice al hablarle (un párrafo en blanco separa páginas).
@export_multiline var mensaje := ""
## Estilo de su caja de mensajes (data/mensajes: dialogo, grito, pensamiento…; "" = diálogo).
@export var estilo_mensaje := ""
## Semilla de sus decisiones al azar (0 = una distinta cada vez).
@export var semilla := 0
## Un cartel (lo que se lee al pulsar A delante): no se ve, no se gira ni se mueve; el dibujo del cartel
## es el tile o el prop de su casilla. `mensaje` es lo que pone (con el estilo de cartel de
## data/mensajes, p. ej. «cartel_0»).
@export var cartel := false

## Cómo ve un entrenador al jugador (EvType_GetSightType de B2W2): NINGUNA, AL_FRENTE (hacia donde
## mira, TRAINER_SIGHT_FACING) o TODAS (los cuatro lados, TRAINER_SIGHT_ALL_DIRS).
enum Vision { NINGUNA, AL_FRENTE, TODAS }
@export_group("Entrenador")
## Entrenador (TRAINER_X = data/trainers/x.tres): al hablarle lucha con las frases de su TrainerData
## (intro_text, lose_text); ya vencido dice `mensaje` (o su after_text). Vacío = no es entrenador.
@export var entrenador := ""
## Si te ve, se acerca con el «!» y lucha (Campo3DBW2, como RpgTrainerSight del mapa 2D).
@export var vision_tipo := Vision.NINGUNA
## Casillas que ve.
@export_range(0, 15) var vision := 0
@export_group("")

## Casilla de la que sale mientras da un paso (también la ocupa).
var origen := Vector2i.ZERO
var _rng := RandomNumberGenerator.new()
var _espera := 0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	if hoja == null and graficos != null:
		hoja = graficos.texture
	super._ready()
	if cartel:
		sprite.visible = false
		comportamiento = Comportamiento.QUIETO
	if semilla != 0:
		_rng.seed = semilla
	else:
		_rng.randomize()
	_espera = _nueva_espera()


## Lo pone en su casilla del mapa (lo llama Campo3DBW2 cuando el mapa ya tiene el terreno).
func iniciar(m: Mapa3DBW2) -> void:
	mapa = m
	colocar(en_casilla, mirando)
	origen = casilla


## ¿Está en la casilla `c` (o saliendo de ella)?
func ocupa(c: Vector2i) -> bool:
	return c == casilla or (moviendo and c == origen)


## Se gira hacia `dir` (p. ej. hacia el jugador al hablarle).
func mirar_a(dir: int) -> void:
	direccion = dir
	_cuadro(0)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint() or mapa == null:
		return
	if moviendo:
		_avanzar()
		return
	if bloqueado or comportamiento == Comportamiento.QUIETO:
		return
	_espera -= 1
	if _espera > 0:
		return
	_espera = _nueva_espera()
	var dir := _rng.randi_range(RpgConst.DIR_SOUTH, RpgConst.DIR_EAST)
	if comportamiento == Comportamiento.MIRAR:
		mirar_a(dir)
	else:
		intentar_paso(dir)


func _nueva_espera() -> int:
	return ESPERAS[_rng.randi_range(0, ESPERAS.size() - 1)]


## Un paso hacia `dir` si no sale de su radio y Mapa3DBW2.puede_pasar le deja; si no, se gira.
func intentar_paso(dir: int, forzar := false) -> bool:
	direccion = dir
	var destino := casilla + _vector(dir)
	var lejos := absi(destino.x - en_casilla.x) > radio or absi(destino.y - en_casilla.y) > radio
	if not forzar and (lejos or not mapa.puede_pasar(casilla, destino)):
		_cuadro(0)
		return false
	origen = casilla
	_desde = position
	_hasta = Mapa3DBW2.centro_casilla(destino)
	casilla = destino
	_paso = 0
	_duracion = FOTOGRAMAS_ANDAR
	_pie = 1 - _pie
	moviendo = true
	return true
