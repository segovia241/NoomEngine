class_name NovaScript
extends RefCounted
## Scripts .pks del juego (el lenguaje de Poryscript): lo que el juego y el resto de Nova usan.
## Guía completa: docs/SCRIPTING.md.
##
##   NovaScript.load_program("res://scripts/maps/map_test.pks")  # compila (con caché)
##   NovaScript.run(map, "res://scripts/maps/map_test.pks", "MapTest_EventScript_Joven", npc)
##
## Flags y vars (como en pokeemerald; se guardan con la partida, en PlayerData.flags):
##   NovaScript.set_flag("FLAG_RECIBIO_LUCARIO", true)    NovaScript.get_flag("FLAG_...")
##   NovaScript.set_var("VAR_HISTORIA", 3)                 NovaScript.get_var("VAR_HISTORIA")
##   FLAG_TEMP_* y VAR_TEMP_* se borran al cambiar de mapa; VAR_RESULT, VAR_0x8000-0x800F y
##   STR_VAR_1-3 viven solo en memoria. Los entrenadores vencidos: defeated(TRAINER_X).
##
## Ampliar el lenguaje sin tocar el addon (ver docs/SCRIPTING.md, «Añadir comandos»):
##   NovaScript.register_command("curar_equipo", func(ctx, args): ...)   # comando nuevo
##   NovaScript.register_special("HealPlayerParty", func(ctx): ...)      # special(Nombre)
##   NovaScript.register_placeholder("RIVAL", func(): return "Matís")    # {RIVAL} en los textos
##   NovaScript.register_constant("MI_CONSTANTE", 7)

const CONSTANTS := "res://addons/nova_script/config/constants.json"
const MOVEMENTS := "res://addons/nova_script/config/movements.json"
const TRAINERS_DIR := "res://data/trainers"
## Prefijo de las claves en PlayerData.flags.
const FLAG_KEY := "flag:"
const VAR_KEY := "var:"
const TRAINER_KEY := "trainer:"

## Resultados de combate (gBattleOutcome / B_OUTCOME_* de pokeemerald).
const OUTCOME_WON := 1
const OUTCOME_LOST := 2
const OUTCOME_DREW := 3
const OUTCOME_RAN := 4
const OUTCOME_CAUGHT := 7

## Comandos: nombre -> Callable(ctx: PksScriptContext, args: Array) -> Variant (ver PksCommands).
static var commands: Dictionary = {}
## special(Nombre) / specialvar(VAR, Nombre): nombre -> Callable(ctx) -> Variant (lo que devuelve
## va a la var de specialvar).
static var specials: Dictionary = {}
## Pantallas del juego que abren los comandos (pokemart...): nombre -> Callable(map: RpgMap,
## args: Array) -> Object con la señal `closed` (o null si no se pudo abrir). El juego las registra
## con register_screen; el script espera a que se cierren.
static var screens: Dictionary = {}
## {NOMBRE} en los textos: nombre -> Callable() -> String.
static var placeholders: Dictionary = {}
## Mapas por nombre (MAP_X de los scripts) -> ruta de la escena. Los que no estén aquí se buscan
## en MAP_DIRS («MAP_ROUTE_1» -> res://scenes/maps/route_1.tscn).
static var maps: Dictionary = {}
const MAP_DIRS: PackedStringArray = ["res://scenes/maps"]
## Músicas por nombre (MUS_X) -> ruta del RpgMusicTrack. Las que no estén aquí se buscan en
## MUSIC_DIRS («MUS_ROUTE_1» -> res://data/music/route_1.tres).
static var music_tracks: Dictionary = {}
const MUSIC_DIRS: PackedStringArray = ["res://data/music"]
## Música guardada por playbgm(X, TRUE) o savebgm(X) y la que se apagó con fadeoutbgm (la
## recupera fadeinbgm).
static var saved_music: RpgMusicTrack
## Fanfarrias (ME) por nombre -> ruta. Las que no estén aquí se buscan en FANFARE_DIRS
## («MUS_OBTAIN_ITEM» no existe: usa el nombre del archivo, p. ej. «item» -> res://audio/me/item.ogg).
static var fanfares: Dictionary = {}
const FANFARE_DIRS: PackedStringArray = ["res://audio/me"]
## La fanfarria que suena ahora (la música del mapa se pausa mientras tanto).
static var _fanfare: AudioStreamPlayer
static var paused_music: RpgMusicTrack
static var _constants: Dictionary = {}
static var _movements: Dictionary = {}
static var _programs: Dictionary = {}
static var _temp_flags: Dictionary = {}
static var _temp_vars: Dictionary = {}
static var _special_vars: Dictionary = {}
static var _loaded := false

