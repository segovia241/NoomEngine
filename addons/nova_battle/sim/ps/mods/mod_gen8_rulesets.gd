class_name PSModGen8Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen8/rulesets.ts.

static var Rulesets: Dictionary = {
	"standard": {"inherit": true, "ruleset": ["Standard AG", "Sleep Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"]},
	"standarddoubles": {"inherit": true, "ruleset": ["Standard AG", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Gravity Sleep Clause"]},
	"standardoms": {"inherit": true, "ruleset": ["Standard AG", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Dynamax Clause", "Overflow Stat Mod"]},
	"teampreview": {"inherit": true, "onTeamPreview": JSFunction.new(PSModGen8Rulesets._teampreview_onTeamPreview_1, true)},
	"tiershiftmod": {"inherit": true, "desc": "Pok&eacute;mon below OU get their stats, excluding HP, boosted. UU/RUBL get +10, RU/NUBL get +20, NU/PUBL get +30, and PU or lower get +40.", "onModifySpecies": JSFunction.new(PSModGen8Rulesets._tiershiftmod_onModifySpecies_2, true)},
	"bonustypemod": {"inherit": true, "desc": "Pok&eacute;mon can be nicknamed the name of a type to have that type added onto their current ones.", "onBegin": JSFunction.new(PSModGen8Rulesets._bonustypemod_onBegin_3, true), "onModifySpecies": JSFunction.new(PSModGen8Rulesets._bonustypemod_onModifySpecies_4, true)},
	"godlygiftmod": {"inherit": true, "desc": "Each Pok&eacute;mon receives one base stat from a God (Uber Pok&eacute;mon) depending on its position in the team. If there is no Uber Pok&eacute;mon, it uses the Pok&eacute;mon in the first slot.", "onValidateTeam": JSFunction.new(PSModGen8Rulesets._godlygiftmod_onValidateTeam_5, true), "onModifySpeciesPriority": 3, "onModifySpecies": JSFunction.new(PSModGen8Rulesets._godlygiftmod_onModifySpecies_6, true)},
}

static func _teampreview_onTeamPreview_1(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(JS.replace(JS.replace(pokemon.details, ", shiny", ""), JS.regex("(Arceus|Greninja|Gourgeist|Pumpkaboo|Xerneas|Silvally|Urshifu|Dudunsparce)(-[a-zA-Z?-]+)?", "g"), "$1-*"), JS.regex("(Zacian|Zamazenta)(?!-Crowned)", "g"), "$1-*")
		battle.add("poke", pokemon.side.id, details, "")
	battle.makeRequest("teampreview")

static func _tiershiftmod_onModifySpecies_2(battle, species = null, target = null, source = null, effect = null):
	if not (JS.truthy(JS.getp(species, "baseStats"))):
		return null
	var boosts = {"uu": 10, "rubl": 10, "ru": 20, "nubl": 20, "nu": 30, "publ": 30, "pu": 40, "zubl": 40, "zu": 40, "nfe": 40, "lc": 40}
	var tier = JS.call_fn(battle.toID, battle, [JS.getp(species, "tier")])
	if not (JS.has_key(boosts, tier)):
		return null
	if target:
		if (JS.getp(target.set_, "item") == "lightclay"):
			return null
		if ((JS.includes(["drizzle", "drought", "slushrush"], JS.getp(target.set_, "ability"))) and ((JS.to_num(JS.getp(boosts, tier)) > 20))):
			tier = "nubl"
	var pokemon = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	JS.setp(pokemon, "bst", JS.getp(JS.getp(pokemon, "baseStats"), "hp"))
	var boost = JS.getp(boosts, tier)
	var statName = null
	for _k1 in JS.keys(JS.getp(pokemon, "baseStats")):
		statName = _k1
		if (statName == "hp"):
			continue
		JS.setp(JS.getp(pokemon, "baseStats"), statName, JS.call_fn(battle.clampIntRange, battle, [JS.add(JS.getp(JS.getp(pokemon, "baseStats"), statName), boost), 1, 255]))
		JS.setp(pokemon, "bst", JS.add(JS.getp(pokemon, "bst"), JS.getp(JS.getp(pokemon, "baseStats"), statName)))
	return pokemon

static func _bonustypemod_onBegin_3(battle):
	battle.add("rule", "Bonus Type Mod: Pokémon can be nicknamed the name of a type to have that type added onto their current ones.")

static func _bonustypemod_onModifySpecies_4(battle, species = null, target = null, source = null, effect = null):
	if not (target):
		return null
	if ((JS.truthy(effect)) and (JS.includes(["imposter", "transform"], JS.getp(effect, "id")))):
		return null
	var typesSet = JSSet.new(JS.getp(species, "types"))
	var bonusType = battle.dex.types.get_(JS.getp(target.set_, "name"))
	if JS.getp(bonusType, "exists"):
		typesSet.add(JS.getp(bonusType, "name"))
	return JS.merge([species, {"types": ([] + JS.iter(typesSet))}])

static func _godlygiftmod_onValidateTeam_5(battle, team = null):
	var gods = JSSet.new()
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var species = JS.getp(battle, "dex").species.get_(JS.getp(set_, "species"))
		if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
			species = JS.getp(battle, "dex").species.get_(JS.getp(species, "battleOnly"))
		if ((JS.includes(["Zacian", "Zamazenta"], JS.getp(species, "baseSpecies"))) and (JS.call_method(JS.call_method(battle, "toID", [JS.getp(set_, "item")]), "startsWith", ["rusted"]))):
			species = JS.getp(battle, "dex").species.get_((JS.getp(set_, "species") + "-Crowned"))
		if JS.getp(set_, "item"):
			var item = JS.getp(battle, "dex").items.get_(JS.getp(set_, "item"))
			if (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "baseSpecies"))):
				species = JS.getp(battle, "dex").species.get_(JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "baseSpecies")))
		if ((JS.includes(["ag", "uber"], JS.call_method(battle, "toID", [(JS.getp(species, "natDexTier") if JS.call_method(JS.getp(battle, "ruleTable"), "has", ["natdexmod"]) else JS.getp(species, "tier"))]))) or (JS.seq(JS.call_method(battle, "toID", [JS.getp(set_, "ability")]), "powerconstruct"))):
			gods.add(JS.getp(species, "name"))
	if (JS.to_num(gods.size) > 1):
		return ["You have too many Gods.", ("(" + JS.join(JS.array_from(gods), ", ") + " are Gods.)")]

static func _godlygiftmod_onModifySpecies_6(battle, species = null, target = null, source = null):
	if ((source) or (not ((null if JS.nullish(target) else target.side)))):
		return null
	var _f1 = func(set_ = null):
		var godSpecies = battle.dex.species.get_(JS.getp(set_, "species"))
		var isNatDex = (null if JS.nullish(JS.getp(battle.format, "ruleTable")) else JS.call_method(JS.getp(battle.format, "ruleTable"), "has", ["natdexmod"]))
		var validator = battle.dex.formats.getRuleTable(battle.dex.formats.get_(("gen" + JS.string(battle.gen) + ("nationaldex" if ((isNatDex) and ((JS.to_num(battle.gen) >= 8))) else "ou"))))
		if JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(set_, "ability")]), "powerconstruct"):
			return true
		if JS.getp(set_, "item"):
			var item = battle.dex.items.get_(JS.getp(set_, "item"))
			if (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(set_, "species"))):
				godSpecies = battle.dex.species.get_(JS.getp(JS.getp(item, "megaStone"), JS.getp(set_, "species")))
			if ((JS.includes(["Zacian", "Zamazenta"], JS.getp(godSpecies, "baseSpecies"))) and (JS.call_method(JS.getp(item, "id"), "startsWith", ["rusted"]))):
				godSpecies = battle.dex.species.get_((JS.getp(set_, "species") + "-Crowned"))
		var isBanned = validator.isBannedSpecies(godSpecies)
		return isBanned
	var _t2 = JS.find(target.side.team, _f1)
	var god = (_t2 if JS.truthy(_t2) else JS.getp(target.side.team, 0))
	var stat = JS.getp(battle.dex.stats.ids(), JS.index_of(target.side.team, target.set_))
	var newSpecies = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	var godSpecies_2 = battle.dex.species.get_(JS.getp(god, "species"))
	if (JS.type_of(JS.getp(godSpecies_2, "battleOnly")) == "string"):
		godSpecies_2 = battle.dex.species.get_(JS.getp(godSpecies_2, "battleOnly"))
	JS.setp(newSpecies, "bst", JS.to_num(JS.getp(newSpecies, "bst")) - JS.to_num(JS.getp(JS.getp(newSpecies, "baseStats"), stat)))
	JS.setp(JS.getp(newSpecies, "baseStats"), stat, JS.getp(JS.getp(godSpecies_2, "baseStats"), stat))
	if ((JS.seq(battle.gen, 1)) and ((((stat == "spa")) or ((stat == "spd"))))):
		JS.setp(JS.getp(newSpecies, "baseStats"), "spd", JS.getp(JS.getp(godSpecies_2, "baseStats"), stat))
		JS.setp(JS.getp(newSpecies, "baseStats"), "spa", JS.getp(JS.getp(newSpecies, "baseStats"), "spd"))
	JS.setp(newSpecies, "bst", JS.add(JS.getp(newSpecies, "bst"), JS.getp(JS.getp(newSpecies, "baseStats"), stat)))
	return newSpecies

