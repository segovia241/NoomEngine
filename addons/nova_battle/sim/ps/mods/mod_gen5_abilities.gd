class_name PSModGen5Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen5/abilities.ts.

static var Abilities: Dictionary = {
	"anticipation": {"inherit": true, "onStart": JSFunction.new(PSModGen5Abilities._anticipation_onStart_1, true)},
	"frisk": {"inherit": true, "onStart": JSFunction.new(PSModGen5Abilities._frisk_onStart_2, true)},
	"infiltrator": {"inherit": true, "rating": 1.5},
	"keeneye": {"inherit": true, "onModifyMove": null},
	"magicbounce": {"inherit": true, "onAllyTryHitSide": JSFunction.new(PSModGen5Abilities._magicbounce_onAllyTryHitSide_3, true)},
	"oblivious": {"inherit": true, "onUpdate": JSFunction.new(PSModGen5Abilities._oblivious_onUpdate_4, true), "onTryHit": JSFunction.new(PSModGen5Abilities._oblivious_onTryHit_5, true), "rating": 0.5},
	"overcoat": {"inherit": true, "onImmunity": JSFunction.new(PSModGen5Abilities._overcoat_onImmunity_6, true), "onTryHit": null, "flags": {}, "rating": 0.5},
	"sapsipper": {"inherit": true, "onAllyTryHitSide": null},
	"serenegrace": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen5Abilities._serenegrace_onModifyMove_7, true)},
	"soundproof": {"inherit": true, "onAllyTryHitSide": null},
	"rebound": {"inherit": true, "onAllyTryHitSide": JSFunction.new(PSModGen5Abilities._rebound_onAllyTryHitSide_8, true)},
}

static func _anticipation_onStart_1(battle, pokemon = null):
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		var _it3 = target.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var move = battle.dex.moves.get_(JS.getp(moveSlot, "move"))
			if (((not (JS.getp(move, "category") == "Status"))) and (((((battle.dex.getImmunity(JS.getp(move, "type"), pokemon)) and ((battle.dex.getEffectiveness(JS.getp(move, "type"), pokemon) > 0)))) or (JS.getp(move, "ohko"))))):
				battle.add("-ability", pokemon, "Anticipation")
				return null

static func _frisk_onStart_2(battle, pokemon = null):
	var target = pokemon.side.randomFoe()
	if JS.truthy((null if JS.nullish(target) else target.item)):
		battle.add("-item", "", JS.getp(target.getItem(), "name"), "[from] ability: Frisk", ("[of] " + JS.string(pokemon)))

static func _magicbounce_onAllyTryHitSide_3(battle, target = null, source = null, move = null):
	if ((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	JS.setp(move, "hasBounced", true)
	return JS.NULL

static func _oblivious_onUpdate_4(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "attract")):
		pokemon.removeVolatile("attract")
		battle.add("-end", pokemon, "move: Attract", "[from] ability: Oblivious")

static func _oblivious_onTryHit_5(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "id"), "captivate"):
		battle.add("-immune", pokemon, "[from] Oblivious")
		return JS.NULL

static func _overcoat_onImmunity_6(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "hail"))):
		return false

static func _serenegrace_onModifyMove_7(battle, move = null):
	if ((JS.truthy(JS.getp(move, "secondaries"))) and ((not JS.seq(JS.getp(move, "id"), "secretpower")))):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)

static func _rebound_onAllyTryHitSide_8(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(battle.effectState, "target"), "activeTurns")):
		return null
	if ((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable"))))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	JS.setp(move, "hasBounced", true)
	return JS.NULL

