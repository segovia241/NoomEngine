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

## nombre -> [propiedad del proyecto, valor por defecto, descripción]
static var defs := {
	"exp_gain": ["nova_rpg/battle/exp_gain", true, "Experiencia al derrotar Pokémon"],
	"exp_share": ["nova_rpg/battle/exp_share", true, "Repartir Experiencia (el resto del equipo gana el 50 %)"],
	"battle_evolution": ["nova_rpg/battle/evolution_in_battle", false,
		"Evolución por nivel en mitad del combate (si no, al terminar)"],
	"evolution_cancel": ["nova_rpg/evolution/can_cancel", true, "Poder cancelar una evolución por nivel con B"],
	"battle_camera": ["nova_battle/camera/enabled", true, "Cámara dinámica de combate"],
}

const PREFIX := "setting:"


static func define(name: String, setting: String, default_value: bool, label: String) -> void:
	defs[name] = [setting, default_value, label]


static func names() -> Array:
	return defs.keys()


static func label(name: String) -> String:
	return String(defs.get(name, ["", false, name])[2])


## Valor actual: el de la partida si lo hay; si no, el de la propiedad del proyecto o el defecto.
static func is_on(name: String) -> bool:
	var pd := PlayerData.current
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
			ProjectSettings.set_setting(defs[name][0], bool(PlayerData.current.flags[PREFIX + name]))
