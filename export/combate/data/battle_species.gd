class_name BattleSpecies
extends BattleEventEffect
## Especie / forma (data/pokedex.ts + learnsets.ts). res://combate/dex_data/species/<id>.tres
##
## Las relaciones entre especies (prevo, evos, base_species, formas) se guardan por
## nombre para evitar ciclos de carga entre resources; BattleDex.get_species() las resuelve.

@export_group("Básico")
@export var types: Array[BattleType] = []
## hp, atk, def, spa, spd, spe.
@export var base_stats: Dictionary[String, int] = {"hp": 1, "atk": 1, "def": 1, "spa": 1, "spd": 1, "spe": 1}
## Habilidades por slot: "0", "1", "H" (oculta), "S" (especial).
@export var abilities: Dictionary[String, BattleAbility] = {}
@export var weight_kg: float = 0.0
@export var height_m: float = 0.0
@export var color: String = ""
## "" = según gender_ratio; "M", "F" o "N" (sin género) si es fijo.
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "M,F,N") var gender: String = ""
## Proporción {"M": 0.875, "F": 0.125}; vacío = 50/50.
@export var gender_ratio: Dictionary[String, float] = {}
@export var egg_groups: PackedStringArray = PackedStringArray()
@export var tags: PackedStringArray = PackedStringArray()

@export_group("Formas")
@export var base_species: String = ""
@export var forme: String = ""
@export var base_forme: String = ""
@export var other_formes: PackedStringArray = PackedStringArray()
## Forma de combate de la que proviene (Megas, Primal...).
@export var changes_from: String = ""
@export var required_item: String = ""
@export var required_items: PackedStringArray = PackedStringArray()
@export var required_ability: String = ""
@export var required_move: String = ""
@export var required_tera_type: String = ""
## Movimiento G-Max si puede Gigamaxizar.
@export var can_gigantamax: String = ""
@export var cannot_dynamax: bool = false

@export_group("Evolución")
@export var prevo: String = ""
@export var evos: PackedStringArray = PackedStringArray()
@export var evo_level: int = 0
@export var evo_type: String = ""
@export var evo_item: String = ""
@export var evo_move: String = ""
@export var evo_condition: String = ""

@export_group("Formatos")
## Tier de Showdown (OU, UU, Uber...), de formats-data.ts.
@export var tier: String = ""
@export var doubles_tier: String = ""
@export var nat_dex_tier: String = ""

@export_group("Movimientos")
## Movimiento (id) -> fuentes de Showdown: "9L12" (nivel 12 en gen 9), "9M" (MT),
## "9E" (huevo), "9T" (tutor), "9S0" (evento)... Vacío en formas que heredan el de su base.
@export var learnset: Dictionary[StringName, PackedStringArray] = {}
## Resto de learnsets.ts (eventData, encounters, eventOnly).
@export var learnset_data: Dictionary = {}
## Datos de Pokémon GO (data/pokemongo.ts): {"encounters": [...], "LGPERestrictiveMoves": {...}}.
## Vacío = no se obtiene en GO. Lo usa el validador para los orígenes de Gen 8+.
@export var pokemon_go: Dictionary = {}
## Datos de GO de sus formas cosméticas (id de la forma -> datos), que no tienen resource propio.
@export var pokemon_go_cosmetic: Dictionary = {}
## Learnsets de Showdown con un id que empieza por el de esta especie pero sin especie propia
## (p. ej. pokestargiant2): id -> datos crudos del learnset.
@export var orphan_learnsets: Dictionary = {}


## Especie de la que salen los datos que esta forma no define: las formas cosméticas
## (Minior-Orange, Vivillon-Marine...) solo guardan nombre y forma, y heredan tipos, stats y
## habilidades de su especie base (como hace Showdown en DexSpecies.getByID).
func resolved() -> BattleSpecies:
	if raw_keys.is_empty() or raw_keys.has("baseStats"):
		return self
	for parent_name in [base_species, changes_from]:
		if parent_name.is_empty() or parent_name == name:
			continue
		var parent: BattleSpecies = BattleDex.get_species(parent_name)
		if parent != null and parent != self:
			return parent.resolved()
	return self


func get_type_names() -> Array[String]:
	var out: Array[String] = []
	for t in types:
		if t != null:
			out.append(t.name)
	return out


func get_base_stat_total() -> int:
	var total: int = 0
	var stats := resolved().base_stats
	for s in BattleUtils.STAT_IDS:
		total += int(stats.get(s, 0))
	return total


func has_type(type_name: String) -> bool:
	return get_type_names().has(type_name)


## Learnset propio o, si está vacío, el de la forma de la que proviene / su especie base.
func get_learnset() -> Dictionary[StringName, PackedStringArray]:
	if not learnset.is_empty():
		return learnset
	for parent_name in [changes_from, base_species]:
		if parent_name.is_empty() or parent_name == name:
			continue
		var parent: BattleSpecies = BattleDex.get_species(parent_name)
		if parent != null and parent != self:
			return parent.get_learnset()
	return learnset


## true si puede aprender el movimiento (cualquier generación/fuente).
func can_learn(move: Variant) -> bool:
	var move_id := StringName(BattleUtils.to_id(move))
	var ls := get_learnset()
	if ls.has(move_id):
		return true
	var pre: BattleSpecies = BattleDex.get_species(prevo) if not prevo.is_empty() else null
	return pre != null and pre.can_learn(move_id)


func get_effect_type() -> String:
	return "Species"