## Script esperando a que acabe un combate: {path, pc, stack, map, object, kind, info,
## comparison}. RpgMap lo retoma al volver (resume_pending). Lo pone PksScriptContext.
static var pending: Dictionary = {}
## Resultado del último combate (OUTCOME_*): lo pone la escena de combate al terminar.
static var battle_outcome := 0
## La escena de combate lo pone al volver al mapa: así el mapa no repite sus scripts de llegada.
static var returning_from_battle := false
## Script que corre al llegar a un mapa (lo pone quien cambia de escena; RpgMap lo lanza con
## run_arrival_script): {map (escena), path, label, object (local_id de con quién se habla, o 0)}.
## Lo usa la vuelta tras perder: la frase de la enfermera (EventBattleLose de B2W2).
static var arrival_script: Dictionary = {}
## Clima puesto por setweather en cada mapa: ruta de la escena -> RpgWeather.Kind.
static var _map_weather: Dictionary = {}
## Movimientos de Nova que pokeemerald no tiene (los globos «...» y nota de B2W2).
const NOVA_MOVEMENTS := {
	"emote_ellipsis": ObjectEvent.MOVEMENT_ACTION_EMOTE_ELLIPSIS,
	"emote_note": ObjectEvent.MOVEMENT_ACTION_EMOTE_NOTE,
}


static func _ensure() -> void:
	if _loaded:
		return
	_loaded = true
	_constants = _read_json(CONSTANTS)
	_movements = _read_json(MOVEMENTS)
	PksCommands.register_all()


static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}


# ---------------------------------------------------------------------------
# Programas
# ---------------------------------------------------------------------------

## Compila (una vez) y devuelve el programa de un .pks. Si hay error, el programa lo lleva en
## `error` (y se avisa con push_error).
static func load_program(path: String, reload := false) -> PksProgram:
	_ensure()
	if not reload and _programs.has(path):
		return _programs[path]
	var p: PksProgram
	if not FileAccess.file_exists(path):
		p = PksProgram.new()
		p.path = path
		p.error = "%s: no existe el archivo" % path
	else:
		p = PksProgram.from_source(FileAccess.get_file_as_string(path), path)
	if not p.error.is_empty():
		push_error("NovaScript: " + p.error)
	_programs[path] = p
	return p


## ¿Está ya compilado (en la caché) el programa de `path`?
static func has_program(path: String) -> bool:
	return _programs.has(path)


## Compila un programa desde un texto y lo guarda en la caché con la ruta `path` (que no tiene por qué
## existir): así se ejecuta y se retoma tras un combate como uno de archivo. Lo usan los entrenadores
## configurados solo en el inspector (RpgTrainerSight.builtin_script).
static func add_program(path: String, source: String) -> PksProgram:
	_ensure()
	var p := PksProgram.from_source(source, path)
	if not p.error.is_empty():
		push_error("NovaScript: " + p.error)
	_programs[path] = p
	return p


## Olvida los programas compilados (para recargar los .pks cambiados).
static func clear_cache() -> void:
	_programs.clear()


## Ejecuta `label` de `path` en `map` como una tarea del mapa (ScriptContext). `object`: con
## quién se habla (lock/faceplayer). Devuelve el contexto (o null si no se pudo).
static func run(map: RpgMap, path: String, label: String, object: ObjectEvent = null) -> PksScriptContext:
	var p := load_program(path)
	if not p.error.is_empty() or not p.has_label(label):
		if p.error.is_empty():
			push_error("NovaScript: no hay etiqueta «%s» en %s" % [label, path])
		return null
	var ctx := PksScriptContext.new(map, p, label, object)
	map.add_task(ctx)
	return ctx


