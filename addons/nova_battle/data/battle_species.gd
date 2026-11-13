class_name BattleSpecies
extends RefCounted
## Especie / forma (data/pokedex.ts). Los datos estáticos vienen de species.json.

var id: String = ""
var name: String = ""
var num: int = 0
var gen: int = 0
var types: Array[String] = []
var base_stats: Dictionary = {}
## Habilidades por slot: "0", "1", "H", "S".
var abilities: Dictionary = {}
var weight_kg: float = 0.0
var height_m: float = 0.0
var gender: String = ""
var gender_ratio: Dictionary = {}
var base_species: String = ""
var forme: String = ""
var prevo: String = ""
var evos: Array[String] = []
var egg_groups: Array[String] = []
var tags: Array[String] = []
var required_item: String = ""
var required_items: Array[String] = []
var is_nonstandard: String = ""
var raw: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleSpecies:
	var s := BattleSpecies.new()
	s.raw = d
	s.id = key
	s.name = d.get("name", key)
	s.num = int(d.get("num", 0))
	s.gen = int(d.get("gen", 0))
	s.types.assign(d.get("types", []))
	s.base_stats = d.get("baseStats", {})
	s.abilities = d.get("abilities", {})
	s.weight_kg = float(d.get("weightkg", 0.0))
	s.height_m = float(d.get("heightm", 0.0))
	s.gender = d.get("gender", "")
	s.gender_ratio = d.get("genderRatio", {})
	s.base_species = d.get("baseSpecies", s.name)
	s.forme = d.get("forme", "")
	s.prevo = d.get("prevo", "")
	s.evos.assign(d.get("evos", []))
	s.egg_groups.assign(d.get("eggGroups", []))
	s.tags.assign(d.get("tags", []))
	s.required_item = d.get("requiredItem", "")
	s.required_items.assign(d.get("requiredItems", []))
	s.is_nonstandard = str(d.get("isNonstandard", "")) if d.get("isNonstandard") != null else ""
	return s


func get_base_stat_total() -> int:
	var total: int = 0
	for s in BattleUtils.STAT_IDS:
		total += int(base_stats.get(s, 0))
	return total


func has_type(type_name: String) -> bool:
	return types.has(type_name)
