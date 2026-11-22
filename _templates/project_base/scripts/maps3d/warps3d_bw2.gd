class_name Warps3DBW2
extends Node
## Los warps de un mapa 3D de B2W2: entrar y salir de interiores, accesos y rutas como en el juego.
## Los lee del JSON del mapa («warps», que tools/rpg/build_bw2_mapa3d.py copia de
## res/field/events/<zona>.json: ZoneWarp de include/field/zone.h). Lo crea Campo3DBW2.
##
## Cuándo se coge un warp (src/ov036/fieldmap_event.c):
##   - De pared (CheckWallWarpEvent): empujando contra una casilla que no deja pasar. Si el jugador
##     está sobre un felpudo (WARP_TRANSITION_MAT) y empuja al revés de su dirección, ese; si no, el
##     warp de la casilla de delante, si se empuja al revés de su dirección (CheckWarpDirectionMatch).
##   - Pisándolo (CheckWarpMapChangeEvent): los de tipo ninguno, baldosa y acceso (IsStepOnWarp).
## Un warp de varias casillas lleva a la misma columna (o fila) del de llegada
## (ZoneWarp_CalcPosWeightBitsGrid). Sin mapa de destino (aún no generado), no hace nada, como un warp
## sin destino de B2W2 (IsWarpZoneOrWarpID0xFFFF).
##
## Salida (EventWarpSequence_CreateOut, src/ov036/entrance_camera.c), según el tipo del warp:
##   felpudo / ninguno (RunPlain): la música del destino, SEQ_SE_KAIDAN (salvo con la transición del
##     edificio) y la transición de salida.
##   entrar (RunObjectAnime): la música del destino, un paso hacia el warp, SEQ_SE_KAIDAN y la
##     transición.
##   puerta (EntranceEffect_CreateB): un paso hacia la puerta, la música y la transición (la animación
##     de la puerta aún no: B2W2 abre el prop de la puerta).
##   acceso (RunFadeSe): la música, SEQ_SE_FLD_102 y la transición del edificio.
## Llegada (EventWarpSequence_CreateIn), al warp de destino, mirando hacia su dirección:
##   felpudo / ninguno: la transición de entrada (el jugador se queda sobre el warp).
##   entrar: la transición y un paso hacia delante.
##   puerta: la transición, el jugador aparece y da un paso.
##   acceso: la transición del edificio.
## Y después el cartel del lugar (EventWarpSequenceIn_ShowPlaceName).
##
## Qué transición: las tablas de EventGameTransition_LookupExitEffect / LookupEntranceEffect con el
## tipo de efecto de las dos zonas («efecto_transicion» del JSON: GetMapTransitionEffectType); p. ej.
## de la ciudad (0) al acceso (2), la cortinilla hacia donde se mira al salir y el fundido a negro al
## entrar; del acceso a la ruta, el fundido al salir y la cortinilla al llegar.

## Tablas [efecto de la zona de salida][efecto de la de llegada] -> TransicionBW2.
const TABLA_SALIDA := [[9, 2, 9, 4, 9, 0], [0, 0, 0, 4, 0, 0], [0, 0, 2, 0, 0, 0],
	[1, 1, 1, 0, 1, 0], [9, 0, 9, 0, 2, 0], [0, 0, 0, 0, 0, 0]]
const TABLA_ENTRADA := [[9, 2, 0, 0, 9, 0], [0, 0, 0, 0, 0, 0], [9, 0, 2, 0, 9, 0],
	[1, 1, 1, 0, 1, 0], [9, 0, 0, 0, 2, 0], [0, 0, 0, 0, 0, 0]]
## Los que se cogen al pisarlos (IsStepOnWarp).
const DE_PISAR := ["ninguno", "baldosa", "acceso"]
const SONIDO_SALIDA := "res://audio/sfx/field/warp_salida.ogg"
const SONIDO_ACCESO := "res://audio/sfx/field/warp_acceso.ogg"
const DIR_ESCENAS := "res://scenes/maps3d/"
const DIR_DATOS := "res://data/mapas3d/"

## La llegada pendiente (la pone la salida antes de cambiar de escena y la recoge el mapa de
## destino): {"zona", "warp", "desplazamiento", "tipo_salida", "entrada"}.
static var llegada: Dictionary = {}

var campo: Campo3DBW2
var mapa: Mapa3DBW2
var lista: Array = []
## Pasando por un warp (saliendo o llegando): el campo está parado.
var pasando := false
## Lo que se ha hecho, para las pruebas: «salir <zona>», «llegar <zona>».
var registro: PackedStringArray = []


