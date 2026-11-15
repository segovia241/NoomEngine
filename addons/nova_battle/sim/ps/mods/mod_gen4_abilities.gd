class_name PSModGen4Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/abilities.ts.

static var Abilities: Dictionary = {
	"airlock": {"inherit": true, "onSwitchInPriority": 13, "onSwitchIn": JSFunction.new(PSModGen4Abilities._airlock_onSwitchIn_1, true), "onStart": JSFunction.new(PSModGen4Abilities._airlock_onStart_2, true)},
	"angerpoint": {"inherit": true, "onAfterSubDamage": JSFunction.new(PSModGen4Abilities._angerpoint_onAfterSubDamage_3, true), "rating": 1.5},
	"anticipation": {"inherit": true, "onSwitchInPriority": 8},
	"baddreams": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 10},
	"blaze": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onBasePowerPriority": 2, "onBasePower": JSFunction.new(PSModGen4Abilities._blaze_onBasePower_4, true)},
	"cloudnine": {"inherit": true, "onSwitchInPriority": 13, "onSwitchIn": JSFunction.new(PSModGen4Abilities._cloudnine_onSwitchIn_5, true), "onStart": JSFunction.new(PSModGen4Abilities._cloudnine_onStart_6, true)},
	"colorchange": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._colorchange_onDamagingHit_7, true), "onAfterMoveSecondary": null},
	"compoundeyes": {"onSourceModifyAccuracyPriority": 9, "onSourceModifyAccuracy": JSFunction.new(PSModGen4Abilities._compoundeyes_onSourceModifyAccuracy_8, true), "inherit": true},
	"cutecharm": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._cutecharm_onDamagingHit_9, true)},
	"download": {"inherit": true, "onSwitchInPriority": 9, "onStart": JSFunction.new(PSModGen4Abilities._download_onStart_10, true)},
	"drizzle": {"inherit": true, "onSwitchInPriority": 11},
	"drought": {"inherit": true, "onSwitchInPriority": 11},
	"effectspore": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._effectspore_onDamagingHit_11, true)},
	"flamebody": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._flamebody_onDamagingHit_12, true)},
	"flashfire": {"inherit": true, "onTryHit": JSFunction.new(PSModGen4Abilities._flashfire_onTryHit_13, true), "condition": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onModifyDamagePhase1": JSFunction.new(PSModGen4Abilities._flashfire_onModifyDamagePhase1_14, true)}},
	"flowergift": {"inherit": true, "onSwitchInPriority": 2, "onAllyModifyAtk": JSFunction.new(PSModGen4Abilities._flowergift_onAllyModifyAtk_15, true), "onAllyModifySpD": JSFunction.new(PSModGen4Abilities._flowergift_onAllyModifySpD_16, true), "flags": {"breakable": 1}},
	"forecast": {"inherit": true, "onSwitchInPriority": 2, "flags": {"notrace": 1}},
	"forewarn": {"inherit": true, "onSwitchInPriority": 7, "onStart": JSFunction.new(PSModGen4Abilities._forewarn_onStart_17, true)},
	"frisk": {"inherit": true, "onSwitchInPriority": 6, "onStart": JSFunction.new(PSModGen4Abilities._frisk_onStart_18, true)},
	"hustle": {"inherit": true, "onSourceModifyAccuracyPriority": 7, "onSourceModifyAccuracy": JSFunction.new(PSModGen4Abilities._hustle_onSourceModifyAccuracy_19, true)},
	"hydration": {"inherit": true, "onResidual": null, "onWeather": JSFunction.new(PSModGen4Abilities._hydration_onWeather_20, true)},
	"insomnia": {"inherit": true, "rating": 2.5},
	"intimidate": {"inherit": true, "onSwitchInPriority": 10, "onStart": JSFunction.new(PSModGen4Abilities._intimidate_onStart_21, true)},
	"leafguard": {"inherit": true, "onSetStatus": JSFunction.new(PSModGen4Abilities._leafguard_onSetStatus_22, true)},
	"lightningrod": {"inherit": true, "onTryHit": null, "rating": 0},
	"liquidooze": {"inherit": true, "onSourceTryHeal": JSFunction.new(PSModGen4Abilities._liquidooze_onSourceTryHeal_23, true)},
	"magicguard": {"inherit": true, "onSetStatus": JSFunction.new(PSModGen4Abilities._magicguard_onSetStatus_24, true), "rating": 4.5},
	"minus": {"inherit": true, "onModifySpAPriority": null, "onModifySpA": JSFunction.new(PSModGen4Abilities._minus_onModifySpA_25, true)},
	"moldbreaker": {"inherit": true, "onSwitchInPriority": 4},
	"multitype": {"inherit": true, "onTakeItem": false, "onSetAbility": false},
	"naturalcure": {"inherit": true, "onCheckShow": null, "onSwitchOut": JSFunction.new(PSModGen4Abilities._naturalcure_onSwitchOut_26, true)},
	"normalize": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen4Abilities._normalize_onModifyMove_27, true)},
	"overgrow": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onBasePowerPriority": 2, "onBasePower": JSFunction.new(PSModGen4Abilities._overgrow_onBasePower_28, true)},
	"pickup": {"inherit": true, "onResidual": null, "rating": 0},
	"plus": {"inherit": true, "onModifySpAPriority": null, "onModifySpA": JSFunction.new(PSModGen4Abilities._plus_onModifySpA_29, true)},
	"poisonpoint": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._poisonpoint_onDamagingHit_30, true)},
	"pressure": {"inherit": true, "onSwitchInPriority": 3, "onDeductPP": JSFunction.new(PSModGen4Abilities._pressure_onDeductPP_31, true), "rating": 1.5},
	"roughskin": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._roughskin_onDamagingHit_32, true)},
	"sandstream": {"inherit": true, "onSwitchInPriority": 11},
	"sandveil": {"inherit": true, "onModifyAccuracyPriority": 8, "onModifyAccuracy": JSFunction.new(PSModGen4Abilities._sandveil_onModifyAccuracy_33, true)},
	"serenegrace": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen4Abilities._serenegrace_onModifyMove_34, true)},
	"shedskin": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 3},
	"simple": {"inherit": true, "onChangeBoost": null, "onModifyBoost": JSFunction.new(PSModGen4Abilities._simple_onModifyBoost_35, true)},
	"slowstart": {"inherit": true, "onSwitchInPriority": 5},
	"snowcloak": {"inherit": true, "onModifyAccuracyPriority": 8, "onModifyAccuracy": JSFunction.new(PSModGen4Abilities._snowcloak_onModifyAccuracy_36, true)},
	"snowwarning": {"inherit": true, "onSwitchInPriority": 11},
	"speedboost": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 3},
	"stall": {"inherit": true, "onFractionalPriority": JSFunction.new(PSModGen4Abilities._stall_onFractionalPriority_37, true)},
	"static": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen4Abilities._static_onDamagingHit_38, true)},
	"stench": {"inherit": true, "onModifyMove": null, "rating": 0},
	"stickyhold": {"inherit": true, "onTakeItem": JSFunction.new(PSModGen4Abilities._stickyhold_onTakeItem_39, true)},
	"stormdrain": {"inherit": true, "onTryHit": null, "rating": 0},
	"sturdy": {"inherit": true, "onDamage": null, "rating": 0},
	"swarm": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onBasePowerPriority": 2, "onBasePower": JSFunction.new(PSModGen4Abilities._swarm_onBasePower_40, true)},
	"synchronize": {"inherit": true, "onAfterSetStatus": JSFunction.new(PSModGen4Abilities._synchronize_onAfterSetStatus_41, true)},
	"tangledfeet": {"inherit": true, "onModifyAccuracyPriority": 6, "onModifyAccuracy": JSFunction.new(PSModGen4Abilities._tangledfeet_onModifyAccuracy_42, true)},
	"thickfat": {"inherit": true, "onSourceModifyAtk": null, "onSourceModifySpA": null, "onSourceBasePowerPriority": 1, "onSourceBasePower": JSFunction.new(PSModGen4Abilities._thickfat_onSourceBasePower_43, true)},
	"torrent": {"inherit": true, "onModifyAtk": null, "onModifySpA": null, "onBasePowerPriority": 2, "onBasePower": JSFunction.new(PSModGen4Abilities._torrent_onBasePower_44, true)},
	"trace": {"inherit": true, "onSwitchInPriority": 12, "onUpdate": JSFunction.new(PSModGen4Abilities._trace_onUpdate_45, true), "flags": {"notrace": 1}},
	"truant": {"inherit": true, "onBeforeMove": JSFunction.new(PSModGen4Abilities._truant_onBeforeMove_46, true), "onResidual": JSFunction.new(PSModGen4Abilities._truant_onResidual_47, true)},
	"vitalspirit": {"inherit": true, "rating": 2.5},
	"wonderguard": {"inherit": true, "onTryHit": JSFunction.new(PSModGen4Abilities._wonderguard_onTryHit_48, true)},
	"rebound": {"inherit": true, "onTryHitSide": null},
}

