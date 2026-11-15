class_name PSModGen7Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen7/abilities.ts.

static var Abilities: Dictionary = {
	"disguise": {"inherit": true, "onDamage": JSFunction.new(PSModGen7Abilities._disguise_onDamage_1, true), "onUpdate": JSFunction.new(PSModGen7Abilities._disguise_onUpdate_2, true)},
	"darkaura": {"inherit": true, "flags": {"breakable": 1}},
	"fairyaura": {"inherit": true, "flags": {"breakable": 1}},
	"innerfocus": {"inherit": true, "rating": 1, "onTryBoost": null},
	"moody": {"inherit": true, "onResidual": JSFunction.new(PSModGen7Abilities._moody_onResidual_3, true)},
	"oblivious": {"inherit": true, "onTryBoost": null},
	"owntempo": {"inherit": true, "onTryBoost": null},
	"rattled": {"inherit": true, "onAfterBoost": null},
	"scrappy": {"inherit": true, "onTryBoost": null},
	"slowstart": {"inherit": true, "onModifyAtk": JSFunction.new(PSModGen7Abilities._slowstart_onModifyAtk_4, true), "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModGen7Abilities._slowstart_onModifySpA_5, true)},
	"soundproof": {"inherit": true, "onTryHit": JSFunction.new(PSModGen7Abilities._soundproof_onTryHit_6, true)},
	"technician": {"inherit": true, "onBasePowerPriority": 19},
}

static func _disguise_onDamage_1(battle, damage = null, target = null, source = null, effect = null):
	if ((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and (JS.includes(["mimikyu", "mimikyutotem"], JS.getp(target.species, "id"))))) and (not (target.transformed))):
		if JS.includes(["rollout", "iceball"], JS.getp(effect, "id")):
			JS.setp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount", JS.to_num(JS.getp(JS.getp(source.volatiles, JS.getp(effect, "id")), "contactHitCount")) - 1)
		battle.add("-activate", target, "ability: Disguise")
		JS.setp(battle.effectState, "busted", true)
		return 0

static func _disguise_onUpdate_2(battle, pokemon = null):
	if ((JS.includes(["mimikyu", "mimikyutotem"], JS.getp(pokemon.species, "id"))) and (JS.truthy(JS.getp(battle.effectState, "busted")))):
		var speciesid = ("Mimikyu-Busted-Totem" if JS.seq(JS.getp(pokemon.species, "id"), "mimikyutotem") else "Mimikyu-Busted")
		pokemon.formeChange(speciesid, battle.effect, true)
		pokemon.formeRegression = true

static func _moody_onResidual_3(battle, pokemon = null):
	var stats = []
	var boost = {}
	var statPlus = null
	for _k1 in JS.keys(pokemon.boosts):
		statPlus = _k1
		if (JS.to_num(JS.getp(pokemon.boosts, statPlus)) < 6):
			stats.append(statPlus)
	var randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, 2)
	stats = []
	var statMinus = null
	for _k2 in JS.keys(pokemon.boosts):
		statMinus = _k2
		if (((JS.to_num(JS.getp(pokemon.boosts, statMinus)) > -6)) and ((not JS.seq(statMinus, randomStat)))):
			stats.append(statMinus)
	randomStat = (battle.sample(stats) if JS.truthy(stats.size()) else null)
	if randomStat:
		JS.setp(boost, randomStat, -1)
	battle.boost(boost, pokemon, pokemon)

static func _slowstart_onModifyAtk_4(battle, atk = null, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(battle.effectState, "counter"))) and ((JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "category") == "Physical"))):
		return battle.chainModify(0.5)

static func _slowstart_onModifySpA_5(battle, spa = null, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(battle.effectState, "counter"))) and ((JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "category") == "Physical"))):
		return battle.chainModify(0.5)

static func _soundproof_onTryHit_6(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
		battle.add("-immune", target, "[from] ability: Soundproof")
		return JS.NULL

