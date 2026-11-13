class_name BattleDex
extends RefCounted
## Acceso a los datos de Gen 9 (equivalente al `Dex` de Showdown).
## Los JSON están en res://addons/nova_battle/data/<gen>/ y se cargan una vez.
##
##   var garchomp := BattleDex.get_species("Garchomp")
##   BattleDex.get_move("Thunderbolt").base_power

const DATA_DIR: String = "res://addons/nova_battle/data/"
const DEFAULT_GEN: String = "gen9"

static var gen: String = DEFAULT_GEN

static var _raw: Dictionary = {}     # tabla -> Dictionary(id -> datos)
static var _cache: Dictionary = {}   # tabla -> Dictionary(id -> objeto)


## Cambia de generación (carga bajo demanda desde data/<gen>/).
static func set_gen(new_gen: String) -> void:
	if new_gen != gen:
		gen = new_gen
		_raw.clear()
		_cache.clear()


static func _table(table_name: String) -> Dictionary:
	if not _raw.has(table_name):
		_raw[table_name] = _load_json(DATA_DIR.path_join(gen).path_join(table_name + ".json"))
		_cache[table_name] = {}
	return _raw[table_name]


static func _load_json(path: String) -> Dictionary:
	var resource: Resource = load(path)
	if resource is JSON and resource.data is Dictionary:
		return resource.data

	# Alternativa (p. ej. si el JSON aún no está importado).
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		push_error("BattleDex: no se pudo leer " + path)
		return {}
	var parsed: Variant = JSON.parse_string(text)
	return parsed if parsed is Dictionary else {}


static func _fetch(table_name: String, key: Variant, factory: Callable) -> Variant:
	var id: String = BattleUtils.to_id(key)
	var data: Dictionary = _table(table_name)
	if not data.has(id):
		return null

	var cache: Dictionary = _cache[table_name]
	if not cache.has(id):
		cache[id] = factory.call(id, data[id])
	return cache[id]


static func get_species(key: Variant) -> BattleSpecies:
	return _fetch("species", key, BattleSpecies.from_dict)


static func get_move(key: Variant) -> BattleMove:
	return _fetch("moves", key, BattleMove.from_dict)


static func get_ability(key: Variant) -> BattleAbility:
	return _fetch("abilities", key, BattleAbility.from_dict)


static func get_item(key: Variant) -> BattleItem:
	return _fetch("items", key, BattleItem.from_dict)


static func get_type(key: Variant) -> BattleType:
	return _fetch("types", key, BattleType.from_dict)


static func get_nature(key: Variant) -> BattleNature:
	return _fetch("natures", key, BattleNature.from_dict)


static func get_condition(key: Variant) -> BattleCondition:
	return _fetch("conditions", key, BattleCondition.from_dict)


static func get_all_ids(table_name: String) -> Array:
	return _table(table_name).keys()


static func get_all_types() -> Array[BattleType]:
	var out: Array[BattleType] = []
	for id in _table("types"):
		out.append(get_type(id))
	return out


static func get_all_natures() -> Array[BattleNature]:
	var out: Array[BattleNature] = []
	for id in _table("natures"):
		out.append(get_nature(id))
	return out


## Manifiesto de callbacks que Showdown define para un efecto ("moves",
## "abilities", "items", "conditions", "species") y que aún hay que portar.
static func get_callback_names(kind: String, id: String) -> Array:
	return _table("callbacks").get(kind, {}).get(id, [])
