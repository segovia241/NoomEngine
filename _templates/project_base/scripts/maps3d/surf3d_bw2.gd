class_name Surf3DBW2
extends Node
## Surf en un mapa 3D de B2W2 (lo lleva Campo3DBW2). Como B2W2:
## - El agua es la casilla con TILE_FLAG_WATER (0x2 en los 16 bits de arriba del tipo,
##   include/field/field_map.h) que no bloquea; a pie no se entra en ella.
## - La orilla (TILE_CLASS_SURF_EDGE 0x41 / 0x44) es una franja con colisión entre la tierra y el
##   agua: se salta por encima (dos casillas).
## - Empezar (CheckSurfHeightAllow, src/ov036/field_player.c; CheckSurfBeginTiles, map_attr.c):
##   mirando al agua o a una orilla, sin surfear, sobre una casilla que no bloquea y con el agua a
##   la misma altura o menos de SURF_HEIGHT_MAX (20) por debajo. FieldSurfTCB_Callback: el Pokémon
##   aparece en el agua, se espera 15 fotogramas y el jugador salta (una casilla, o dos por encima
##   de la orilla) y cambia a la hoja de Surf.
## - Surfeando solo se anda por el agua (Mapa3DBW2.puede_pasar). Al empujar hacia tierra (sin
##   colisión ni agua; por encima de la orilla si la hay) se baja de un salto
##   (fieldmap_event.c: EventSurfExit_Create).
## El Pokémon es el `surf_blob.png` del Surf 2D de Nova (RpgFieldEffects.start_surf_blob) y se mece
## como allí (UpdateBobbingEffect); la hoja del jugador, `graphics/characters/bw2/<nate|rosa>/surf.png`.

const FLAG_COLISION := 0x1
const FLAG_AGUA := 0x2
const CLASE_ORILLA := 0x41
const CLASE_ORILLA_44 := 0x44
## SURF_HEIGHT_MAX (field_player.c).
const ALTURA_MAX := 20.0
## SURF_STATE_WAIT: fotogramas con el Pokémon ya en el agua antes de saltar.
const ESPERA := 15
## Fotogramas del salto por casilla y altura del salto (en píxeles de la hoja).
const FOTOGRAMAS_SALTO := 16
const ALTURA_SALTO := 8.0
## El Pokémon, entre la sombra (24) y el sprite (28): el jugador le queda delante.
## La montura: en su sitio, con el plano de profundidad a la mitad que el jugador (los efectos de B2W2
## van con objectProjectionMatrixOffset / 2): siempre queda detrás de él.
const ADELANTO_POKEMON := 0.0
const PROFUNDIDAD_POKEMON := Jugador3DBW2.PROFUNDIDAD / 2.0
## Centro del Pokémon sobre los pies del jugador, en píxeles de la hoja (en 2D, centro del jugador + 8).
const SUBIR_POKEMON := 8.0
const HOJA_POKEMON := "res://graphics/field_effects/surf_blob.png"
## SynchronizeSurfAnim: dirección -> fotograma (el este, el del oeste volteado).
const FOTOGRAMA_POKEMON := {RpgConst.DIR_SOUTH: 0, RpgConst.DIR_NORTH: 1, RpgConst.DIR_WEST: 2, RpgConst.DIR_EAST: 2}

var mapa: Mapa3DBW2
## El Pokémon sobre el que se surfea (mientras se surfea o salta).
var pokemon: Billboard3DBW2
## Haciendo el salto de entrada o de salida.
var saltando := false
## Vaivén del Pokémon y del jugador (UpdateBobbingEffect): en píxeles de la hoja, 0 a -4.
var vaiven := 0
var _velocidad := -1
var _reloj := 0
## Dónde está el Pokémon (INF = bajo el jugador).
var _pokemon_en := Vector3.INF


static func tipo_en(m: Mapa3DBW2, c: Vector2i) -> int:
	var t := m.terreno_en(Mapa3DBW2.centro_casilla(c))
	return int(t["tipo"]) if not t.is_empty() else Mapa3DBW2.SIN_TIPO


static func _flags(tipo: int) -> int:
	return (tipo >> 16) & 0xffff


