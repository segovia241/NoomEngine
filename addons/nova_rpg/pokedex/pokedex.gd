class_name Pokedex
extends RefCounted
## Consultas de la Pokédex: números, nombres, tipos y listas (del índice ligero) y fichas
## completas (res://data/pokedex/entries.json, de Essentials con tools/rpg/build_pokedex.py).
##
## Carga en dos niveles, para que la Pokédex se abra al momento:
##   índice   res://data/pokedex/index.json (tools/rpg/build_pokedex_index.py): por especie de la
##            Nacional, número, nombre y tipos, y la especie base de las demás (formas). Es lo único
##            que necesita la lista; ~50 KB que se leen una vez.
##   fichas   entries.json (categoría, altura, peso, color, descripción…): solo al abrir la ficha de
##            una especie o al buscar por color, peso o altura.
## Ninguno de los dos carga los .tres del Dex de combate (cada especie lleva su learnset,
## habilidades y tipos: leer las 1025 tardaba segundos). Las especies que no están en el índice
## (las añadidas en el proyecto) se consultan en BattleDex, como antes.
## Todo queda en caché (variables estáticas) entre aperturas.

const ENTRIES_PATH := "res://data/pokedex/entries.json"
const INDEX_PATH := "res://data/pokedex/index.json"
## Colores y formas de Essentials en español (para la búsqueda).
const COLOR_NAMES := {"Red": "Rojo", "Blue": "Azul", "Yellow": "Amarillo", "Green": "Verde", "Black": "Negro",
	"Brown": "Marrón", "Purple": "Morado", "Gray": "Gris", "White": "Blanco", "Pink": "Rosa"}

static var _entries: Dictionary = {}
static var _national: PackedStringArray = []
## id -> [número, nombre, tipos] (especies de la Nacional, del índice).
static var _index: Dictionary = {}
## id -> id de la especie base (las demás especies del Dex, del índice; y las consultadas a BattleDex).
static var _bases: Dictionary = {}
static var _index_loaded := false


## Ficha completa de Essentials (lee entries.json la primera vez).
static func entry(species_id: String) -> Dictionary:
	if _entries.is_empty() and FileAccess.file_exists(ENTRIES_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ENTRIES_PATH))
		_entries = d if d is Dictionary else {"_": {}}
	return _entries.get(BattleUtils.to_id(species_id), {})


## Si ya se han leído las fichas completas (entries.json).
static func entries_loaded() -> bool:
	return not _entries.is_empty()


## Lee el índice ligero (una vez). Sin índice (proyectos antiguos) se monta la lista desde
## entries.json y el Dex de combate, como antes (lento).
static func _load_index() -> void:
	if _index_loaded:
		return
	_index_loaded = true
	if not FileAccess.file_exists(INDEX_PATH):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX_PATH))
	if not d is Dictionary:
		return
	var ids := PackedStringArray()
	for row in d.get("species", []):
		var id := String(row[0])
		ids.append(id)
		_index[id] = [int(row[1]), String(row[2]), PackedStringArray(row[3])]
	_national = ids
	for k in d.get("forms", {}):
		_bases[String(k)] = String(d["forms"][k])


## Si el índice ligero está (y se ha leído).
static func has_index() -> bool:
	_load_index()
	return not _index.is_empty()


## Número nacional.
static func national_number(species_id: String) -> int:
	_load_index()
	var row: Array = _index.get(species_id, [])
	if row.is_empty():
		row = _index.get(BattleUtils.to_id(species_id), [])
	if not row.is_empty():
		return row[0]
	var sp := BattleDex.get_species(species_id)
	return sp.num if sp != null else 0


## Especies de la Nacional en orden de número.
static func national_list(max_num: int = 0) -> PackedStringArray:
	_load_index()
	if _national.is_empty():
		entry("bulbasaur")
		var ids: Array = _entries.keys()
		ids.erase("_")
		# entries.json está ordenado por nombre: se ordena por el número de su especie.
		var nums := {}
		for id in ids:
			var sp := BattleDex.get_species(id)
			nums[id] = sp.num if sp != null and sp.num > 0 else 99999
		ids.sort_custom(func(a, b): return nums[a] < nums[b] if nums[a] != nums[b] else a < b)
		_national = PackedStringArray(ids)
	if max_num > 0 and max_num < _national.size():
		return _national.slice(0, max_num)
	return _national


static func display_name(species_id: String) -> String:
	_load_index()
	var row: Array = _index.get(species_id, [])
	if not row.is_empty():
		return row[1]
	var sp := BattleDex.get_species(species_id)
	return sp.name if sp != null else species_id


## Tipos en inglés ("Fire", "Flying"), como BattleSpecies.get_type_names().
static func types_of(species_id: String) -> PackedStringArray:
	_load_index()
	var row: Array = _index.get(species_id, [])
	if not row.is_empty():
		return row[2]
	var sp := BattleDex.get_species(species_id)
	return sp.get_type_names() if sp != null else PackedStringArray()


## Especie base (las formas cuentan como su especie: charizardmegax -> charizard).
static func base_of(species_id: String) -> String:
	_load_index()
	if _index.has(species_id):
		return species_id
	var id := BattleUtils.to_id(species_id)
	if _index.has(id):
		return id
	if _bases.has(id):
		return _bases[id]
	var sp := BattleDex.get_species(id)
	var base := BattleUtils.to_id(sp.base_species) if sp != null and not sp.base_species.is_empty() else id
	_bases[id] = base
	return base


## Altura y peso con su formato ("0,4 m", "6,0 kg").
static func height_text(species_id: String) -> String:
	return ("%.1f m" % float(entry(species_id).get("height", 0))).replace(".", ",")


static func weight_text(species_id: String) -> String:
	return ("%.1f kg" % float(entry(species_id).get("weight", 0))).replace(".", ",")