func iniciar(c: Campo3DBW2) -> void:
	campo = c
	mapa = c.mapa
	name = "Warps"
	lista = mapa.info.get("warps", [])
	campo.jugador.choque.connect(_al_chocar)
	campo.jugador.paso_terminado.connect(_al_pisar)


## ¿Se llega a este mapa por un warp? (lo mira el mapa para no enseñar el cartel ni aclarar la
## pantalla todavía: lo hace la llegada).
static func llega_a(zona: String) -> bool:
	return not llegada.is_empty() and String(llegada.get("zona", "")) == zona


# --- Buscar ---------------------------------------------------------------------

## El índice del warp que ocupa la casilla `c` (-1 si no hay).
func indice_en(c: Vector2i) -> int:
	for i in lista.size():
		var w: Dictionary = lista[i]
		var o: Array = w["casilla"]
		if c.x >= int(o[0]) and c.x < int(o[0]) + int(w.get("ancho", 1)) \
				and c.y >= int(o[1]) and c.y < int(o[1]) + int(w.get("alto", 1)):
			return i
	return -1


## La dirección de un warp de B2W2 (la suya + 1: 1 arriba, 2 abajo, 3 izquierda, 4 derecha) en
## RpgConst.DIR_*.
static func direccion_nova(d: int) -> int:
	match d:
		1: return RpgConst.DIR_NORTH
		2: return RpgConst.DIR_SOUTH
		3: return RpgConst.DIR_WEST
		4: return RpgConst.DIR_EAST
	return RpgConst.DIR_NONE


static func opuesta(dir: int) -> int:
	match dir:
		RpgConst.DIR_NORTH: return RpgConst.DIR_SOUTH
		RpgConst.DIR_SOUTH: return RpgConst.DIR_NORTH
		RpgConst.DIR_WEST: return RpgConst.DIR_EAST
		RpgConst.DIR_EAST: return RpgConst.DIR_WEST
	return RpgConst.DIR_NONE


## CheckWarpDirectionMatch: se entra caminando al revés de la dirección del warp.
static func coincide(w: Dictionary, dir: int) -> bool:
	return dir != RpgConst.DIR_NONE and direccion_nova(int(w.get("direccion", 0))) == opuesta(dir)


static func de_pisar(w: Dictionary) -> bool:
	return String(w.get("tipo", "")) in DE_PISAR


## GetWarpForWalkIn: el warp de la casilla si se coge yendo hacia `dir` (-1 si no).
func warp_para_entrar(c: Vector2i, dir: int) -> int:
	var i := indice_en(c)
	if i < 0:
		return -1
	var w: Dictionary = lista[i]
	return i if de_pisar(w) or coincide(w, dir) else -1


static func escena_de(zona: String) -> String:
	return DIR_ESCENAS + zona + ".tscn"


## ¿Lleva a algún sitio? (el mapa de destino existe).
func tiene_destino(w: Dictionary) -> bool:
	return ResourceLoader.exists(escena_de(String(w.get("zona", ""))))


# --- Cuándo -----------------------------------------------------------------------

## CheckWallWarpEvent: empujando contra lo que no deja pasar.
func _al_chocar(dir: int) -> void:
	if pasando or campo.ocupado or campo.jugador.moviendo:
		return
	var aqui := campo.jugador.casilla
	var i := warp_para_entrar(aqui, dir)
	if i >= 0 and String(lista[i].get("tipo", "")) == "felpudo" and tiene_destino(lista[i]):
		salir(i, aqui)
		return
	var frente := aqui + Jugador3DBW2._vector(dir)
	i = warp_para_entrar(frente, dir)
	if i >= 0 and tiene_destino(lista[i]):
		salir(i, frente)


## CheckWarpMapChangeEvent: al acabar un paso sobre un warp de pisar.
func _al_pisar(c: Vector2i, _dir: int) -> void:
	if pasando or campo.ocupado:
		return
	var i := indice_en(c)
	if i >= 0 and de_pisar(lista[i]) and tiene_destino(lista[i]):
		salir(i, c)


# --- Salida -------------------------------------------------------------------------

