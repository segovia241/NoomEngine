class_name BattleDex
extends RefCounted
## Acceso a los datos del combate (equivalente al `Dex` de Showdown).
##
## Cada entrada es un resource en res://combate/dex_data/<tabla>/<id>.tres. Los datos base
## (Gen 9 de Showdown) vienen con el proyecto; para añadir un movimiento, especie,
## habilidad... basta con crear otro .tres en la carpeta de su tabla.
##
##   var garchomp := BattleDex.get_species("Garchomp")
##   BattleDex.get_move("Thunderbolt").base_power

const DEX_DIR: String = "res://combate/dex_data"
const TABLES: Array[String] = ["types", "natures", "abilities", "items", "conditions", "moves", "species"]

## Carpeta raíz (se puede cambiar en pruebas).
static var root: String = DEX_DIR

static var _ids: Dictionary = {}   # tabla -> PackedStringArray de ids (caché del listado)


static func get_species(key: Variant) -> BattleSpecies:
	return _fetch("species", key) as BattleSpecies


static func get_move(key: Variant) -> BattleMove:
	return _fetch("moves", key) as BattleMove


static func get_ability(key: Variant) -> BattleAbility:
	return _fetch("abilities", key) as BattleAbility


static func get_item(key: Variant) -> BattleItem:
	return _fetch("items", key) as BattleItem


static func get_type(key: Variant) -> BattleType:
	return _fetch("types", key) as BattleType


static func get_nature(key: Variant) -> BattleNature:
	return _fetch("natures", key) as BattleNature


static func get_condition(key: Variant) -> BattleCondition:
	return _fetch("conditions", key) as BattleCondition


## Ruta del resource de una entrada (exista o no).
static func entry_path(table_name: String, key: Variant) -> String:
	return root.path_join(table_name).path_join(BattleUtils.to_id(key) + ".tres")


## Ids de una tabla (incluye los resources añadidos en el proyecto).
static func get_all_ids(table_name: String) -> PackedStringArray:
	if not _ids.has(table_name):
		var ids := PackedStringArray()
		var dir := root.path_join(table_name)
		if DirAccess.dir_exists_absolute(dir):
			# list_directory resuelve los .remap de los proyectos exportados.
			for f in ResourceLoader.list_directory(dir):
				if f.get_extension() in ["tres", "res"]:
					ids.append(f.get_basename())
		ids.sort()
		_ids[table_name] = ids
	return _ids[table_name]


static func get_all(table_name: String) -> Array[BattleDexEntry]:
	var out: Array[BattleDexEntry] = []
	for id in get_all_ids(table_name):
		var e := _fetch(table_name, id)
		if e != null:
			out.append(e)
	return out


static func get_all_types() -> Array[BattleType]:
	var out: Array[BattleType] = []
	out.assign(get_all("types"))
	return out


static func get_all_natures() -> Array[BattleNature]:
	var out: Array[BattleNature] = []
	out.assign(get_all("natures"))
	return out


## Callbacks de Showdown que una entrada aún no implementa ("onBasePower"...).
static func get_callback_names(table_name: String, key: Variant) -> PackedStringArray:
	var e := _fetch(table_name, key) as BattleEventEffect
	return e.pending_callbacks if e != null else PackedStringArray()


## Olvida el listado de ids (tras crear o borrar resources en tiempo de ejecución).
static func clear_cache() -> void:
	_ids.clear()


static func _fetch(table_name: String, key: Variant) -> BattleDexEntry:
	var id: String = BattleUtils.to_id(key)
	if id.is_empty():
		return null
	var path := entry_path(table_name, id)
	if not ResourceLoader.exists(path):
		return null
	var entry := load(path) as BattleDexEntry
	if entry != null and entry.id.is_empty():
		entry.id = StringName(id)
	return entry
