class_name PSModGen3frlgRulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3frlg/rulesets.ts.

static var Rulesets: Dictionary = {
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "desc": "The standard ruleset for all official Smogon singles tiers (Ubers, OU, etc.)", "ruleset": ["Standard AG", "Sleep Clause Mod", "Switch Priority Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"]},
	"standarddraft": {"effectType": "ValidatorRule", "name": "Standard Draft", "desc": "The custom Draft League ruleset", "ruleset": ["Obtainable", "Nickname Clause", "Beat Up Nicknames Mod", "+Unreleased", "Sleep Clause Mod", "OHKO Clause", "Evasion Clause", "Endless Battle Clause", "HP Percentage Mod", "Cancel Mod", "One Boost Passer Clause", "Freeze Clause Mod", "Accuracy Moves Clause", "Baton Pass Trap Clause"], "banlist": ["Uber", "Smeargle + Ingrain", "Swagger", "Focus Band", "King's Rock", "Quick Claw", "Baton Pass + Ancient Power", "Baton Pass + Silver Wind"]},
	"obtainable": {"inherit": true, "onValidateSet": JSFunction.new(PSModGen3frlgRulesets._obtainable_onValidateSet_1, true)},
}

static func _obtainable_onValidateSet_1(battle, set_ = null):
	var species = battle.dex.species.get_(JS.getp(set_, "species"))
	if JS.includes(["entei", "raikou", "suicune"], JS.getp(species, "id")):
		if not (JS.truthy(JS.getp(set_, "ivs"))):
			JS.setp(set_, "ivs", {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31})
		for _k1 in JS.keys(JS.getp(set_, "ivs")):
			var stat = _k1
			if (((((stat == "atk")) and ((JS.to_num(JS.getp(JS.getp(set_, "ivs"), stat)) > 7)))) or ((((not (stat == "hp"))) and ((JS.to_num(JS.getp(JS.getp(set_, "ivs"), stat)) > 0))))):
				return [(JS.getp(set_, "name") + " must have 7 or fewer Attack IVs and 0 IVs in all other stats except HP, due to the Roaming IVs glitch.")]