## Retoma el script que esperaba un combate (lo llama RpgMap al llegar).
static func resume_pending(map: RpgMap) -> PksScriptContext:
	if pending.is_empty() or map == null:
		return null
	if String(pending.get("map", "")) != map.scene_file_path:
		return null
	var state := pending
	pending = {}
	var p := load_program(String(state["path"]))
	if not p.error.is_empty():
		return null
	var obj: ObjectEvent = find_object(map, String(state.get("object", "")))
	var ctx := PksScriptContext.new(map, p, "", obj)
	ctx.restore(state, battle_outcome)
	map.add_task(ctx)
	return ctx


## Lanza el script de llegada (arrival_script) si es para este mapa. VAR_LAST_TALKED = su objeto.
static func run_arrival_script(map: RpgMap) -> PksScriptContext:
	if arrival_script.is_empty() or map == null:
		return null
	if String(arrival_script.get("map", "")) != map.scene_file_path:
		return null
	var s := arrival_script
	arrival_script = {}
	var id := int(s.get("object", 0))
	var obj: ObjectEvent = find_object(map, id) if id != 0 else null
	set_var("VAR_LAST_TALKED", id)
	return run(map, String(s.get("path", "")), String(s.get("label", "")), obj)


## Un objeto del mapa por su nombre de nodo, su local_id o OBJ_EVENT_ID_PLAYER.
static func find_object(map: RpgMap, id: Variant) -> ObjectEvent:
	if map == null:
		return null
	if id is String and String(id).is_empty():
		return null
	if id is int or (id is String and String(id).is_valid_int()):
		var n := int(id)
		if n == int(constant("OBJ_EVENT_ID_PLAYER", 255)):
			return map.player
		for o in map.objects:
			if o.local_id == n and o != map.player:
				return o
		return null
	for o in map.objects:
		if String(o.name) == String(id):
			return o
	return null


# ---------------------------------------------------------------------------
# Constantes y valores
# ---------------------------------------------------------------------------

static func register_command(name: String, handler: Callable) -> void:
	_ensure()
	commands[name] = handler


static func register_special(name: String, handler: Callable) -> void:
	_ensure()
	specials[name] = handler


## `opener`: mejor una función estática (ShopScreen.open_for_script) que una lambda de un script de
## escena: Godot 4.7 libera dos veces, al cerrar, las lambdas de otro script guardadas en estos
## static var (GDScriptLanguage::finish; «double free or corruption», código 134).
static func register_screen(name: String, opener: Callable) -> void:
	_ensure()
	screens[name] = opener


static func register_placeholder(name: String, handler: Callable) -> void:
	_ensure()
	placeholders[name] = handler


static func register_constant(name: String, value: Variant) -> void:
	_ensure()
	_constants[name] = value


static func constant(name: String, default_value: Variant = null) -> Variant:
	_ensure()
	return _constants.get(name, default_value)


## Acción de movimiento (MOVEMENT_ACTION_*) de un comando de movimiento («walk_left»), o -1.
static func movement_action(name: String) -> int:
	_ensure()
	if NOVA_MOVEMENTS.has(name):
		return NOVA_MOVEMENTS[name]
	var c: String = _movements.get(name, "")
	if c.is_empty():
		return -1
	var m: Dictionary = (RpgConst as Script).get_script_constant_map()
	return int(m.get(c, -1))


## Id de especie de Showdown de SPECIES_X («SPECIES_MR_MIME» -> «mrmime»), o el texto tal cual.
static func species_id(value: String) -> String:
	return _prefixed_id(value, "SPECIES_")


## Id de GameItem de ITEM_X («ITEM_POKE_BALL» -> «pokeball»).
static func item_id(value: String) -> String:
	return _prefixed_id(value, "ITEM_")


## Escena de un mapa de MAP_X (o de una ruta res://...), o "" si no existe.
static func map_scene_path(value: String) -> String:
	return _named_resource(value, "MAP_", maps, MAP_DIRS, ".tscn")


