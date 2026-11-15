class_name PSModTeraoverrideScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/teraoverride/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"actions": {"hitStepAccuracy": JSFunction.new(PSModTeraoverrideScripts._actions_hitStepAccuracy_1, true)},
}

static func _actions_hitStepAccuracy_1(this_, targets = null, pokemon = null, move = null):
	var hitResults = []
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		this_.battle.activeTarget = target
		var accuracy = JS.getp(move, "accuracy")
		if JS.getp(move, "ohko"):
			if not (JS.truthy(target.isSemiInvulnerable())):
				accuracy = 30
				if (not JS.seq(JS.getp(move, "ohko"), true)):
					JS.setp((move), "ohko", pokemon.teraType)
				if ((((JS.seq(JS.getp(move, "ohko"), pokemon.teraType)) and ((JS.to_num(this_.battle.gen) >= 7)))) and (not (pokemon.hasType(pokemon.teraType)))):
					accuracy = 20
				if ((((not (JS.truthy(JS.getp(target.volatiles, "dynamax")))) and ((JS.to_num(pokemon.level) >= JS.to_num(target.level))))) and (((JS.seq(JS.getp(move, "ohko"), true)) or (not (target.hasType(JS.getp(move, "ohko"))))))):
					accuracy = accuracy + ((pokemon.level - target.level))
				else:
					this_.battle.add("-immune", target, "[ohko]")
					JS.setp(hitResults, i, false)
					continue
		else:
			accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
			if (not JS.seq(accuracy, true)):
				var boost = 0
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = this_.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [(boost - JS.to_num(JS.getp(boosts_2, "evasion"))), -6, 6])
				if (boost > 0):
					accuracy = JS.call_fn(this_.battle.trunc, this_.battle, [JS.div((accuracy * ((3 + boost))), 3)])
				elif (boost < 0):
					accuracy = JS.call_fn(this_.battle.trunc, this_.battle, [JS.div((accuracy * 3), ((3 - boost)))])
		if ((((JS.getp(move, "alwaysHit")) or (((((JS.seq(JS.getp(move, "id"), "toxic")) and ((JS.to_num(this_.battle.gen) >= 8)))) and (pokemon.hasType(pokemon.teraType)))))) or ((((((JS.getp(move, "target") == "self")) and ((JS.getp(move, "category") == "Status")))) and (not (JS.truthy(target.isSemiInvulnerable())))))):
			accuracy = true
		else:
			accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
		if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
			if JS.getp(move, "smartTarget"):
				JS.setp(move, "smartTarget", false)
			else:
				if not (JS.getp(move, "spreadHit")):
					this_.battle.attrLastMove("[miss]")
				this_.battle.add("-miss", pokemon, target)
			if ((((not (JS.getp(move, "ohko"))) and (pokemon.hasItem("blunderpolicy")))) and (pokemon.useItem())):
				this_.battle.boost({"spe": 2}, pokemon)
			JS.setp(hitResults, i, false)
			continue
		JS.setp(hitResults, i, true)
	return hitResults

