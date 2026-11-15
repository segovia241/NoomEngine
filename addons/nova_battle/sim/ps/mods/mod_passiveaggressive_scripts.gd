class_name PSModPassiveaggressiveScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/passiveaggressive/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"actions": {"hitStepMoveHitLoop": JSFunction.new(PSModPassiveaggressiveScripts._actions_hitStepMoveHitLoop_1, true), "applyRecoilDamage": JSFunction.new(PSModPassiveaggressiveScripts._actions_applyRecoilDamage_2, true)},
}

static func _actions_hitStepMoveHitLoop_1(this_, targets = null, pokemon = null, move = null):
	var damage = []
	var _it1 = JS.iter(range(targets.size()))
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		JS.setp(damage, i, 0)
	JS.setp(move, "totalDamage", 0)
	pokemon.lastDamage = 0
	var targetHits = (JS.getp(move, "multihit") if JS.truthy(JS.getp(move, "multihit")) else 1)
	if (targetHits is Array):
		if ((JS.seq(JS.getp(targetHits, 0), 2)) and (JS.seq(JS.getp(targetHits, 1), 5))):
			if (JS.to_num(this_.battle.gen) >= 5):
				targetHits = this_.battle.sample([2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 5, 5, 5])
				if (((targetHits < 4)) and (pokemon.hasItem("loadeddice"))):
					targetHits = (5 - this_.battle.random(2))
			else:
				targetHits = this_.battle.sample([2, 2, 2, 3, 3, 3, 4, 5])
		else:
			targetHits = this_.battle.random(JS.getp(targetHits, 0), JS.add(JS.getp(targetHits, 1), 1))
	if ((JS.seq(targetHits, 10)) and (pokemon.hasItem("loadeddice"))):
		targetHits = targetHits - this_.battle.random(7)
	targetHits = JS.floor_(targetHits)
	var nullDamage = true
	var moveDamage = []
	var isSleepUsable = (JS.getp(move, "sleepUsable") if (JS.getp(move, "sleepUsable")) else JS.getp(this_.dex.moves.get_(JS.getp(move, "sourceEffect")), "sleepUsable"))
	var targetsCopy = JS.arr_slice(targets, 0)
	var hit = null
	hit = 1
	while (hit <= targetHits):
		if JS.includes(damage, false):
			break
		if (((((hit > 1)) and (JS.seq(pokemon.status, "slp")))) and (((not (isSleepUsable)) or (JS.seq(this_.battle.gen, 4))))):
			break
		var _f3 = func(target = null):
			return (not JS.truthy((null if JS.nullish(target) else target.hp)))
		if JS.every(targets, _f3):
			break
		JS.setp(move, "hit", hit)
		if ((JS.getp(move, "smartTarget")) and ((targets.size() > 1))):
			targetsCopy = [JS.getp(targets, (hit - 1))]
			damage = [JS.getp(damage, (hit - 1))]
		else:
			targetsCopy = JS.arr_slice(targets, 0)
		var target_2 = JS.getp(targetsCopy, 0)
		if ((target_2) and ((JS.type_of(JS.getp(move, "smartTarget")) == "boolean"))):
			if (hit > 1):
				this_.battle.addMove("-anim", pokemon, JS.getp(move, "name"), target_2)
			else:
				this_.battle.retargetLastMove(target_2)
		if ((((target_2) and (JS.getp(move, "multiaccuracy")))) and ((hit > 1))):
			var accuracy = JS.getp(move, "accuracy")
			var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
			if (not JS.seq(accuracy, true)):
				if not (JS.getp(move, "ignoreAccuracy")):
					var boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					var boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
					if (boost > 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
					else:
						accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
				if not (JS.getp(move, "ignoreEvasion")):
					var boosts_2 = this_.battle.runEvent("ModifyBoost", target_2, JS.NULL, JS.NULL, JS.merge([target_2.boosts]))
					var boost_2 = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts_2, "evasion"), -6, 6])
					if (boost_2 > 0):
						accuracy = JS.div(accuracy, JS.getp(boostTable, boost_2))
					elif (boost_2 < 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost_2)))
			accuracy = this_.battle.runEvent("ModifyAccuracy", target_2, pokemon, move, accuracy)
			if not (JS.getp(move, "alwaysHit")):
				accuracy = this_.battle.runEvent("Accuracy", target_2, pokemon, move, accuracy)
				if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
					break
		var moveData = move
		if not (JS.truthy(JS.getp(moveData, "flags"))):
			JS.setp(moveData, "flags", {})
		var moveDamageThisHit = null
		var _t4 = this_.spreadMoveHit(targetsCopy, pokemon, move, moveData)
		moveDamageThisHit = JS.getp(_t4, 0)
		targetsCopy = JS.getp(_t4, 1)
		if JS.getp(move, "smartTarget"):
			JS.push(moveDamage, JS.iter(moveDamageThisHit))
		else:
			moveDamage = moveDamageThisHit
		var _f5 = func(val = null):
			return (not JS.seq(val, false))
		if not (JS.some(moveDamage, _f5)):
			break
		nullDamage = false
		var _it6 = JS.iter(JS.entries_of(moveDamage))
		var _i7 = 0
		while _i7 < _it6.size():
			var _t8 = _it6[_i7]
			var i_2 = JS.getp(_t8, 0)
			var md = JS.getp(_t8, 1)
			_i7 += 1
			if ((JS.getp(move, "smartTarget")) and ((not JS.seq(i_2, (hit - 1))))):
				continue
			JS.setp(damage, i_2, (0 if ((JS.seq(md, true)) or (not (JS.truthy(md)))) else md))
			JS.setp(move, "totalDamage", JS.getp(move, "totalDamage") + JS.getp(damage, i_2))
		this_.battle.eachEvent("Update")
		if ((not (JS.truthy(pokemon.hp))) and (JS.seq(targets.size(), 1))):
			hit = hit + 1
			break
		hit = hit + 1
	if JS.seq(hit, 1):
		return JS.fill(damage, false)
	if nullDamage:
		JS.fill(damage, false)
	this_.battle.resolveFaints({"checkWin": (not JS.truthy(pokemon.hp))})
	if ((JS.truthy(JS.getp(move, "multihit"))) and ((not (JS.type_of(JS.getp(move, "smartTarget")) == "boolean")))):
		this_.battle.add("-hitcount", JS.getp(targets, 0), (hit - 1))
	if JS.truthy(JS.getp(move, "totalDamage")):
		this_.applyRecoilDamage(JS.getp(move, "totalDamage"), move, pokemon)
	if JS.getp(move, "smartTarget"):
		targetsCopy = JS.arr_slice(targets, 0)
	var _it9 = JS.iter(JS.entries_of(targetsCopy))
	var _i10 = 0
	while _i10 < _it9.size():
		var _t11 = _it9[_i10]
		var i_3 = JS.getp(_t11, 0)
		var target_3 = JS.getp(_t11, 1)
		_i10 += 1
		if ((target_3) and ((not JS.seq(pokemon, target_3)))):
			target_3.gotAttacked(move, JS.getp(moveDamage, i_3), pokemon)
			if (JS.type_of(JS.getp(moveDamage, i_3)) == "number"):
				target_3.timesAttacked = target_3.timesAttacked + (1 if JS.getp(move, "smartTarget") else (hit - 1))
	if ((JS.getp(move, "ohko")) and (not (JS.truthy(JS.getp(targets, 0).hp)))):
		this_.battle.add("-ohko")
	var _f12 = func(val_2 = null):
		return ((not (not (JS.truthy(val_2)))) or (JS.seq(val_2, 0)))
	if not (JS.some(damage, _f12)):
		return damage
	this_.battle.eachEvent("Update")
	if not (this_.battle.suppressingSecondaries()):
		var _f13 = func(val_3 = null):
			return (not not (val_3))
		this_.afterMoveSecondaryEvent(JS.filter(targetsCopy, _f13), pokemon, move)
		var _it14 = JS.iter(JS.entries_of(damage))
		var _i15 = 0
		while _i15 < _it14.size():
			var _t16 = _it14[_i15]
			var i_4 = JS.getp(_t16, 0)
			var d = JS.getp(_t16, 1)
			_i15 += 1
			var curDamage = (JS.getp(move, "totalDamage") if JS.seq(targets.size(), 1) else d)
			if (((JS.type_of(curDamage) == "number")) and (JS.truthy(JS.getp(targets, i_4).hp))):
				var targetHPBeforeDamage = (((JS.getp(targets, i_4).hurtThisTurn if JS.truthy(JS.getp(targets, i_4).hurtThisTurn) else 0)) + curDamage)
				this_.battle.runEvent("EmergencyExit", JS.getp(targets, i_4), pokemon, null, targetHPBeforeDamage)
	return damage