## La música de MUS_X / SEQ_BGM_X (o de una ruta res://...), o null si no existe.
static func music_track(value: String) -> RpgMusicTrack:
	var v := PksProgram.unquote(value)
	for prefix in ["MUS_", "SEQ_BGM_"]:
		if v.begins_with(prefix):
			v = "MUS_" + v.substr(prefix.length())
	var path := _named_resource(v, "MUS_", music_tracks, MUSIC_DIRS, ".tres")
	return load(path) as RpgMusicTrack if not path.is_empty() else null


static func _named_resource(value: String, prefix: String, table: Dictionary, dirs: PackedStringArray, ext: String) -> String:
	var v := PksProgram.unquote(value)
	if v.begins_with("res://"):
		return v if ResourceLoader.exists(v) else ""
	if table.has(v):
		return String(table[v])
	if v.begins_with(prefix):
		v = v.substr(prefix.length())
	v = v.to_lower()
	for d in dirs:
		var path := "%s/%s%s" % [d, v, ext]
		if ResourceLoader.exists(path):
			return path
	return ""


## Toca una fanfarria (ME) sobre la música, que se pausa hasta que acabe. `value`: nombre del
## archivo de res://audio/me (con o sin MUS_ / SEQ_ME_), una ruta res:// o una de `fanfares`.
## Devuelve false si no existe.
static func play_fanfare(value: String) -> bool:
	var v := PksProgram.unquote(value)
	for prefix in ["MUS_", "SEQ_ME_", "ME_"]:
		if v.begins_with(prefix):
			v = v.substr(prefix.length())
	var path := ""
	if v.begins_with("res://"):
		path = v
	elif fanfares.has(PksProgram.unquote(value)):
		path = String(fanfares[PksProgram.unquote(value)])
	else:
		for d in FANFARE_DIRS:
			var candidate := "%s/%s.ogg" % [d, v.to_lower()]
			if ResourceLoader.exists(candidate):
				path = candidate
				break
	var tree := Engine.get_main_loop() as SceneTree
	if path.is_empty() or not ResourceLoader.exists(path) or tree == null:
		return false
	if _fanfare != null and is_instance_valid(_fanfare):
		_fanfare.stop()
		_fanfare.queue_free()
	var player := AudioStreamPlayer.new()
	player.bus = &"SFX"
	player.stream = load(path)
	var music := RpgMusic.active_player()
	var paused_music := music != null and music.playing and not music.stream_paused
	if paused_music:
		music.stream_paused = true
	player.finished.connect(func() -> void:
		if paused_music and is_instance_valid(music):
			music.stream_paused = false
		player.queue_free())
	tree.root.add_child(player)
	player.play()
	_fanfare = player
	return true


## ¿Sigue sonando la fanfarria?
static func fanfare_playing() -> bool:
	return _fanfare != null and is_instance_valid(_fanfare) and _fanfare.playing


static func move_id(value: String) -> String:
	return _prefixed_id(value, "MOVE_")


static func _prefixed_id(value: String, prefix: String) -> String:
	var v := PksProgram.unquote(value)
	if v.begins_with(prefix):
		v = v.substr(prefix.length())
	return v.to_lower().replace("_", "")


## Valor numérico de un argumento: número (decimal o 0x), constante, var (VAR_X o 0x4000...)
## o expresión simple (A + B, (A | B), A << 2...).
static func value(arg: String) -> int:
	_ensure()
	var s := arg.strip_edges()
	if s.is_empty():
		return 0
	if is_var_name(s):
		return get_var(s)
	return _eval(s)


## Como value(), pero sin leer vars (compare_var_to_value, setvar: el número tal cual).
static func raw_value(arg: String) -> int:
	_ensure()
	return _eval(arg.strip_edges())


