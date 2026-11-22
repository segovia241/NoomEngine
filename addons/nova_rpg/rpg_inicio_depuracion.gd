class_name RpgInicioDepuracion
extends RefCounted
## «Probar desde aquí» (editor de mapas de Nova, Ctrl+F5; docs/EDITOR_MAPAS_DISENO.md, 3.6): el juego
## arranca directamente en un mapa, con el jugador en una casilla y mirando a una dirección, sin pasar
## por el título ni la presentación.
##
## La petición llega de una de estas dos formas (se lee una sola vez, la primera vez que se pide):
##   - un argumento de usuario (después del «--»): `--nova-inicio=<ruta_res>@<x>,<y>,<dir>`, el que
##     pone `PlayTool.jugar_mapa` de Nova;
##   - un archivo temporal `user://nova_inicio.txt` con el mismo texto (`<ruta_res>@<x>,<y>,<dir>`),
##     que se borra al leerlo (vale para un único arranque; `guardar` lo escribe).
## `dir` es la de RpgConst (1 sur, 2 norte, 3 oeste, 4 este) y es opcional (sur).
##
## RpgMap la usa en dos sitios (solo si el mapa es el de la petición, y solo la primera vez):
##   - `_ready`: `preparar_partida`, una partida de depuración si no hay ninguna en marcha (la
##     guardada, si existe; si no, o si no tiene equipo, un equipo y unos objetos de prueba);
##   - `_finish_setup`, justo antes de `_on_map_ready`: `aplicar`, que coloca al jugador.
## No necesita GameState (es de la plantilla) y vale para cualquier mapa, también los que no llaman a
## GameState.restore_player. Sin petición no hace nada.

const ARG := "--nova-inicio="
const ARCHIVO := "user://nova_inicio.txt"
## Equipo de prueba (especie, nivel) y objetos (id, cantidad) de la partida de depuración.
const EQUIPO_PRUEBA := [["pikachu", 20], ["eevee", 18], ["lucario", 22]]
const OBJETOS_PRUEBA := [[&"potion", 10], [&"superpotion", 5], [&"pokeball", 20], [&"repel", 5], [&"escaperope", 3]]

static var _leida := false
static var _peticion := {}
static var _partida_lista := false
static var _aplicada := false


## La petición: {"ruta": String, "casilla": Vector2i, "direccion": int}, o {} si no hay.
static func leer() -> Dictionary:
	if not _leida:
		_leida = true
		_peticion = _buscar()
	return _peticion


## Vuelve a leer la petición la próxima vez (pruebas).
static func reiniciar() -> void:
	_leida = false
	_peticion = {}
	_partida_lista = false
	_aplicada = false


static func _buscar() -> Dictionary:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(ARG):
			var p := analizar(a.substr(ARG.length()))
			if p.is_empty():
				push_warning("RpgInicioDepuracion: petición mal formada «%s»" % a)
			return p
	if FileAccess.file_exists(ARCHIVO):
		var texto := FileAccess.get_file_as_string(ARCHIVO).strip_edges()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ARCHIVO))   # solo vale para un arranque
		var p2 := analizar(texto)
		if p2.is_empty():
			push_warning("RpgInicioDepuracion: %s mal formado «%s»" % [ARCHIVO, texto])
		return p2
	return {}


## «<ruta_res>@<x>,<y>[,<dir>]» -> {"ruta", "casilla", "direccion"} ({} si no se entiende).
static func analizar(texto: String) -> Dictionary:
	var at := texto.rfind("@")
	if at <= 0:
		return {}
	var ruta := texto.substr(0, at).strip_edges()
	var nums := texto.substr(at + 1).split(",")
	if nums.size() < 2 or nums.size() > 3:
		return {}
	for n in nums:
		if not n.strip_edges().is_valid_int():
			return {}
	if not ruta.begins_with("res://"):
		ruta = "res://" + ruta.trim_prefix("/")
	var dir := int(nums[2]) if nums.size() == 3 else RpgConst.DIR_SOUTH
	if dir < RpgConst.DIR_SOUTH or dir > RpgConst.DIR_EAST:
		dir = RpgConst.DIR_SOUTH
	return {"ruta": ruta, "casilla": Vector2i(int(nums[0]), int(nums[1])), "direccion": dir}


## El texto de una petición: «<ruta_res>@<x>,<y>,<dir>».
static func texto_de(ruta: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH) -> String:
	return "%s@%d,%d,%d" % [ruta, casilla.x, casilla.y, direccion]


## El argumento de usuario de una petición (va después del «--»).
static func argumento(ruta: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH) -> String:
	return ARG + texto_de(ruta, casilla, direccion)


## Escribe la petición en el archivo temporal (para el próximo arranque de este proyecto).
static func guardar(ruta: String, casilla: Vector2i, direccion: int = RpgConst.DIR_SOUTH) -> Error:
	var f := FileAccess.open(ARCHIVO, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(texto_de(ruta, casilla, direccion))
	f.close()
	return OK


## ¿Hay una petición para este mapa? (la ruta coincide con su escena).
static func es_para(mapa: RpgMap) -> bool:
	var p := leer()
	return not p.is_empty() and mapa != null and mapa.scene_file_path == String(p["ruta"])


## (RpgMap._ready) Partida de depuración, una vez: si no hay equipo, la partida guardada (si la hay)
## y, si sigue sin equipo, el equipo y los objetos de prueba.
static func preparar_partida(mapa: RpgMap) -> void:
	if _partida_lista or not es_para(mapa):
		return
	_partida_lista = true
	if not PlayerData.current.party.is_empty():
		return
	if PlayerData.has_save():
		PlayerData.load_game()
	var pd := PlayerData.current
	if pd.party.is_empty():
		for e in EQUIPO_PRUEBA:
			var pk := PartyPokemon.create(String(e[0]), int(e[1]))
			if pk != null:
				pd.add_to_party(pk)
		for o in OBJETOS_PRUEBA:
			pd.bag.add(o[0], int(o[1]))
		print("RpgInicioDepuracion: partida de depuración con el equipo de prueba (%d Pokémon)" % pd.party.size())
	else:
		print("RpgInicioDepuracion: partida de depuración con la partida guardada (%d Pokémon)" % pd.party.size())


## (RpgMap._finish_setup, antes de _on_map_ready) Coloca al jugador en la casilla de la petición,
## mirando a su dirección. Solo la primera vez y si el mapa es el de la petición. Devuelve true si
## lo hizo.
static func aplicar(mapa: RpgMap) -> bool:
	if _aplicada or not es_para(mapa) or mapa.player == null:
		return false
	_aplicada = true
	preparar_partida(mapa)
	var p := leer()
	var c: Vector2i = p["casilla"]
	if not mapa.is_inside(c.x, c.y):
		push_warning("RpgInicioDepuracion: la casilla %s está fuera de %s; el jugador se queda donde estaba" % [c, mapa.scene_file_path])
		return false
	var jugador := mapa.player
	jugador.move_to_map_coords(c.x, c.y)
	jugador.object_event_turn(int(p["direccion"]))
	jugador.trigger_ground_effects_on_move = true
	jugador.sync_visual()
	print("RpgInicioDepuracion: %s en (%d, %d) mirando a %d" % [mapa.scene_file_path, c.x, c.y, int(p["direccion"])])
	return true
