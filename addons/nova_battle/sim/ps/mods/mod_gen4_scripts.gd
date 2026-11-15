class_name PSModGen4Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/scripts.ts.

static var Scripts: Dictionary = {
	"inherit": "gen5",
	"gen": 4,
	"pokemon": {"inherit": true, "getActionSpeed": JSFunction.new(PSModGen4Scripts._pokemon_getActionSpeed_1, true)},
	"checkFainted": JSFunction.new(PSModGen4Scripts._Scripts_checkFainted_2, true),
	"actions": {"inherit": true, "modifyDamage": JSFunction.new(PSModGen4Scripts._actions_modifyDamage_3, true), "hitStepInvulnerabilityEvent": JSFunction.new(PSModGen4Scripts._actions_hitStepInvulnerabilityEvent_4, true), "hitStepAccuracy": JSFunction.new(PSModGen4Scripts._actions_hitStepAccuracy_5, true), "applyRecoilDamage": JSFunction.new(PSModGen4Scripts._actions_applyRecoilDamage_6, true)},
}

static func _pokemon_getActionSpeed_1(this_):
	var speed = this_.getStat("spe", false, false)
	var trickRoomCheck = ((not this_.battle.field.getPseudoWeather("trickroom")) if JS.call_method(this_.battle.ruleTable, "has", ["twisteddimensionmod"]) else this_.battle.field.getPseudoWeather("trickroom"))
	if trickRoomCheck:
		speed = (-speed)
	return speed

static func _Scripts_checkFainted_2(this_):
	var _it1 = this_.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(this_.canSwitch(side))):
			continue
		var _it3 = side.active
		var _i4 = 0
		while _i4 < _it3.size():
			var pokemon = _it3[_i4]
			_i4 += 1
			if pokemon.fainted:
				pokemon.status = "fnt"
				pokemon.switchFlag = true
				break

static func _actions_modifyDamage_3(this_, baseDamage = null, pokemon = null, target = null, move = null, suppressMessages = null):
	if suppressMessages == null:
		suppressMessages = false
	if not (JS.getp(move, "type")):
		JS.setp(move, "type", "???")
	var type = JS.getp(move, "type")
	if ((((((JS.seq(pokemon.status, "brn")) and (JS.truthy(baseDamage)))) and ((JS.getp(move, "category") == "Physical")))) and (not (pokemon.hasAbility("guts")))):
		baseDamage = this_.battle.modify(baseDamage, 0.5)
	baseDamage = this_.battle.runEvent("ModifyDamagePhase1", pokemon, target, move, baseDamage)
	if JS.getp(move, "spreadHit"):
		var spreadModifier = (JS.getp(move, "spreadModifier") if JS.truthy(JS.getp(move, "spreadModifier")) else ((0.5 if (this_.battle.gameType == "freeforall") else 0.75)))
		this_.battle.debug(("Spread modifier: " + JS.string(spreadModifier)))
		baseDamage = this_.battle.modify(baseDamage, spreadModifier)
	baseDamage = this_.battle.priorityEvent("WeatherModifyDamage", pokemon, target, move, baseDamage)
	baseDamage = baseDamage + 2
	var isCrit = JS.getp(target.getMoveHitData(move), "crit")
	if isCrit:
		baseDamage = this_.battle.modify(baseDamage, (JS.getp(move, "critModifier") if JS.truthy(JS.getp(move, "critModifier")) else 2))
	baseDamage = JS.floor_(this_.battle.runEvent("ModifyDamagePhase2", pokemon, target, move, baseDamage))
	baseDamage = this_.battle.randomizer(baseDamage)
	if (not (type == "???")):
		var stab = 1
		if ((JS.getp(move, "forceSTAB")) or (pokemon.hasType(type))):
			stab = 1.5
		stab = this_.battle.runEvent("ModifySTAB", pokemon, target, move, stab)
		baseDamage = this_.battle.modify(baseDamage, stab)
	var typeMod = target.runEffectiveness(move)
	typeMod = JS.call_fn(this_.battle.clampIntRange, this_.battle, [typeMod, -6, 6])
	JS.setp(target.getMoveHitData(move), "typeMod", typeMod)
	if (typeMod > 0):
		if not (suppressMessages):
			this_.battle.add("-supereffective", target)
		var i = 0
		while (i < typeMod):
			baseDamage = baseDamage * 2
			i = i + 1
	if (typeMod < 0):
		if not (suppressMessages):
			this_.battle.add("-resisted", target)
		var i_2 = 0
		while (i_2 > typeMod):
			baseDamage = JS.floor_(JS.div(baseDamage, 2))
			i_2 = i_2 - 1
	if ((isCrit) and (not (suppressMessages))):
		this_.battle.add("-crit", target)
	baseDamage = this_.battle.runEvent("ModifyDamage", pokemon, target, move, baseDamage)
	if not (JS.truthy(JS.floor_(baseDamage))):
		return 1
	return JS.floor_(baseDamage)