static func _eval(s: String) -> int:
	if s.is_valid_int():
		return int(s)
	if s.begins_with("0x") or s.begins_with("0X"):
		return s.substr(2).hex_to_int()
	if s.begins_with("-0x"):
		return -s.substr(3).hex_to_int()
	if _constants.has(s):
		return int(_constants[s])
	if s == "TRUE" or s == "true":
		return 1
	if s == "FALSE" or s == "false":
		return 0
	if s.begins_with("WEATHER_"):
		return weather_kind(s)
	if s.begins_with("SEASON_"):
		# SEASON_SPRING 0, SEASON_SUMMER 1, SEASON_AUTUMN 2, SEASON_WINTER 3 (system/season.h);
		# SEASON_AUTO / SEASON_NONE -1 (la del reloj, para setseason).
		var i := Array(RpgSeason.FILE_NAMES).find(s.trim_prefix("SEASON_").to_lower())
		return i if i >= 0 else -1
	if s.is_valid_identifier():
		push_warning("NovaScript: constante desconocida «%s» (vale 0; NovaScript.register_constant)" % s)
		return 0
	# Expresión: se traduce a una de Godot con los valores ya puestos.
	var re := RegEx.new()
	re.compile("[A-Za-z_][A-Za-z0-9_]*|0[xX][0-9a-fA-F]+|\\d+|<<|>>|[-+*/%&|^~()]")
	var expr := ""
	for m in re.search_all(s):
		var t := m.get_string()
		if t.is_valid_int() or t.begins_with("0x") or t.begins_with("0X"):
			expr += str(_eval(t))
		elif t.is_valid_identifier():
			expr += str(value(t))
		else:
			expr += t
		expr += " "
	var e := Expression.new()
	if e.parse(expr) != OK:
		push_warning("NovaScript: no entiendo el valor «%s»" % s)
		return 0
	var r: Variant = e.execute()
	return int(r) if r != null else 0


## Clima de WEATHER_X (los de pokeemerald y los de Nova: WEATHER_RAIN, WEATHER_GUSTY_RAIN...).
static func weather_kind(name: String) -> int:
	var aliases := {"NONE": "CLEAR", "SUNNY_CLOUDS": "CLEAR", "RAIN_THUNDERSTORM": "THUNDERSTORM",
		"DOWNPOUR": "THUNDERSTORM", "DROUGHT": "SUNNY", "FOG_HORIZONTAL": "FOG", "FOG_DIAGONAL": "FOG",
		"SNOW": "SNOW", "SANDSTORM": "SANDSTORM", "SHADE": "CLEAR", "VOLCANIC_ASH": "CLEAR", "UNDERWATER": "CLEAR"}
	var k := name.trim_prefix("WEATHER_")
	if k == "SUNNY":
		k = "CLEAR"   # pokeemerald: WEATHER_SUNNY es el cielo normal; el sol intenso es DROUGHT
	k = aliases.get(k, k)
	return int(RpgWeather.Kind.get(k, RpgWeather.Kind.CLEAR))


# ---------------------------------------------------------------------------
# Flags y vars
# ---------------------------------------------------------------------------

static func is_var_name(s: String) -> bool:
	if s.begins_with("VAR_"):
		return s.is_valid_identifier()   # «VAR_RESULT - 1» es una expresión, no una var
	if s.begins_with("0x") or s.begins_with("0X"):
		var n := s.substr(2).hex_to_int()
		return (n >= 0x4000 and n <= 0x40FF) or (n >= 0x8000 and n <= 0x8015)
	return false


static func _var_key(name: String) -> String:
	if name.begins_with("0x") or name.begins_with("0X"):
		var n := name.substr(2).hex_to_int()
		if n == 0x800D:
			return "VAR_RESULT"   # en pokeemerald VAR_RESULT es la var 0x800D
		return "VAR_0x%04X" % n
	return name


static func _is_special_var(key: String) -> bool:
	return key == "VAR_RESULT" or key.begins_with("VAR_0x80") or key.begins_with("VAR_SPECIAL") \
		or key == "VAR_FACING" or key == "VAR_LAST_TALKED"


static func get_var(name: String) -> int:
	var key := _var_key(name)
	if key.begins_with("VAR_TEMP_"):
		return int(_temp_vars.get(key, 0))
	if _is_special_var(key):
		return int(_special_vars.get(key, 0))
	var pd := PlayerData.current
	return int(pd.flags.get(VAR_KEY + key, 0)) if pd != null else 0


