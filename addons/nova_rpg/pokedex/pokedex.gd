class_name Pokedex
extends RefCounted
## Consultas de la Pokédex: fichas (res://data/pokedex/entries.json, de Essentials con
## tools/rpg/build_pokedex.py), números, listas y búsqueda.

const ENTRIES_PATH := "res://data/pokedex/entries.json"
## Colores y formas de Essentials en español (para la búsqueda).
const COLOR_NAMES := {"Red": "Rojo", "Blue": "Azul", "Yellow": "Amarillo", "Green": "Verde", "Black": "Negro",
	"Brown": "Marrón", "Purple": "Morado", "Gray": "Gris", "White": "Blanco", "Pink": "Rosa"}

static var _entries: Dictionary = {}
static var _national: PackedStringArray = []


static func entry(species_id: String) -> Dictionary:
	if _entries.is_empty() and FileAccess.file_exists(ENTRIES_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ENTRIES_PATH))
		_entries = d if d is Dictionary else {"_": {}}
	return _entries.get(BattleUtils.to_id(species_id), {})


## Número nacional (del Dex de combate).
static func national_number(species_id: String) -> int:
	var sp := BattleDex.get_species(species_id)
	return sp.num if sp != null else 0


## Especies de la Nacional en orden (las de entries.json, que van por número).
static func national_list(max_num: int = 0) -> PackedStringArray:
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
	var sp := BattleDex.get_species(species_id)
	return sp.name if sp != null else species_id


## Altura y peso con su formato ("0,4 m", "6,0 kg").
static func height_text(species_id: String) -> String:
	return ("%.1f m" % float(entry(species_id).get("height", 0))).replace(".", ",")


static func weight_text(species_id: String) -> String:
	return ("%.1f kg" % float(entry(species_id).get("weight", 0))).replace(".", ",")
