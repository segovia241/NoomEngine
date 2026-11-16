@tool
class_name EvolutionTree
extends Resource
## Árbol de evolución de una familia (res://data/evolutions/<raíz>.tres): todas sus ramas
## (Evolution) y sus cambios de forma en combate (MegaEvolution: Mega, Primigenia, Ultra,
## Gigamax). Se edita en el inspector: añadir una rama, cambiar el método o el nivel, o crear un
## árbol nuevo para una especie propia. Generados con tools/rpg/build_evolutions.gd.

const DIR := "res://data/evolutions"

## Especie raíz de la familia ("eevee", "charmander").
@export var root: String = ""
@export var evolutions: Array[Evolution] = []
@export var megas: Array[MegaEvolution] = []

static var _index: Dictionary = {}   # especie -> ruta del árbol
static var _cache: Dictionary = {}


## Árbol en el que está una especie (como raíz, en una rama o como forma Mega), o null.
static func for_species(species_id: String) -> EvolutionTree:
	var id := BattleUtils.to_id(species_id)
	if _index.is_empty():
		_build_index()
	if not _index.has(id):
		return null
	var path: String = _index[id]
	if not _cache.has(path):
		_cache[path] = load(path)
	return _cache[path]


## Vuelve a leer los árboles (tras crear o editar uno en marcha).
static func clear_cache() -> void:
	_index.clear()
	_cache.clear()


static func _build_index() -> void:
	_index["_"] = ""
	if not DirAccess.dir_exists_absolute(DIR):
		return
	for f in DirAccess.get_files_at(DIR):
		var file := f.trim_suffix(".remap")
		if not file.ends_with(".tres"):
			continue
		var path := DIR.path_join(file)
		var t := load(path) as EvolutionTree
		if t == null:
			continue
		_cache[path] = t
		for id in t.members():
			_index[id] = path


## Todas las especies del árbol (raíz, ramas y formas).
func members() -> PackedStringArray:
	var out := PackedStringArray([root])
	for e in evolutions:
		for id in [e.species, e.into]:
			if not out.has(id):
				out.append(id)
	for m in megas:
		for id in [m.species, m.form]:
			if not out.has(id):
				out.append(id)
	return out


## Ramas que salen de una especie.
func evolutions_from(species_id: String) -> Array[Evolution]:
	var id := BattleUtils.to_id(species_id)
	var out: Array[Evolution] = []
	for e in evolutions:
		if e.species == id:
			out.append(e)
	return out


## Cambios de forma en combate de una especie.
func megas_of(species_id: String) -> Array[MegaEvolution]:
	var id := BattleUtils.to_id(species_id)
	var out: Array[MegaEvolution] = []
	for m in megas:
		if m.species == id:
			out.append(m)
	return out


## De qué especie viene `species_id` (o "").
func prevo_of(species_id: String) -> String:
	var id := BattleUtils.to_id(species_id)
	for e in evolutions:
		if e.into == id:
			return e.species
	return ""
