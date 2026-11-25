class_name GameFlags
extends RefCounted
## Flags del juego que se pueden cambiar en marcha (menú DEBUG > Flags) y que se guardan con la
## partida. Cada flag tiene un valor por defecto, que sale de su propiedad del proyecto
## (Project Settings), y un valor propio de la partida (PlayerData.flags["setting:<nombre>"]) que
## manda si existe. Al cambiarlo también se cambia la propiedad del proyecto en memoria, para que
## el código que la lee directamente (p. ej. la cámara de combate) lo vea.
##
##   if GameFlags.is_on("exp_gain"): ...
##   GameFlags.set_flag("battle_evolution", true)
##
## Flags propios del juego: GameFlags.define("mi_flag", "nova_rpg/flags/mi_flag", false, "Texto").
##
## También hay valores enteros (por defecto int, con mínimo y máximo), p. ej. cuántos Pokémon
## del equipo te siguen por el mapa:
##   var n := GameFlags.value("followers")       # 0..6
##   GameFlags.set_value("followers", 2)
##   GameFlags.define_int("mi_valor", "nova_rpg/flags/mi_valor", 3, "Texto", 0, 10)

## nombre -> [propiedad del proyecto, valor por defecto, descripción(, mínimo, máximo si es entero)]
static var defs := {
	"exp_gain": ["nova_rpg/battle/exp_gain", true, "Experiencia al derrotar Pokémon"],
	"exp_share": ["nova_rpg/battle/exp_share", true, "Repartir Experiencia (el resto del equipo gana el 50 %)"],
	"battle_evolution": ["nova_rpg/battle/evolution_in_battle", false,
		"Evolución por nivel en mitad del combate (si no, al terminar)"],
	"evolution_cancel": ["nova_rpg/evolution/can_cancel", true, "Poder cancelar una evolución por nivel con B"],
	"battle_camera": ["nova_battle/camera/enabled", true, "Cámara dinámica de combate"],
	# Mecánicas de combate (DEBUG > Combate; en los .pks, VAR_MECANICA_*): 0 no, 1 normal (objeto clave,
	# zona Dinamax, Teraorbe con carga), 2 forzada. Ver MecanicasCombate.
	"mecanica_mega": ["nova_battle/mechanics/mega", 1, "Megaevolución (0 no, 1 con Mega Aro, 2 forzada)", 0, 2],
	"mecanica_ultra": ["nova_battle/mechanics/ultra_burst", 1, "Ultraexplosión (0 no, 1 con Pulsera Z, 2 forzada)", 0, 2],
	"mecanica_zmove": ["nova_battle/mechanics/z_moves", 1, "Movimientos Z (0 no, 1 con Pulsera Z, 2 forzados)", 0, 2],
	"mecanica_dynamax": ["nova_battle/mechanics/dynamax", 1, "Dinamax (0 no, 1 con Maximuñequera en zona Dinamax, 2 forzado)", 0, 2],
	"mecanica_tera": ["nova_battle/mechanics/terastal", 1, "Teracristalización (0 no, 1 con Teraorbe cargado, 2 forzada)", 0, 2],
	"followers": ["nova_rpg/overworld/followers", 1, "Pokémon del equipo que te siguen por el mapa", 0, 6],
	"camera_b2w2": ["nova_rpg/overworld/camera_b2w2", true, "Cámara del mapa como B2W2 (cerca y con perspectiva)"],
	"surf_sin_pokemon": ["nova_rpg/overworld/surf_without_pokemon", false,
		"Surf en los mapas 3D sin un Pokémon del equipo que lo sepa (pruebas)"],
	# Shaders (menú DEBUG > Shaders): los flags que empiezan por «shader_».
	"shader_overworld": ["nova_rpg/shaders/overworld", true, "Mapa: acabado moderno (interruptor general)"],
	"shader_overworld_strength": ["nova_rpg/shaders/overworld_strength", 100, "Mapa: intensidad del acabado (%)", 0, 100],
	"shader_character_shadows": ["nova_rpg/shaders/character_shadows", true, "Sombras suaves bajo los personajes y los Pokémon"],
	"shader_clouds": ["nova_rpg/shaders/clouds", true, "Sombras de nubes que cruzan el mapa"],
	"shader_sunrays": ["nova_rpg/shaders/sunrays", true, "Rayos de sol"],
	"shader_water": ["nova_rpg/shaders/water", true, "Agua viva: destellos y oleaje"],
	"shader_particles": ["nova_rpg/shaders/particles", true, "Partículas de luz flotando en el aire"],
	"shader_depth": ["nova_rpg/shaders/depth", true, "Desenfoque de profundidad (arriba y abajo)"],
	"shader_grading": ["nova_rpg/shaders/grading", true, "Resplandor, color y viñeta"],
	"shader_daynight": ["nova_rpg/shaders/daynight", false, "Día y noche (de noche, luz alrededor del jugador)"],
	"shader_daynight_hour": ["nova_rpg/shaders/daynight_hour", -1, "Hora del día y noche (-1 = el reloj)", -1, 23],
	"shader_night_light": ["nova_rpg/shaders/night_light", true, "De noche, luz alrededor del jugador"],
	# Clima (menú DEBUG > Clima): los flags que empiezan por «weather_».
	"weather_override": ["nova_rpg/weather/override", -1, "Clima forzado (-1 = el del mapa)", -1, 10],
	"weather_intensity": ["nova_rpg/weather/intensity", 100, "Intensidad del clima (%)", 0, 100],
	# Estaciones (menú DEBUG > Estación, RpgSeason): los flags que empiezan por «season_».
	"season_override": ["nova_rpg/season/override", -1, "Estación forzada (-1 = la del reloj; 0 primavera .. 3 invierno)", -1, 3],
	"season_banner": ["nova_rpg/season/show_banner", true, "Cartel de la estación al cambiar (como B2W2)"],
}

