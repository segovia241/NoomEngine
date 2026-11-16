class_name GrowthRate
extends RefCounted
## Curvas de experiencia de los Pokémon (las seis oficiales, como GameData::GrowthRate de
## Essentials) y los datos de experiencia de cada especie (res://data/pokemon/exp_data.json,
## generado con tools/rpg/build_pokemon_exp.py: experiencia base, curva y EV que da).

const DATA_PATH := "res://data/pokemon/exp_data.json"
const MAX_LEVEL := 100

static var _data: Dictionary = {}
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(DATA_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if d is Dictionary:
			_data = d


## [experiencia base, curva, {stat: EV}] de una especie (id de Showdown; las formas sin datos
## propios usan los de la especie base). Sin datos: [64, "medium", {}].
static func species_data(species_id: String) -> Array:
	_load()
	var id := BattleUtils.to_id(species_id)
	if _data.has(id):
		return _data[id]
	var sp := BattleDex.get_species(id)
	if sp != null:
		var base := BattleUtils.to_id(sp.base_species)
		if not base.is_empty() and _data.has(base):
			return _data[base]
		var root := BattleUtils.to_id(String(sp.name).get_slice("-", 0))
		if _data.has(root):
			return _data[root]
	return [64, "medium", {}]


static func base_exp(species_id: String) -> int:
	return int(species_data(species_id)[0])


static func curve_of(species_id: String) -> String:
	return String(species_data(species_id)[1])


static func ev_yield(species_id: String) -> Dictionary:
	return species_data(species_id)[2]


## Experiencia total para estar en `level` con la curva `curve`.
static func exp_for(curve: String, level: int) -> int:
	if level <= 1:
		return 0
	var n := float(mini(level, MAX_LEVEL))
	match curve:
		"fast":
			return int(floor(4.0 * n * n * n / 5.0))
		"slow":
			return int(floor(5.0 * n * n * n / 4.0))
		"parabolic":
			return int(floor(6.0 * n * n * n / 5.0 - 15.0 * n * n + 100.0 * n - 140.0))
		"erratic":
			if n <= 50: return int(floor(n * n * n * (100.0 - n) / 50.0))
			if n <= 68: return int(floor(n * n * n * (150.0 - n) / 100.0))
			if n <= 98: return int(floor(n * n * n * floor((1911.0 - 10.0 * n) / 3.0) / 500.0))
			return int(floor(n * n * n * (160.0 - n) / 100.0))
		"fluctuating":
			if n <= 15: return int(floor(n * n * n * (floor((n + 1.0) / 3.0) + 24.0) / 50.0))
			if n <= 36: return int(floor(n * n * n * (n + 14.0) / 50.0))
			return int(floor(n * n * n * (floor(n / 2.0) + 32.0) / 50.0))
	return int(n * n * n)   # medium


## Nivel que corresponde a `total_exp` con la curva.
static func level_for(curve: String, total_exp: int) -> int:
	var lv := 1
	while lv < MAX_LEVEL and total_exp >= exp_for(curve, lv + 1):
		lv += 1
	return lv
