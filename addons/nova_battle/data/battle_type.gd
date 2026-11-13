class_name BattleType
extends RefCounted
## Tipo elemental y su tabla de daño (data/typechart.ts).
##
## damage_taken[tipo_atacante] -> 0 neutro, 1 débil (x2), 2 resiste (x0.5), 3 inmune.
## La tabla también trae claves no elementales (estados "brn", "par", "psn",
## "tox", "powder", "sandstorm", "hail", "trapped", "prankster") que se usan
## para inmunidades por tipo.

var id: String = ""
var name: String = ""
var damage_taken: Dictionary = {}
var hp_ivs: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleType:
	var t := BattleType.new()
	t.id = key
	t.name = d.get("name", key)
	t.damage_taken = d.get("damage_taken", {})
	t.hp_ivs = d.get("hp_ivs", {})
	return t


## Multiplicador exacto contra un solo tipo (inmunidad = 0.0).
func get_multiplier_from(attacking_type: String) -> float:
	match int(damage_taken.get(attacking_type, 0)):
		1: return 2.0
		2: return 0.5
		3: return 0.0
	return 1.0


## Dex.getEffectiveness: suma de "niveles" (+1 débil, -1 resiste) contra uno o
## varios tipos. El daño final es 2^resultado. La inmunidad NO se refleja aquí.
## `target` puede ser un String o un Array de tipos.
static func get_effectiveness(source_type: String, target: Variant) -> int:
	if target is Array:
		var total: int = 0
		for t in target:
			total += get_effectiveness(source_type, t)
		return total

	var type_data: BattleType = BattleDex.get_type(target)
	if type_data == null:
		return 0

	match int(type_data.damage_taken.get(source_type, 0)):
		1: return 1
		2: return -1
	return 0


## Dex.getImmunity: false si el objetivo es inmune al tipo/estado de origen.
static func get_immunity(source_type: String, target: Variant) -> bool:
	if target is Array:
		for t in target:
			if not get_immunity(source_type, t):
				return false
		return true

	var type_data: BattleType = BattleDex.get_type(target)
	if type_data != null and int(type_data.damage_taken.get(source_type, 0)) == 3:
		return false
	return true


## Multiplicador de daño final (combina efectividad e inmunidad).
static func get_damage_multiplier(source_type: String, target: Variant) -> float:
	if not get_immunity(source_type, target):
		return 0.0
	return pow(2.0, get_effectiveness(source_type, target))