## ¿Agua por la que se surfea? (flag de agua y no bloquea).
static func es_agua(m: Mapa3DBW2, c: Vector2i) -> bool:
	var tipo := tipo_en(m, c)
	return tipo != Mapa3DBW2.SIN_TIPO and (_flags(tipo) & FLAG_AGUA) != 0 and not m.bloquea(c)


## ¿Orilla (MapTile_IsSurfEdge)?
static func es_orilla(m: Mapa3DBW2, c: Vector2i) -> bool:
	var tipo := tipo_en(m, c)
	return tipo != Mapa3DBW2.SIN_TIPO and (tipo & 0xffff) in [CLASE_ORILLA, CLASE_ORILLA_44]


## ¿Tierra a la que se baja del agua? (ni colisión ni agua).
static func es_tierra(m: Mapa3DBW2, c: Vector2i) -> bool:
	var tipo := tipo_en(m, c)
	return tipo != Mapa3DBW2.SIN_TIPO and (_flags(tipo) & (FLAG_COLISION | FLAG_AGUA)) == 0 and not m.bloquea(c)


## La regla del agua para Mapa3DBW2.puede_pasar: surfeando, solo al agua; a pie, nunca al agua.
static func permite_paso(m: Mapa3DBW2, surfeando: bool, hacia: Vector2i) -> bool:
	return es_agua(m, hacia) == surfeando


## El Pokémon del equipo que sabe `movimiento` (el primero) o null: el que sale en el corte de la MO.
static func pokemon_con_mo(movimiento := "surf") -> PartyPokemon:
	var pd := PlayerData.current
	if pd != null:
		for p: PartyPokemon in pd.party:
			if p != null and p.knows_move(movimiento):
				return p
	return null


## ¿El equipo tiene un Pokémon con Surf (o está el flag de depuración «surf_sin_pokemon»)? Devuelve
## su mote ("" si no hay ninguno; el del flag, «tu Pokémon»).
static func pokemon_con_surf() -> String:
	var pd := PlayerData.current
	if pd != null:
		for p: PartyPokemon in pd.party:
			if p != null and p.knows_move("surf"):
				return p.display_name()
	if GameFlags.is_on("surf_sin_pokemon"):
		return "tu POKéMON"
	return ""


## Casilla del agua a la que saltaría el jugador mirando a `dir` desde su casilla, o (-1, -1) si no
## puede empezar a surfear (CheckSurfHeightAllow + CheckSurfBeginTiles).
func destino_entrada(dir: int) -> Vector2i:
	var j := mapa.jugador
	var nada := Vector2i(-1, -1)
	if j.surfeando or mapa.bloquea(j.casilla):
		return nada
	var v := Jugador3DBW2._vector(dir)
	var frente := j.casilla + v
	var destino := frente
	if es_orilla(mapa, frente):
		destino = frente + v
	elif (_flags(tipo_en(mapa, frente)) & FLAG_AGUA) == 0 or mapa.bloquea(frente):
		return nada
	if not es_agua(mapa, destino):
		return nada
	var bajada := j.position.y - mapa.altura_en(Mapa3DBW2.centro_casilla(frente))
	if bajada < -0.01 or bajada >= ALTURA_MAX:
		return nada
	return destino


## Casilla de tierra a la que bajaría el jugador surfeando hacia `dir`, o (-1, -1).
func destino_salida(dir: int) -> Vector2i:
	var j := mapa.jugador
	if not j.surfeando:
		return Vector2i(-1, -1)
	var v := Jugador3DBW2._vector(dir)
	var destino := j.casilla + v
	if es_orilla(mapa, destino):
		destino += v
	if not es_tierra(mapa, destino) or (mapa.campo != null and mapa.campo.ocupada(destino)):
		return Vector2i(-1, -1)
	return destino


## Empieza a surfear hacia `destino` (FieldSurfTCB_Callback). Corrutina.
func entrar(destino: Vector2i) -> void:
	var j := mapa.jugador
	saltando = true
	_crear_pokemon()
	_pokemon_en = Mapa3DBW2.centro_casilla(destino)
	_pokemon_en.y = mapa.altura_en(_pokemon_en)
	for i in ESPERA:
		await get_tree().physics_frame
	await _saltar(destino)
	j.surfeando = true
	j.cambiar_hoja(hoja_surf())
	_pokemon_en = Vector3.INF
	saltando = false