## Sale por el warp `i`, cogido en la casilla `en`. Corrutina: acaba cambiando de escena.
func salir(i: int, en: Vector2i) -> void:
	var w: Dictionary = lista[i]
	var zona := String(w["zona"])
	var info_destino := leer_datos(zona)
	pasando = true
	campo._parar()
	registro.append("salir " + zona)
	var o: Array = w["casilla"]
	var desplazamiento := 0
	if int(w.get("ancho", 1)) > 1:
		desplazamiento = en.x - int(o[0])
	elif int(w.get("alto", 1)) > 1:
		desplazamiento = en.y - int(o[1])
	var efecto_aqui := clampi(int(mapa.info.get("efecto_transicion", 0)), 0, 5)
	var efecto_alli := clampi(int(info_destino.get("efecto_transicion", 0)), 0, 5)
	var t_salida: int = TABLA_SALIDA[efecto_aqui][efecto_alli]
	var t_entrada: int = TABLA_ENTRADA[efecto_aqui][efecto_alli]
	var jugador := campo.jugador
	var dir := jugador.direccion
	var tipo := String(w.get("tipo", ""))
	match tipo:
		"entrar", "puerta":
			# Un paso hacia el warp (EventWarpSequence_StartWalkTask: hacia donde mira).
			_musica_del_destino(info_destino)
			if jugador.casilla != en:
				jugador.intentar_paso(dir, true)
				while jugador.moviendo:
					await get_tree().physics_frame
			if t_salida != TransicionBW2.EDIFICIO:
				_sonido(SONIDO_SALIDA)
		"acceso":
			_musica_del_destino(info_destino)
			_sonido(SONIDO_ACCESO)
			t_salida = TransicionBW2.EDIFICIO
		_:
			_musica_del_destino(info_destino)
			if t_salida != TransicionBW2.EDIFICIO:
				_sonido(SONIDO_SALIDA)
	await TransicionBW2.salir(t_salida, dir)
	llegada = {"zona": zona, "warp": int(w.get("warp", 0)), "desplazamiento": desplazamiento,
		"entrada": t_entrada}
	# Guardar después apunta el sitio nuevo; el de este mapa ya no vale para volver.
	GameState.return_scene = ""
	get_tree().change_scene_to_file(escena_de(zona))


## FieldSnd_SetZoneBGM: la música de la zona de destino suena ya al salir.
func _musica_del_destino(info_destino: Dictionary) -> void:
	var pista := Mapa3DBW2.musica_de_info(info_destino, RpgSeason.current())
	if pista != null:
		RpgMusic.play(pista, get_tree())


func _sonido(ruta: String) -> void:
	if not ResourceLoader.exists(ruta):
		return
	var p := AudioStreamPlayer.new()
	p.stream = load(ruta)
	p.bus = &"SFX"
	# En la raíz: sigue sonando al cambiar de escena.
	get_tree().root.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


static func leer_datos(zona: String) -> Dictionary:
	var ruta := DIR_DATOS + zona + ".json"
	if not FileAccess.file_exists(ruta):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return d if d is Dictionary else {}


# --- Llegada --------------------------------------------------------------------------

## Si se llega por un warp: coloca al jugador en el warp de llegada y hace la entrada. Lo llama
## Campo3DBW2 al empezar. Devuelve si había llegada.
func llegar() -> bool:
	if not llega_a(String(mapa.info.get("zona", ""))):
		return false
	var datos := llegada
	llegada = {}
	var n := int(datos.get("warp", 0))
	if n < 0 or n >= lista.size():
		RpgMapTravel.set_black(false)
		return false
	var w: Dictionary = lista[n]
	var o: Array = w["casilla"]
	var c := Vector2i(int(o[0]), int(o[1]))
	var d := int(datos.get("desplazamiento", 0))
	if int(w.get("ancho", 1)) > 1:
		c.x += clampi(d, 0, int(w["ancho"]) - 1)
	elif int(w.get("alto", 1)) > 1:
		c.y += clampi(d, 0, int(w["alto"]) - 1)
	var dir := direccion_nova(int(w.get("direccion", 0)))
	if dir == RpgConst.DIR_NONE:
		dir = campo.jugador.direccion
	campo.jugador.colocar(c, dir)
	_entrada(w, int(datos.get("entrada", TransicionBW2.FUNDIDO_NEGRO)))
	return true


func _entrada(w: Dictionary, t_entrada: int) -> void:
	pasando = true
	campo._parar()
	var jugador := campo.jugador
	var tipo := String(w.get("tipo", ""))
	registro.append("llegar " + String(mapa.info.get("zona", "")))
	# Dos fotogramas para que el mapa ya esté dibujado al descubrirlo.
	await get_tree().process_frame
	await get_tree().process_frame
	match tipo:
		"entrar", "puerta":
			await TransicionBW2.entrar(t_entrada, jugador.direccion)
			jugador.intentar_paso(jugador.direccion, true)
			while jugador.moviendo:
				await get_tree().physics_frame
		"acceso":
			await TransicionBW2.entrar(TransicionBW2.EDIFICIO, jugador.direccion)
		_:
			await TransicionBW2.entrar(t_entrada, jugador.direccion)
	pasando = false
	campo._soltar()
	mapa.mostrar_lugar()