static func _actions_applyRecoilDamage_2(this_, damageDealt = null, move = null, pokemon = null):
	var calc = PSModPassiveaggressiveScripts.calculate(this_.battle, pokemon, pokemon, JS.getp(move, "id"))
	if not (JS.truthy(calc)):
		return 0
	var recoilDamage = 0
	if JS.getp(move, "struggleRecoil"):
		recoilDamage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.round_(JS.div(pokemon.baseMaxhp, 4)), 1])
	elif ((JS.getp(move, "mindBlownRecoil")) or (JS.getp(move, "chloroblastRecoil"))):
		recoilDamage = JS.round_(JS.div((calc * pokemon.maxhp), 2))
	elif JS.truthy(JS.getp(move, "recoil")):
		recoilDamage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.round_(JS.div(((damageDealt * calc) * JS.to_num(JS.getp(JS.getp(move, "recoil"), 0))), JS.getp(JS.getp(move, "recoil"), 1))), 1])
	else:
		return JS.NULL
	var hpBeforeRecoil = pokemon.hp
	if JS.getp(move, "struggleRecoil"):
		this_.battle.directDamage(recoilDamage, pokemon, pokemon, {"id": "strugglerecoil"})
	else:
		var effect = (this_.dex.conditions.get_(JS.getp(move, "name")) if JS.getp(move, "mindBlownRecoil") else "recoil")
		this_.battle.damage(recoilDamage, pokemon, pokemon, effect)
	this_.battle.runEvent("EmergencyExit", pokemon, pokemon, null, hpBeforeRecoil)
	return recoilDamage

static func calculate(battle = null, source = null, pokemon = null, moveid = null):
	if moveid == null:
		moveid = "tackle"
	var move = battle.dex.getActiveMove(moveid)
	JS.setp(move, "type", JS.getp(source.getTypes(), 0))
	var typeMod = JS.num(pow(2, JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(move), -6, 6])))
	if not (pokemon.runImmunity(move)):
		return 0
	return typeMod