## Baja del agua a `destino` (EventSurfExit). Corrutina.
func salir(destino: Vector2i) -> void:
	var j := mapa.jugador
	saltando = true
	# El Pokémon se queda donde estaba mientras el jugador salta.
	_pokemon_en = j.position
	vaiven = 0
	j.surfeando = false
	j.cambiar_hoja(mapa.hoja_jugador if mapa.hoja_jugador != null else mapa._hoja_por_aspecto())
	await _saltar(destino)
	if pokemon != null:
		pokemon.queue_free()
		pokemon = null
	_pokemon_en = Vector3.INF
	j.elevacion = 0.0
	saltando = false


## Pone al jugador surfeando donde está, sin salto (al Continuar una partida guardada en el agua).
func ponerse_a_surfear() -> void:
	_crear_pokemon()
	mapa.jugador.surfeando = true
	mapa.jugador.cambiar_hoja(hoja_surf())


## Hoja de Surf del jugador (la de Nate o Rosa según PlayerData.appearance).
static func hoja_surf() -> Texture2D:
	var chica := PlayerData.current != null and PlayerData.current.appearance == 1
	var ruta := "res://graphics/characters/bw2/%s/surf.png" % ("rosa" if chica else "nate")
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


func _crear_pokemon() -> void:
	if pokemon != null:
		return
	var tex: Texture2D = load(HOJA_POKEMON) if ResourceLoader.exists(HOJA_POKEMON) else null
	pokemon = Billboard3DBW2.new(tex, Vector2i(32, 32))
	pokemon.name = "PokemonSurf"
	pokemon.ancla = Vector2(0.5, 0.5)
	mapa.jugador.add_child(pokemon)


## Salto del jugador de su casilla a `destino` (ACMD_JUMP_1 / ACMD_JUMP_2): en línea recta con
## una parábola de `ALTURA_SALTO` píxeles por encima.
func _saltar(destino: Vector2i) -> void:
	var j := mapa.jugador
	var desde := j.position
	var hasta := Mapa3DBW2.centro_casilla(destino)
	hasta.y = mapa.altura_en(hasta)
	var casillas := maxi(1, absi(destino.x - j.casilla.x) + absi(destino.y - j.casilla.y))
	var n := FOTOGRAMAS_SALTO * casillas
	j.casilla = destino
	for i in range(1, n + 1):
		await get_tree().physics_frame
		var t := float(i) / n
		var p := desde.lerp(hasta, t)
		p.y = lerpf(desde.y, hasta.y, t)
		j.position = p
		j.elevacion = 4.0 * t * (1.0 - t) * ALTURA_SALTO * Jugador3DBW2.PIXEL_BW2 * (1.0 + 0.5 * (casillas - 1))
	j.position = hasta
	j.elevacion = 0.0


func _physics_process(_delta: float) -> void:
	if mapa == null or mapa.jugador == null:
		return
	var j := mapa.jugador
	if not j.surfeando or saltando:
		return
	# UpdateBobbingEffect: cada 4 fotogramas un píxel; cada 16 cambia de sentido.
	_reloj = (_reloj + 1) & 0xffff
	if (_reloj & 3) == 0:
		vaiven += _velocidad
	if (_reloj & 15) == 0:
		_velocidad = -_velocidad
	j.elevacion = -vaiven * Jugador3DBW2.PIXEL_BW2


## Coloca el Pokémon (lo llama Campo3DBW2 después de la cámara, como los sprites).
func ajustar_a_pantalla(cam: Camera3D, alto: float, escala: int) -> void:
	if pokemon == null:
		return
	var j := mapa.jugador
	pokemon.fotograma = FOTOGRAMA_POKEMON.get(j.direccion, 0)
	pokemon.voltear = j.direccion == RpgConst.DIR_EAST
	pokemon.actualizar_material()
	var pie := _pokemon_en if _pokemon_en != Vector3.INF else j.global_position
	var subir := SUBIR_POKEMON + (-vaiven if j.surfeando and not saltando else 0)
	pokemon.colocar(cam, alto, pie, ADELANTO_POKEMON, escala, subir, PROFUNDIDAD_POKEMON)
