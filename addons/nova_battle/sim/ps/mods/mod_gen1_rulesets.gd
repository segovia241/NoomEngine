class_name PSModGen1Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1/rulesets.ts.

static var Rulesets: Dictionary = {
	"standardag": {"inherit": true, "ruleset": ["Obtainable", "Desync Clause Mod", "HP Percentage Mod", "Cancel Mod", "Endless Battle Clause"]},
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "ruleset": ["Standard AG", "Sleep Clause Mod", "Freeze Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause"], "banlist": ["Dig", "Fly"]},
	"350cupmod": {"effectType": "Rule", "name": "350 Cup Mod", "desc": "If a Pok&eacute;mon's BST is 350 or lower, all of its stats get doubled.", "onBegin": JSFunction.new(PSModGen1Rulesets._350cupmod_onBegin_1, true), "onModifySpecies": JSFunction.new(PSModGen1Rulesets._350cupmod_onModifySpecies_2, true)},
	"flippedmod": {"effectType": "Rule", "name": "Flipped Mod", "desc": "Every Pok&eacute;mon's stats are reversed. HP becomes Spe, Atk becomes Spc, Def stays the same.", "onBegin": JSFunction.new(PSModGen1Rulesets._flippedmod_onBegin_3, true), "onModifySpecies": JSFunction.new(PSModGen1Rulesets._flippedmod_onModifySpecies_4, true)},
	"scalemonsmod": {"effectType": "Rule", "name": "Scalemons Mod", "desc": "Every Pok&eacute;mon's stats, barring HP, are scaled to give them a BST as close to 500 as possible", "onBegin": JSFunction.new(PSModGen1Rulesets._scalemonsmod_onBegin_5, true), "onModifySpecies": JSFunction.new(PSModGen1Rulesets._scalemonsmod_onModifySpecies_6, true)},
}

static func _350cupmod_onBegin_1(battle):
	battle.add("rule", "350 Cup Mod: If a Pokemon's BST is 350 or lower, all of its stats get doubled.")

static func _350cupmod_onModifySpecies_2(battle, species = null):
	var newSpecies = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	var bst = JS.getp(newSpecies, "bst")
	if (JS.to_num(bst) <= 350):
		JS.setp(newSpecies, "bst", 0)
		for _k1 in JS.keys(JS.getp(newSpecies, "baseStats")):
			var stat = _k1
			if (stat == "spd"):
				continue
			JS.setp(JS.getp(newSpecies, "baseStats"), stat, JS.call_fn(battle.clampIntRange, battle, [(JS.to_num(JS.getp(JS.getp(newSpecies, "baseStats"), stat)) * 2), 1, 255]))
			JS.setp(newSpecies, "bst", JS.add(JS.getp(newSpecies, "bst"), JS.getp(JS.getp(newSpecies, "baseStats"), stat)))
		JS.setp(JS.getp(newSpecies, "baseStats"), "spd", JS.getp(JS.getp(newSpecies, "baseStats"), "spa"))
	return newSpecies

static func _flippedmod_onBegin_3(battle):
	battle.add("rule", "Pokemon have their stats flipped (HP becomes Spe, vice versa).")

static func _flippedmod_onModifySpecies_4(battle, species = null):
	var newSpecies = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	var stats = {"hp": JS.getp(JS.getp(newSpecies, "baseStats"), "spe"), "atk": JS.getp(JS.getp(newSpecies, "baseStats"), "spa"), "def": JS.getp(JS.getp(newSpecies, "baseStats"), "def"), "spa": JS.getp(JS.getp(newSpecies, "baseStats"), "atk"), "spd": JS.getp(JS.getp(newSpecies, "baseStats"), "atk"), "spe": JS.getp(JS.getp(newSpecies, "baseStats"), "hp")}
	for _k1 in JS.keys(JS.getp(newSpecies, "baseStats")):
		var i = _k1
		JS.setp(JS.getp(newSpecies, "baseStats"), i, JS.getp(stats, i))
	return newSpecies

static func _scalemonsmod_onBegin_5(battle):
	battle.add("rule", "Scalemons Mod: Every Pokemon's stats, barring HP, are scaled to come as close to a BST of 500 as possible")

static func _scalemonsmod_onModifySpecies_6(battle, species = null, target = null, source = null):
	var newSpecies = JS.call_fn(battle.dex.deepClone, battle.dex, [species])
	var pst = (JS.to_num(JS.getp(newSpecies, "bst")) - JS.to_num(JS.getp(JS.getp(newSpecies, "baseStats"), "hp")))
	var scale = (500 - JS.to_num(JS.getp(JS.getp(newSpecies, "baseStats"), "hp")))
	JS.setp(newSpecies, "bst", JS.getp(JS.getp(newSpecies, "baseStats"), "hp"))
	for _k1 in JS.keys(JS.getp(newSpecies, "baseStats")):
		var stat = _k1
		if (((stat == "hp")) or ((stat == "spd"))):
			continue
		JS.setp(JS.getp(newSpecies, "baseStats"), stat, JS.call_fn(battle.clampIntRange, battle, [JS.div((JS.to_num(JS.getp(JS.getp(newSpecies, "baseStats"), stat)) * scale), pst), 1, 255]))
		JS.setp(newSpecies, "bst", JS.add(JS.getp(newSpecies, "bst"), JS.getp(JS.getp(newSpecies, "baseStats"), stat)))
	JS.setp(JS.getp(newSpecies, "baseStats"), "spd", JS.getp(JS.getp(newSpecies, "baseStats"), "spa"))
	return newSpecies