static func set_var(name: String, v: int) -> void:
	var key := _var_key(name)
	v &= 0xFFFF   # u16, como en pokeemerald
	if key.begins_with("VAR_TEMP_"):
		_temp_vars[key] = v
	elif _is_special_var(key):
		_special_vars[key] = v
	elif PlayerData.current != null:
		PlayerData.current.flags[VAR_KEY + key] = v


static func get_flag(name: String) -> bool:
	if name.begins_with("FLAG_TEMP_"):
		return bool(_temp_flags.get(name, false))
	var pd := PlayerData.current
	return bool(pd.flags.get(FLAG_KEY + name, false)) if pd != null else false


static func set_flag(name: String, on: bool) -> void:
	if name.begins_with("FLAG_TEMP_"):
		_temp_flags[name] = on
		return
	if PlayerData.current == null:
		return
	if on:
		PlayerData.current.flags[FLAG_KEY + name] = true
	else:
		PlayerData.current.flags.erase(FLAG_KEY + name)


## Al cambiar de mapa: los FLAG_TEMP_* y VAR_TEMP_* vuelven a 0 (ClearTempFieldEventData).
static func clear_temp() -> void:
	_temp_flags.clear()
	_temp_vars.clear()


static func trainer_defeated(trainer: String) -> bool:
	var pd := PlayerData.current
	return pd != null and bool(pd.flags.get(TRAINER_KEY + trainer, false))


static func set_trainer_defeated(trainer: String, on: bool) -> void:
	if PlayerData.current == null:
		return
	if on:
		PlayerData.current.flags[TRAINER_KEY + trainer] = true
	else:
		PlayerData.current.flags.erase(TRAINER_KEY + trainer)


## Datos del entrenador de TRAINER_X: res://data/trainers/<x>.tres («TRAINER_JOVEN_TEO» -> joven_teo).
static func trainer_data(trainer: String) -> TrainerData:
	var id := trainer.trim_prefix("TRAINER_").to_lower()
	var path := TRAINERS_DIR.path_join(id + ".tres")
	return load(path) as TrainerData if ResourceLoader.exists(path) else null


## Clima de script de un mapa (-1 = el del mapa). `map`: un RpgMap o un mapa 3D (Mapa3DBW2); se
## guarda por su escena.
static func map_weather(map: Node) -> int:
	return int(_map_weather.get(map.scene_file_path, -1)) if map != null else -1


static func set_map_weather(map: Node, kind: int) -> void:
	if map == null:
		return
	if kind < 0:
		_map_weather.erase(map.scene_file_path)
	else:
		_map_weather[map.scene_file_path] = kind


# ---------------------------------------------------------------------------
# Textos
# ---------------------------------------------------------------------------

## Texto de pokeemerald -> texto de Nova: \n y \l, salto; \p, página nueva (párrafo en blanco);
## {PLAYER}, {STR_VAR_1}... y los registrados con register_placeholder.
static func format_text(text: String) -> String:
	_ensure()
	text = text.replace("\\p", "\n\n").replace("\\n", "\n").replace("\\l", "\n")
	if not text.contains("{"):
		return text
	var re := RegEx.new()
	re.compile("\\{([A-Z0-9_]+)\\}")
	var out := ""
	var last := 0
	for m in re.search_all(text):
		out += text.substr(last, m.get_start() - last)
		out += _placeholder(m.get_string(1), m.get_string())
		last = m.get_end()
	return out + text.substr(last)


static func _placeholder(name: String, original: String) -> String:
	if placeholders.has(name):
		return str((placeholders[name] as Callable).call())
	match name:
		"PLAYER":
			return PlayerData.current.player_name if PlayerData.current != null else "Jugador"
		"STR_VAR_1", "STR_VAR_2", "STR_VAR_3":
			return String(_special_vars.get(name, ""))
		"PKMN":
			return "POKéMON"
	if name.begins_with("PAUSE") or name.begins_with("COLOR") or name.begins_with("SHADOW") \
			or name.begins_with("FONT") or name.begins_with("PLAY_") or name == "RESET_FONT":
		return ""   # códigos de control del GBA que la caja de Nova no usa
	return original


static func set_string_var(name: String, text: String) -> void:
	_special_vars[name] = text
