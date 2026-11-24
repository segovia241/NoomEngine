extends SceneTree
## Árboles de evolución de la plantilla de proyecto, desde el Dex de combate (datos de Showdown:
## prevo/evos, evoType, evoLevel, evoItem, evoMove, evoCondition y las formas Mega/Primigenia/
## Ultra/Gigamax), con los métodos de Pokémon Essentials (Evolution.method).
##
## Escribe un EvolutionTree por familia en _templates/project_base/data/evolutions/<raíz>.tres.
##   godot --headless --path . --script res://tools/rpg/build_evolutions.gd

const OUT := "res://_templates/project_base/data/evolutions"
## [especie, evolución, marca del lugar, nota] de las evoluciones por lugar de B2W2.
const B2W2_LOCATION_EVOLUTIONS := [
	["magneton", "magnezone", "Magnetic", "Cueva Electrolito (B2W2)"],
	["eevee", "leafeon", "MossRock", "Roca Musgo del Bosque Azulejo (B2W2)"],
	["eevee", "glaceon", "IceRock", "Roca Hielo del Monte Tuerca (B2W2)"],
]


func _initialize() -> void:
	var dir := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	var species := {}
	for f in DirAccess.get_files_at("res://data/dex/species"):
		if f.ends_with(".tres"):
			var sp: Resource = load("res://data/dex/species/" + f)
			species[f.get_basename()] = sp
	var trees := {}   # raíz -> EvolutionTree
	var n_evo := 0
	var n_mega := 0
	for id in species:
		var sp: Resource = species[id]
		if sp.prevo != "":
			var root := _root_of(BattleUtils.to_id(sp.prevo), species)
			var e := Evolution.new()
			e.species = BattleUtils.to_id(sp.prevo)
			e.into = id
			var m := _method_for(sp, id)
			e.method = m[0]
			e.parameter = str(m[1])
			e.note = m[2] if m.size() > 2 else ""
			_tree(trees, root).evolutions.append(e)
			n_evo += 1
		var kind := _special_kind(sp)
		if not kind.is_empty() and sp.base_species != "":
			var base := BattleUtils.to_id(sp.base_species)
			var mg := MegaEvolution.new()
			mg.species = base
			mg.form = id
			mg.kind = kind
			mg.item = BattleUtils.to_id(sp.required_item)
			mg.move = BattleUtils.to_id(sp.required_move)
			_tree(trees, _root_of(base, species)).megas.append(mg)
			n_mega += 1
	# Las evoluciones por lugar de B2W2 que la 8.ª generación cambió por piedras (CheckEvolveSpecies de
	# pokebw2: EVO_METHOD_LEVEL_MAGNETIC_FIELD, _MOSS_ROCK y _ICE_ROCK; RpgMap.evolution_flags): se
	# añaden a las de Showdown, que siguen valiendo.
	for extra in B2W2_LOCATION_EVOLUTIONS:
		var root := _root_of(extra[0], species)
		var t := _tree(trees, root)
		var dup := false
		for e0 in t.evolutions:
			dup = dup or (e0.species == extra[0] and e0.into == extra[1] and e0.method == "LocationFlag")
		if dup or not species.has(extra[1]):
			continue
		var e := Evolution.new()
		e.species = extra[0]
		e.into = extra[1]
		e.method = "LocationFlag"
		e.parameter = extra[2]
		e.note = extra[3]
		t.evolutions.append(e)
		n_evo += 1
	for root in trees:
		var t: EvolutionTree = trees[root]
		if t.evolutions.is_empty() and t.megas.is_empty():
			continue
		t.evolutions.sort_custom(func(a: Evolution, b: Evolution) -> bool: return a.species + a.into < b.species + b.into)
		ResourceSaver.save(t, OUT.path_join(root + ".tres"))
	print("Árboles: %d (%d evoluciones, %d formas Mega/Primigenia/Ultra/Gigamax)" % [trees.size(), n_evo, n_mega])
	quit()


func _tree(trees: Dictionary, root: String) -> EvolutionTree:
	if not trees.has(root):
		var t := EvolutionTree.new()
		t.root = root
		trees[root] = t
	return trees[root]