static func _airlock_onSwitchIn_1(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "ending", false)

static func _airlock_onStart_2(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "ending", false)

static func _angerpoint_onAfterSubDamage_3(battle, damage = null, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		return null
	if ((((null if JS.nullish(move) else JS.getp(move, "effectType")) == "Move")) and (JS.getp(target.getMoveHitData(move), "crit"))):
		target.setBoost({"atk": 6})
		battle.add("-setboost", target, "atk", 12, "[from] ability: Anger Point")

static func _blaze_onBasePower_4(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Blaze boost")
		return battle.chainModify(1.5)

static func _cloudnine_onSwitchIn_5(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "ending", false)

static func _cloudnine_onStart_6(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "ending", false)

static func _colorchange_onDamagingHit_7(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.truthy(damage))) or (not (JS.truthy(target.hp)))):
		return null
	var type = JS.getp(move, "type")
	if ((((((target.isActive) and ((not (JS.getp(move, "category") == "Status"))))) and ((not (type == "???"))))) and (not (target.hasType(type)))):
		if not (target.setType(type)):
			return false
		battle.add("-start", target, "typechange", type, "[from] ability: Color Change")

static func _compoundeyes_onSourceModifyAccuracy_8(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("compoundeyes - enhancing accuracy")
	return battle.chainModify(1.3)

static func _cutecharm_onDamagingHit_9(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(3, 10):
			source.addVolatile("attract", JS.getp(battle.effectState, "target"))

static func _download_onStart_10(battle, pokemon = null):
	var totaldef = 0
	var totalspd = 0
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			continue
		totaldef = totaldef + target.getStat("def", false, true)
		totalspd = totalspd + target.getStat("spd", false, true)
	if ((JS.truthy(totaldef)) and ((totaldef >= totalspd))):
		battle.boost({"spa": 1})
	elif JS.truthy(totalspd):
		battle.boost({"atk": 1})

static func _effectspore_onDamagingHit_11(battle, damage = null, target = null, source = null, move = null):
	if ((((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact"))))) and (battle.randomChance(3, 10))):
		var status = battle.sample(["slp", "par", "psn"])
		source.trySetStatus(status, target)

static func _flamebody_onDamagingHit_12(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(3, 10):
			source.trySetStatus("brn", target)

static func _flashfire_onTryHit_13(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Fire"))):
		if JS.seq(target.status, "frz"):
			return null
		if not (JS.truthy(target.addVolatile("flashfire"))):
			battle.add("-immune", target, "[from] ability: Flash Fire")
		return JS.NULL

static func _flashfire_onModifyDamagePhase1_14(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Flash Fire boost")
		return battle.chainModify(1.5)

static func _flowergift_onAllyModifyAtk_15(battle, atk = null):
	if battle.field.isWeather("sunnyday"):
		return battle.chainModify(1.5)

static func _flowergift_onAllyModifySpD_16(battle, spd = null):
	if battle.field.isWeather("sunnyday"):
		return battle.chainModify(1.5)

static func _forewarn_onStart_17(battle, pokemon = null):
	var warnMoves = []
	var warnBp = 1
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
			var bp = JS.getp(move, "basePower")
			if JS.getp(move, "ohko"):
				bp = 160
			if ((((JS.seq(JS.getp(move, "id"), "counter")) or (JS.seq(JS.getp(move, "id"), "metalburst")))) or (JS.seq(JS.getp(move, "id"), "mirrorcoat"))):
				bp = 120
			if ((not (JS.truthy(bp))) and ((not (JS.getp(move, "category") == "Status")))):
				bp = 80
			if (bp > warnBp):
				warnMoves = [move]
				warnBp = bp
			elif JS.seq(bp, warnBp):
				warnMoves.append(move)
	if not (JS.truthy(warnMoves.size())):
		return null
	var warnMove = battle.sample(warnMoves)
	battle.add("-activate", pokemon, "ability: Forewarn", warnMove)

static func _frisk_onStart_18(battle, pokemon = null):
	var target = pokemon.side.randomFoe()
	if JS.truthy((null if JS.nullish(target) else target.item)):
		battle.add("-item", "", JS.getp(target.getItem(), "name"), "[from] ability: Frisk", ("[of] " + JS.string(pokemon)))

static func _hustle_onSourceModifyAccuracy_19(battle, accuracy = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Physical")) and ((JS.type_of(accuracy) == "number"))):
		return battle.chainModify(0.8)

static func _hydration_onWeather_20(battle, target = null, source = null, effect = null):
	if ((JS.seq(JS.getp(effect, "id"), "raindance")) and (JS.truthy(target.status))):
		battle.add("-activate", target, "ability: Hydration")
		target.cureStatus()

static func _intimidate_onStart_21(battle, pokemon = null):
	var _f1 = func(target = null):
		return ((not ((JS.truthy(JS.getp(target.volatiles, "substitute"))) or (JS.seq((null if JS.nullish(JS.getp(target.volatiles, "substitutebroken")) else JS.getp(JS.getp(target.volatiles, "substitutebroken"), "move")), "uturn")))))
	var activated = JS.some(pokemon.adjacentFoes(), _f1)
	if not (activated):
		battle.hint("In Gen 4, Intimidate does not activate if every target has a Substitute (or the Substitute was just broken by U-turn).", false, pokemon.side)
		return null
	battle.add("-ability", pokemon, "Intimidate", "boost")
	var _it2 = pokemon.adjacentFoes()
	var _i3 = 0
	while _i3 < _it2.size():
		var target_2 = _it2[_i3]
		_i3 += 1
		if JS.truthy(JS.getp(target_2.volatiles, "substitute")):
			battle.add("-immune", target_2)
		elif JS.seq((null if JS.nullish(JS.getp(target_2.volatiles, "substitutebroken")) else JS.getp(JS.getp(target_2.volatiles, "substitutebroken"), "move")), "uturn"):
			battle.hint("In Gen 4, if U-turn breaks Substitute the incoming Intimidate does nothing.")
		else:
			battle.boost({"atk": -1}, target_2, pokemon, JS.NULL, true)

static func _leafguard_onSetStatus_22(battle, status = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "rest"):
		pass
	elif battle.field.isWeather("sunnyday"):
		return false

static func _liquidooze_onSourceTryHeal_23(battle, damage = null, target = null, source = null, effect = null):
	battle.debug(("Heal is occurring: " + JS.string(target) + " <- " + JS.string(source) + " :: " + JS.string(JS.getp(effect, "id"))))
	var canOoze = ["drain", "leechseed"]
	if ((JS.includes(canOoze, JS.getp(effect, "id"))) and ((not JS.seq((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "id")), "dreameater")))):
		battle.damage(damage, JS.NULL, JS.NULL, JS.NULL, true)
		return 0

static func _magicguard_onSetStatus_24(battle, status = null, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "toxicspikes"):
		return false

static func _minus_onModifySpA_25(battle, spa = null, pokemon = null):
	var _it1 = pokemon.allies()
	var _i2 = 0
	while _i2 < _it1.size():
		var allyActive = _it1[_i2]
		_i2 += 1
		if allyActive.hasAbility("plus"):
			return battle.chainModify(1.5)

static func _naturalcure_onSwitchOut_26(battle, pokemon = null):
	if ((not (JS.truthy(pokemon.status))) or (JS.seq(pokemon.status, "fnt"))):
		return null
	battle.add("-curestatus", pokemon, pokemon.status, "[from] ability: Natural Cure", "[silent]")
	pokemon.clearStatus()

static func _normalize_onModifyMove_27(battle, move = null):
	if (not JS.seq(JS.getp(move, "id"), "struggle")):
		JS.setp(move, "type", "Normal")

static func _overgrow_onBasePower_28(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Grass")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Overgrow boost")
		return battle.chainModify(1.5)

static func _plus_onModifySpA_29(battle, spa = null, pokemon = null):
	var _it1 = pokemon.allies()
	var _i2 = 0
	while _i2 < _it1.size():
		var allyActive = _it1[_i2]
		_i2 += 1
		if allyActive.hasAbility("minus"):
			return battle.chainModify(1.5)

static func _poisonpoint_onDamagingHit_30(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(3, 10):
			source.trySetStatus("psn", target)

static func _pressure_onDeductPP_31(battle, target = null, source = null):
	if JS.seq(target, source):
		return null
	return 1

static func _roughskin_onDamagingHit_32(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		battle.damage(JS.div(source.baseMaxhp, 8), source, target)

static func _sandveil_onModifyAccuracy_33(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if battle.field.isWeather("sandstorm"):
		battle.debug("Sand Veil - decreasing accuracy")
		return battle.chainModify(0.8)

static func _serenegrace_onModifyMove_34(battle, move = null):
	if ((JS.truthy(JS.getp(move, "secondaries"))) and ((not JS.seq(JS.getp(move, "id"), "chatter")))):
		battle.debug("doubling secondary chance")
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.truthy(JS.getp(secondary, "chance")):
				JS.setp(secondary, "chance", JS.getp(secondary, "chance") * 2)

static func _simple_onModifyBoost_35(battle, boosts = null):
	var key = null
	for _k1 in JS.keys(boosts):
		key = _k1
		JS.setp(boosts, key, JS.to_num(JS.getp(boosts, key)) * 2)

static func _snowcloak_onModifyAccuracy_36(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if battle.field.isWeather("hail"):
		battle.debug("Snow Cloak - decreasing accuracy")
		return battle.chainModify(0.8)

static func _stall_onFractionalPriority_37(battle, priority = null, pokemon = null):
	if (priority >= 0):
		return -0.1

static func _static_onDamagingHit_38(battle, damage = null, target = null, source = null, move = null):
	if ((JS.truthy(damage)) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")))):
		if battle.randomChance(3, 10):
			source.trySetStatus("par", target)

static func _stickyhold_onTakeItem_39(battle, item = null, pokemon = null, source = null):
	if ((((source) and ((not JS.seq(source, pokemon))))) or (JS.seq((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "id")), "knockoff"))):
		battle.add("-activate", pokemon, "ability: Sticky Hold")
		return false

static func _swarm_onBasePower_40(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Bug")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Swarm boost")
		return battle.chainModify(1.5)

static func _synchronize_onAfterSetStatus_41(battle, status = null, target = null, source = null, effect = null):
	if ((not (source)) or (JS.seq(source, target))):
		return null
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "toxicspikes"):
		return null
	var id = JS.getp(status, "id")
	if (((id == "slp")) or ((id == "frz"))):
		return null
	if (id == "tox"):
		id = "psn"
	source.trySetStatus(id, target)

static func _tangledfeet_onModifyAccuracy_42(battle, accuracy = null, target = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	if JS.truthy((null if JS.nullish(target) else JS.getp(target.volatiles, "confusion"))):
		battle.debug("Tangled Feet - decreasing accuracy")
		return battle.chainModify(0.5)

static func _thickfat_onSourceBasePower_43(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Ice")) or ((JS.getp(move, "type") == "Fire"))):
		return battle.chainModify(0.5)

static func _torrent_onBasePower_44(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Torrent boost")
		return battle.chainModify(1.5)

static func _trace_onUpdate_45(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "seek"))):
		return null
	var target = pokemon.side.randomFoe()
	if ((not (target)) or (target.fainted)):
		return null
	var ability = target.getAbility()
	if JS.truthy(JS.getp(JS.getp(ability, "flags"), "notrace")):
		return null
	pokemon.setAbility(ability, target)

static func _truant_onBeforeMove_46(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "truant")):
		battle.add("cant", pokemon, "ability: Truant")
		return false

static func _truant_onResidual_47(battle, pokemon = null):
	if ((not (pokemon.removeVolatile("truant"))) and (JS.truthy(pokemon.activeTurns))):
		pokemon.addVolatile("truant")

static func _wonderguard_onTryHit_48(battle, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "id"), "firefang"):
		battle.hint("In Gen 4, Fire Fang is always able to hit through Wonder Guard.", true, target.side)
		return null
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or ((JS.getp(move, "type") == "???"))):
		return null
	battle.debug(("Wonder Guard immunity: " + JS.string(JS.getp(move, "id"))))
	if (((target.runEffectiveness(move) <= 0)) or (not (target.runImmunity(move)))):
		battle.add("-immune", target, "[from] ability: Wonder Guard")
		return JS.NULL