static func _actions_hitStepInvulnerabilityEvent_4(this_, targets = null, pokemon = null, move = null):
	var hitResults = this_.battle.runEvent("Invulnerability", targets, pokemon, move)
	var _it1 = JS.iter(JS.entries_of(targets))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var target = JS.getp(_t3, 1)
		_i2 += 1
		if JS.seq(JS.getp(hitResults, i), false):
			if not (JS.getp(move, "spreadHit")):
				this_.battle.attrLastMove("[miss]")
			this_.battle.add("-miss", pokemon, target)
	return hitResults

static func _actions_hitStepAccuracy_5(this_, targets = null, pokemon = null, move = null):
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
				if (JS.to_num(pokemon.level) < JS.to_num(target.level)):
					this_.battle.add("-immune", target, "[ohko]")
					JS.setp(hitResults, i, false)
					continue
				accuracy = ((30 + pokemon.level) - target.level)
		else:
			var boostTable = [1, JS.div(4, 3), JS.div(5, 3), 2, JS.div(7, 3), JS.div(8, 3), 3]
			var boosts = null
			var boost = null
			if (not JS.seq(accuracy, true)):
				if not (JS.getp(move, "ignoreAccuracy")):
					boosts = this_.battle.runEvent("ModifyBoost", pokemon, JS.NULL, JS.NULL, JS.merge([pokemon.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "accuracy"), -6, 6])
					if (boost > 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, boost))
					else:
						accuracy = JS.div(accuracy, JS.getp(boostTable, (-boost)))
				if not (JS.getp(move, "ignoreEvasion")):
					boosts = this_.battle.runEvent("ModifyBoost", target, JS.NULL, JS.NULL, JS.merge([target.boosts]))
					boost = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.getp(boosts, "evasion"), -6, 6])
					if (boost > 0):
						accuracy = JS.div(accuracy, JS.getp(boostTable, boost))
					elif (boost < 0):
						accuracy = accuracy * JS.to_num(JS.getp(boostTable, (-boost)))
			accuracy = this_.battle.runEvent("ModifyAccuracy", target, pokemon, move, accuracy)
		if JS.getp(move, "alwaysHit"):
			accuracy = true
		else:
			accuracy = this_.battle.runEvent("Accuracy", target, pokemon, move, accuracy)
		if (((not JS.seq(accuracy, true))) and (not (this_.battle.randomChance(accuracy, 100)))):
			if not (JS.getp(move, "spreadHit")):
				this_.battle.attrLastMove("[miss]")
			this_.battle.add("-miss", pokemon, target)
			JS.setp(hitResults, i, false)
			continue
		JS.setp(hitResults, i, true)
	return hitResults

static func _actions_applyRecoilDamage_6(this_, damageDealt = null, move = null, pokemon = null):
	var recoilDamage = 0
	if JS.getp(move, "struggleRecoil"):
		recoilDamage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div(pokemon.baseMaxhp, 4)), 1])
	elif ((JS.getp(move, "mindBlownRecoil")) or (JS.getp(move, "chloroblastRecoil"))):
		recoilDamage = JS.round_(JS.div(pokemon.maxhp, 2))
	elif JS.truthy(JS.getp(move, "recoil")):
		recoilDamage = JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.floor_(JS.div((damageDealt * JS.to_num(JS.getp(JS.getp(move, "recoil"), 0))), JS.getp(JS.getp(move, "recoil"), 1))), 1])
	else:
		return JS.NULL
	if JS.getp(move, "struggleRecoil"):
		this_.battle.directDamage(recoilDamage, pokemon, pokemon, {"id": "strugglerecoil"})
	else:
		var effect = (this_.dex.conditions.get_(JS.getp(move, "name")) if JS.getp(move, "mindBlownRecoil") else "recoil")
		this_.battle.damage(recoilDamage, pokemon, pokemon, effect)
	return recoilDamage

