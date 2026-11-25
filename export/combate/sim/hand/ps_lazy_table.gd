class_name PSLazyTable
extends RefCounted
## Tabla de datos del Dex que carga cada entrada la primera vez que se pide (dex.data.Moves,
## Pokedex, Items...). Para el código de Showdown transpilado se comporta como un objeto de JS
## (ganchos _js_get/_js_has/_js_set/_js_del/_js_keys de JS): un combate solo carga los
## movimientos, especies y objetos que usa en vez de los ~3.400 recursos del Dex.
##
## `ids`: claves en orden, si se conocen sin cargar nada (los archivos de res://combate/dex_data/<tabla>);
## null = solo se saben cargando todo (learnsets, formatsData, Pokémon GO), y se calculan la
## primera vez que alguien enumera la tabla.
## `loader`: id -> valor (null si no existe).

var _ids: Variant
var _id_set: Dictionary = {}
var _loader: Callable
var _all_ids: Callable
var _cache: Dictionary = {}
var _deleted: Dictionary = {}
var _extra: Array = []
## Entradas cargadas (para pruebas y diagnóstico).
var loaded_count: int = 0


func _init(loader: Callable, ids: Variant = null, all_ids: Callable = Callable()) -> void:
	_loader = loader
	_ids = ids
	_all_ids = all_ids
	if ids is Array:
		for id in ids:
			_id_set[String(id)] = true


func _js_get(k: Variant) -> Variant:
	var id := String(k)
	if _cache.has(id):
		return _cache[id]
	if _deleted.has(id):
		return null
	if _ids is Array and not _known(id):
		return null
	var v: Variant = _loader.call(id)
	_cache[id] = v
	loaded_count += 1
	return v


func _known(id: String) -> bool:
	return _id_set.has(id)


func _js_has(k: Variant) -> bool:
	return _js_get(k) != null


func _js_set(k: Variant, v: Variant) -> void:
	var id := String(k)
	_cache[id] = v
	_deleted.erase(id)
	if _ids is Array and not _known(id):
		_extra.append(id)
		_id_set[id] = true


func _js_del(k: Variant) -> void:
	var id := String(k)
	_cache.erase(id)
	_deleted[id] = true


func _js_keys() -> Array:
	# Con ids de archivo cada id existe: no hace falta cargar nada para enumerarlos.
	var exact := _ids is Array
	if _ids == null:
		_ids = _all_ids.call() if _all_ids.is_valid() else []
		for id in _ids:
			_id_set[String(id)] = true
	var out: Array = []
	for id in (_ids as Array) + _extra:
		if _deleted.has(id):
			continue
		if _cache.has(id):
			if _cache[id] != null:
				out.append(id)
		elif exact or _js_get(id) != null:
			out.append(id)
	return out


## Para código GDScript que la trataba como Dictionary.
func has(k: Variant) -> bool:
	return _js_has(k)


func get_entry(k: Variant) -> Variant:
	return _js_get(k)
