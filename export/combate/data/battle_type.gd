class_name BattleType
extends BattleDexEntry
## Tipo elemental y su tabla de daño (data/typechart.ts). res://combate/dex_data/types/<id>.tres
##
## damage_taken[tipo_atacante] -> 0 neutro, 1 débil (x2), 2 resiste (x0.5), 3 inmune.
## La tabla también trae claves no elementales (estados "brn", "par", "psn",
## "tox", "powder", "sandstorm", "hail", "trapped", "prankster") que se usan
## para inmunidades por tipo. Para crear un tipo nuevo: duplicar un .tres de
## types/, cambiar id/name y añadir su nombre a la tabla de los demás tipos.

const NEUTRAL: int = 0
const WEAK: int = 1
const RESIST: int = 2
const IMMUNE: int = 3

@export var damage_taken: Dictionary[String, int] = {}
## IVs que da este tipo a Hidden Power (vacío = todos 31).
@export var hp_ivs: Dictionary[String, int] = {}
@export var hp_dvs: Dictionary[String, int] = {}


## Multiplicador exacto contra un solo tipo (inmunidad = 0.0).
func get_multiplier_from(attacking_type: String) -> float:
	match damage_taken.get(attacking_type, NEUTRAL):
		WEAK: return 2.0
		RESIST: return 0.5
		IMMUNE: return 0.0
	return 1.0


## Dex.getEffectiveness: suma de "niveles" (+1 débil, -1 resiste) contra uno o
## varios tipos. El daño final es 2^resultado. La inmunidad NO se refleja aquí.
## `target` puede ser un nombre, un BattleType o un Array de ellos.
static func get_effectiveness(source_type: Variant, target: Variant) -> int:
	if target is Array:
		var total: int = 0
		for t in target:
			total += get_effectiveness(source_type, t)
		return total

	var type_data: BattleType = _resolve(target)
	if type_data == null:
		return 0
	match type_data.damage_taken.get(_type_name(source_type), NEUTRAL):
		WEAK: return 1
		RESIST: return -1
	return 0


## Dex.getImmunity: false si el objetivo es inmune al tipo/estado de origen.
static func get_immunity(source_type: Variant, target: Variant) -> bool:
	if target is Array:
		for t in target:
			if not get_immunity(source_type, t):
				return false
		return true

	var type_data: BattleType = _resolve(target)
	return type_data == null or type_data.damage_taken.get(_type_name(source_type), NEUTRAL) != IMMUNE


## Multiplicador de daño final (combina efectividad e inmunidad).
static func get_damage_multiplier(source_type: Variant, target: Variant) -> float:
	if not get_immunity(source_type, target):
		return 0.0
	return pow(2.0, get_effectiveness(source_type, target))


static func _resolve(t: Variant) -> BattleType:
	return t if t is BattleType else BattleDex.get_type(t)


static func _type_name(t: Variant) -> String:
	return (t as BattleType).name if t is BattleType else String(t)