const PREFIX := "setting:"


static func define(name: String, setting: String, default_value: bool, label: String) -> void:
	defs[name] = [setting, default_value, label]


static func define_int(name: String, setting: String, default_value: int, label: String, min_value: int,
		max_value: int) -> void:
	defs[name] = [setting, default_value, label, min_value, max_value]


## ¿Es un valor entero (con rango) y no un interruptor?
static func is_int(name: String) -> bool:
	return defs.has(name) and typeof(defs[name][1]) == TYPE_INT


## [mínimo, máximo] de un valor entero.
static func int_range(name: String) -> Vector2i:
	var d: Array = defs.get(name, [])
	return Vector2i(int(d[3]), int(d[4])) if d.size() >= 5 else Vector2i(0, 100)


## Valor entero actual (el de la partida si lo hay), dentro de su rango.
static func value(name: String) -> int:
	var pd := PlayerData.current
	var v: int
	if pd != null and pd.flags.has(PREFIX + name):
		v = int(pd.flags[PREFIX + name])
	else:
		v = int(default_value_of(name))
	var r := int_range(name)
	return clampi(v, r.x, r.y) if is_int(name) else v


static func set_value(name: String, v: int) -> void:
	if is_int(name):
		var r := int_range(name)
		v = clampi(v, r.x, r.y)
	if PlayerData.current != null:
		PlayerData.current.flags[PREFIX + name] = v
	var d: Array = defs.get(name, ["", 0, ""])
	if not String(d[0]).is_empty():
		ProjectSettings.set_setting(d[0], v)


## Valor por defecto tal cual (bool o int): el de la propiedad del proyecto o el de la definición.
static func default_value_of(name: String) -> Variant:
	var d: Array = defs.get(name, ["", false, ""])
	var v: Variant = ProjectSettings.get_setting(d[0], d[1]) if not String(d[0]).is_empty() else d[1]
	return int(v) if typeof(d[1]) == TYPE_INT else bool(v)


static func names() -> Array:
	return defs.keys()


static func label(name: String) -> String:
	return String(defs.get(name, ["", false, name])[2])


## Valor actual: el de la partida si lo hay; si no, el de la propiedad del proyecto o el defecto.
static func is_on(name: String) -> bool:
	var pd := PlayerData.current
	if is_int(name):
		return value(name) > 0
	if pd != null and pd.flags.has(PREFIX + name):
		return bool(pd.flags[PREFIX + name])
	return default_of(name)


static func default_of(name: String) -> bool:
	var d: Array = defs.get(name, ["", false, ""])
	return bool(ProjectSettings.get_setting(d[0], d[1])) if not String(d[0]).is_empty() else bool(d[1])


## Cambia el flag en la partida (se guarda con ella) y en la propiedad del proyecto en memoria.
static func set_flag(name: String, value: bool) -> void:
	if PlayerData.current != null:
		PlayerData.current.flags[PREFIX + name] = value
	var d: Array = defs.get(name, ["", false, ""])
	if not String(d[0]).is_empty():
		ProjectSettings.set_setting(d[0], value)


## Quita el valor propio de la partida (vuelve al del proyecto).
static func reset(name: String) -> void:
	if PlayerData.current != null:
		PlayerData.current.flags.erase(PREFIX + name)


## Al cargar una partida: sus flags pasan a las propiedades del proyecto en memoria.
static func apply_saved() -> void:
	if PlayerData.current == null:
		return
	for name in defs:
		if PlayerData.current.flags.has(PREFIX + name):
			var v: Variant = PlayerData.current.flags[PREFIX + name]
			ProjectSettings.set_setting(defs[name][0], int(v) if is_int(name) else bool(v))
