class_name PSDexIndex
extends Resource
## Índice del Dex para cargar los combates rápido (res://combate/dex_data/index.res).
##
## Guarda, por tabla de Showdown y entrada, los datos que produce PSDexBridge.entry_data()
## ya serializados, y la lista de manejadores (onHit, condition.onStart...) que tiene. Al
## pedir una entrada, PSDexBridge la crea desde aquí sin cargar su .tres: cargar un .tres con
## script supone compilarlo (~7 ms por movimiento). Cada manejador es un PSDeferredHandler
## que carga el recurso y su script la primera vez que el combate lo ejecuta.
##
## Si el .tres cambió después de generar el índice (huella MD5 distinta) o no está en el
## índice, se usa el .tres directamente: editar el Dex de un proyecto no deja datos viejos.
## En un juego exportado los .tres van convertidos y no se comprueba la huella.
##
## Regenerar: PSDexIndex.build() (lo hace tools/battle/build_dex.gd y la plantilla de Nova).

const PATH := "res://combate/dex_data/index.res"

## Tabla de Showdown ("Moves", "Pokedex"...) -> {id: [datos serializados, rutas de manejadores, md5]}
## Las claves van en el orden de los archivos de datos de Showdown (pokedex.ts, moves.ts...),
## que es el orden de Object.keys(): los generadores de equipos que eligen al azar sobre la
## lista completa (hackmons, factory...) dependen de él.
@export var tables: Dictionary = {}

## Origen del orden de cada tabla (datos exportados de Showdown en Nova).
const ORDER_SOURCES := {"Abilities": "abilities", "Items": "items", "Moves": "moves", "Conditions": "conditions",
	"TypeChart": "types", "Natures": "natures", "Pokedex": "species", "FormatsData": "formats_data",
	"Learnsets": "learnsets", "PokemonGoData": "pokemongo"}
const ORDER_DIR := "res://combate/build_order/"

static var _instance: PSDexIndex
static var _checked: bool = false


static func get_index() -> PSDexIndex:
	if not _checked:
		_checked = true
		if ResourceLoader.exists(PATH):
			_instance = load(PATH) as PSDexIndex
	return _instance


## Ruta del .tres del que sale una entrada.
static func source_path(table: String, id: String) -> String:
	return "res://combate/dex_data/%s/%s.tres" % [table, id]


## Datos de una entrada desde el índice, o null si no está o el .tres cambió.
func get_entry(showdown_table: String, table: String, id: String) -> Variant:
	var t: Dictionary = tables.get(showdown_table, {})
	if not t.has(id):
		return null
	var e: Array = t[id]
	var src := source_path(table, id)
	if FileAccess.file_exists(src) and FileAccess.get_md5(src) != String(e[2]):
		return null
	var data: Variant = bytes_to_var(e[0])
	for path in e[1]:
		_set_at(data, path, JSFunction.new(Callable(PSDeferredHandler.new(table, id, path), &"run"), true))
	return data


static func _set_at(root: Variant, path: Array, value: Variant) -> void:
	var target: Variant = root
	for i in path.size() - 1:
		target = target[path[i]]
	target[path[path.size() - 1]] = value


## Quita los manejadores de los datos y devuelve sus rutas.
static func _strip_handlers(v: Variant, path: Array, out: Array) -> void:
	if v is Dictionary:
		for k in (v as Dictionary).keys():
			if v[k] is JSFunction:
				out.append(path + [k])
				(v as Dictionary).erase(k)
			else:
				_strip_handlers(v[k], path + [k], out)
	elif v is Array:
		for i in (v as Array).size():
			if v[i] is JSFunction:
				out.append(path + [i])
				v[i] = null
			else:
				_strip_handlers(v[i], path + [i], out)


## Ids de una tabla en el orden de Showdown: el del índice (o el de los datos de Showdown al
## generarlo), con los que no estén al final en orden alfabético.
static func ordered_ids(showdown_table: String, ids: Array) -> Array:
	var idx := get_index()
	var order: Array = (idx.tables.get(showdown_table, {}) as Dictionary).keys() if idx != null else []
	return _ordered(order, ids)


static func _ordered(order: Array, ids: Array) -> Array:
	var present := {}
	for id in ids:
		present[String(id)] = true
	var out: Array = []
	for id in order:
		if present.has(String(id)):
			out.append(String(id))
			present.erase(String(id))
	var rest: Array = present.keys()
	rest.sort()
	return out + rest


## Orden de Showdown para generar el índice: los datos exportados de Showdown si están (Nova),
## si no el del índice anterior (proyecto generado).
static func _source_order(showdown_table: String) -> Array:
	var json := ORDER_DIR + String(ORDER_SOURCES.get(showdown_table, "")) + ".json"
	if FileAccess.file_exists(json):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(json))
		if d is Dictionary:
			return (d as Dictionary).keys()
	var old := get_index()
	return (old.tables.get(showdown_table, {}) as Dictionary).keys() if old != null else []


## Genera el índice a partir de los .tres de res://combate/dex_data.
static func build(path: String = PATH) -> Error:
	var idx := PSDexIndex.new()
	for table in PSDexBridge.TABLE_NAMES:
		var out: Dictionary = {}
		for id in _ordered(_source_order(PSDexBridge.TABLE_NAMES[table]), Array(BattleDex.get_all_ids(table))):
			var res := BattleDex._fetch(table, String(id))
			if res == null:
				continue
			var data := PSDexBridge.entry_data(table, res)
			var handlers: Array = []
			_strip_handlers(data, [], handlers)
			out[String(id)] = [var_to_bytes(data), handlers, FileAccess.get_md5(source_path(table, String(id)))]
		idx.tables[PSDexBridge.TABLE_NAMES[table]] = out
	# Tablas que salen de las especies (sin manejadores)
	var derived := {"FormatsData": PSDexBridge._formats_data_of, "Learnsets": PSDexBridge._learnset_of,
		"PokemonGoData": PSDexBridge._pokemon_go_of}
	var derived_ids := {"FormatsData": BattleDex.get_all_ids("species"), "Learnsets": PSDexBridge._all_learnset_ids(),
		"PokemonGoData": PSDexBridge._all_pokemon_go_ids()}
	for name in derived:
		var out: Dictionary = {}
		for id in _ordered(_source_order(name), Array(derived_ids[name])):
			var v: Variant = derived[name].call(String(id))
			if v == null:
				continue
			var owner := String(id) if BattleDex.get_all_ids("species").has(String(id)) else ""
			var md5 := FileAccess.get_md5(source_path("species", owner)) if not owner.is_empty() else ""
			out[String(id)] = [var_to_bytes(v), [], md5]
		idx.tables[name] = out
	var err := ResourceSaver.save(idx, path, ResourceSaver.FLAG_COMPRESS)
	_instance = null
	_checked = false
	return err
