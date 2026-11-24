class_name ScriptMapa3DBW2
extends Node
## Los scripts .pks en un mapa 3D (docs/EDITOR_MAPAS_3D_TILES.md, «Scripts»): el VM de NovaScript
## (PksScriptContext) espera un RpgMap; esto le da lo mismo que usan sus comandos sobre el mapa 3D:
## la caja de mensajes (la de Campo3DBW2), el jugador y los objetos (Jugador3DBW2 / Personaje3DBW2 tienen
## los métodos de ObjectEvent que piden: facing_direction, current_coords, freeze, face_player…), las
## tareas de cada fotograma, frame_count / new_keys, la música y el clima. Lo crea Campo3DBW2 (hijo
## «Scripts»).
##
## Funcionan los comandos de mensajes (msgbox de todos los tipos, message, waitmessage, closemessage,
## yesno, multichoice, msgstyle), lock / release, faceplayer, flags y vars (setflag, goto_if_set, compare…),
## objetos (giveitem, finditem…), música y sonidos, setweather, delay, fadescreen, warp a mapas 2D,
## special y las pantallas. No hay aún: applymovement sobre los NPC 3D, cámara de evento, globos y combates
## de entrenador desde el script.

var campo: Campo3DBW2
var mapa: Mapa3DBW2
var frame_count := 0
var tasks: Array = []
## Lo que el VM mira del RpgMap y aquí no hay.
var event_camera = null
var field_effects = null


func iniciar(c: Campo3DBW2) -> void:
	campo = c
	mapa = c.mapa
	name = "Scripts"
	scene_file_path = mapa.scene_file_path


# --- Lo que usan los comandos ----------------------------------------------------------------------

var message_box: RpgMessageBox:
	get:
		return campo.caja

var player:
	get:
		return campo.jugador

## El jugador y los personajes (como RpgMap.objects, que también tiene al jugador).
var objects: Array:
	get:
		var out: Array = [campo.jugador]
		for p in campo.personajes:
			if is_instance_valid(p):
				out.append(p)
		return out

var new_keys: int:
	get:
		return campo.nuevas

var held_keys: int:
	get:
		return campo.mantenidas

var music: RpgMusicTrack:
	get:
		return mapa.musica_del_mapa()

## Con los controles bloqueados el campo está parado (Campo3DBW2._parar / _soltar).
var player_controls_locked: bool:
	get:
		return campo.ocupado
	set(v):
		if v and not campo.ocupado:
			campo._parar()
		elif not v and campo.ocupado:
			campo._soltar()

var global_position: Vector2:
	get:
		return Vector2.ZERO


func add_task(t) -> Variant:
	tasks.append(t)
	return t


## ¿Hay un script en marcha?
func ocupado() -> bool:
	return not tasks.is_empty()


func event_cam() -> Variant:
	return null


func remove_object(o) -> void:
	if o is Personaje3DBW2:
		campo.personajes.erase(o)
		(o as Node).queue_free()


func refresh_weather_with_fade() -> void:
	mapa.refresh_weather_with_fade()


func refresh_season(_animado := false) -> void:
	pass


func show_season_banner(_a = null, _b = null) -> Variant:
	return null


func spawn_hidden_object(_id = null) -> void:
	pass


func request_battle(info: Dictionary) -> void:
	push_warning("ScriptMapa3DBW2: los combates desde un script aún no van en los mapas 3D (%s)" % info)


## Cada fotograma (lo llama Campo3DBW2 tras la caja de mensajes): las tareas (los scripts en marcha).
func paso() -> void:
	frame_count += 1
	for t in tasks.duplicate():
		t.run()
	tasks = tasks.filter(func(t) -> bool: return not t.done)


## Corre la etiqueta `etiqueta` de `ruta` (.pks) con `quien` como objeto del script (o null). Corrutina:
## vuelve cuando el script acaba. Devuelve false si no se pudo empezar.
func correr(ruta: String, etiqueta: String, quien = null) -> bool:
	var ctx := NovaScript.run(self, ruta, etiqueta, quien)
	if ctx == null:
		return false
	while not ctx.done:
		await campo.fotograma
	return true