func _root_of(id: String, species: Dictionary) -> String:
	var cur := id
	for i in 5:
		var sp: Resource = species.get(cur)
		if sp == null or sp.prevo == "":
			return cur
		cur = BattleUtils.to_id(sp.prevo)
	return cur


func _special_kind(sp: Resource) -> String:
	var f: String = sp.forme
	if f.begins_with("Mega"):
		return "mega"
	if f == "Primal":
		return "primal"
	if f == "Ultra":
		return "ultra"
	if f == "Gmax" or f.ends_with("-Gmax"):
		return "gigantamax"
	return ""


## [método, parámetro, nota] de Essentials para la evolución hacia `sp`.
func _method_for(sp: Resource, id: String) -> Array:
	var t: String = sp.evo_type
	var c: String = sp.evo_condition.to_lower()
	var lv: int = sp.evo_level
	var item := BattleUtils.to_id(sp.evo_item)
	var g: String = sp.gender
	var sx := "Male" if g == "M" else ("Female" if g == "F" else "")
	match id:
		"silcoon": return ["Silcoon", lv]
		"cascoon": return ["Cascoon", lv]
		"ninjask": return ["Ninjask", lv]
		"shedinja": return ["Shedinja", 20]
	match t:
		"":
			if c.contains("night"): return ["LevelNight", lv]
			if c.contains("evening"): return ["LevelEvening", lv]
			if c.contains("during the day"): return ["LevelDay", lv]
			if c.contains("rain"): return ["LevelRain", lv]
			if c.contains("atk stat >"): return ["AttackGreater", lv]
			if c.contains("atk stat <"): return ["DefenseGreater", lv]
			if c.contains("equal"): return ["AtkDefEqual", lv]
			if c.contains("dark-type"): return ["LevelDarkInParty", lv]
			if c.contains("upside-down"): return ["Level", lv, "Con la consola boca abajo"]
			return ["Level" + sx, lv]
		"useItem":
			if c.contains("full moon") or c.contains("night"): return ["ItemNight", item]
			return ["Item" + sx, item]
		"trade":
			if item != "": return ["TradeItem", item]
			if c.begins_with("with a"): return ["TradeSpecies", BattleUtils.to_id(c.trim_prefix("with an ").trim_prefix("with a "))]
			return ["Trade", ""]
		"levelFriendship":
			if c.contains("night"): return ["HappinessNight", ""]
			if c.contains("day"): return ["HappinessDay", ""]
			return ["Happiness" + sx, ""]
		"levelHold":
			if c.contains("day"): return ["DayHoldItem", item]
			if c.contains("night"): return ["NightHoldItem", item]
			return ["HoldItem" + sx, item]
		"levelMove":
			return ["HasMove", BattleUtils.to_id(sp.evo_move)]
		"levelExtra":
			if c.contains("remoraid"): return ["HasInParty", "remoraid"]
			if c.contains("magnetic"): return ["LocationFlag", "Magnetic"]
			if c.contains("fairy"): return ["HappinessMoveType", "Fairy"]
			if c.contains("moss"): return ["LocationFlag", "MossRock"]
			if c.contains("ice"): return ["LocationFlag", "IceRock"]
			return ["Event", "", sp.evo_condition]
		"other":
			if c.contains("rage fist"): return ["LevelUseMoveCount", 20, "Rage Fist"]
			if c.contains("barb barrage"): return ["LevelUseMoveCount", 20, "Barb Barrage (estilo fuerte)"]
			if c.contains("psyshield bash"): return ["LevelUseMoveCount", 20, "Psyshield Bash (estilo rápido)"]
			if c.contains("recoil"): return ["LevelRecoilDamage", 294]
			if c.contains("1000 steps"): return ["LevelWalk", 1000]
			if c.contains("coins"): return ["LevelCoins", 999]
			if c.contains("defeat 3"): return ["LevelDefeatItsKindWithItem", 3, "Leader's Crest"]
			if c.contains("critical"): return ["BattleDealCriticalHit", 3]
			if c.contains("hp lost"): return ["AfterBattleCounter", 49, sp.evo_condition]
			return ["Event", "", sp.evo_condition]
	return ["Event", "", "%s %s" % [t, sp.evo_condition]]
