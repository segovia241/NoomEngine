class_name PSModGen8dlc1Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen8dlc1/abilities.ts.

static var Abilities: Dictionary = {
	"asoneglastrier": {"inherit": true, "isNonstandard": "Unobtainable"},
	"asonespectrier": {"inherit": true, "isNonstandard": "Unobtainable"},
	"chillingneigh": {"inherit": true, "isNonstandard": "Unobtainable"},
	"curiousmedicine": {"inherit": true, "isNonstandard": "Unobtainable"},
	"disguise": {"inherit": true, "onDamage": JSFunction.new(PSModGen8dlc1Abilities._disguise_onDamage_1, true)},
	"dragonsmaw": {"inherit": true, "isNonstandard": "Unobtainable"},
	"grimneigh": {"inherit": true, "isNonstandard": "Unobtainable"},
	"iceface": {"inherit": true, "onDamage": JSFunction.new(PSModGen8dlc1Abilities._iceface_onDamage_2, true)},
	"transistor": {"inherit": true, "isNonstandard": "Unobtainable"},
}

static func _disguise_onDamage_1(battle, damage = null, target = null, source = null, effect = null):
	if ((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))))) and (not (target.transformed))):
		if JS.includes(["rollout", "iceball"], JS.getp(effect, "id")):
			JS.setp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount", JS.to_num(JS.getp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount")) - 1)
		battle.add("-activate", target, "ability: Disguise")
		JS.setp(battle.effectState, "busted", true)
		return 0

static func _iceface_onDamage_2(battle, damage = null, target = null, source = null, effect = null):
	if ((((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and ((JS.getp(effect, "category") == "Physical")))) and (JS.seq(JS.getp(target.species, "id"), "eiscue")))) and (not (target.transformed))):
		if JS.includes(["rollout", "iceball"], JS.getp(effect, "id")):
			JS.setp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount", JS.to_num(JS.getp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount")) - 1)
		battle.add("-activate", target, "ability: Disguise")
		JS.setp(battle.effectState, "busted", true)
		return 0

