class_name PSModTeraoverrideMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/teraoverride/moves.ts.

static var Moves: Dictionary = {
	"aurawheel": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._aurawheel_onModifyType_1, true)},
	"burnup": {"inherit": true, "onTryMove": JSFunction.new(PSModTeraoverrideMoves._burnup_onTryMove_2, true)},
	"charge": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModTeraoverrideMoves._charge_onStart_3, true), "onRestart": JSFunction.new(PSModTeraoverrideMoves._charge_onRestart_4, true), "onBasePowerPriority": 9, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._charge_onBasePower_5, true), "onMoveAborted": JSFunction.new(PSModTeraoverrideMoves._charge_onMoveAborted_6, true), "onAfterMove": JSFunction.new(PSModTeraoverrideMoves._charge_onAfterMove_7, true), "onEnd": JSFunction.new(PSModTeraoverrideMoves._charge_onEnd_8, true)}},
	"curse": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideMoves._curse_onModifyMove_9, true), "onTryHit": JSFunction.new(PSModTeraoverrideMoves._curse_onTryHit_10, true)},
	"doubleshock": {"inherit": true, "onTryMove": JSFunction.new(PSModTeraoverrideMoves._doubleshock_onTryMove_11, true)},
	"dragoncheer": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModTeraoverrideMoves._dragoncheer_onStart_12, true), "onModifyCritRatio": JSFunction.new(PSModTeraoverrideMoves._dragoncheer_onModifyCritRatio_13, true)}},
	"electricterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModTeraoverrideMoves._electricterrain_durationCallback_14, true), "onSetStatus": JSFunction.new(PSModTeraoverrideMoves._electricterrain_onSetStatus_15, true), "onTryAddVolatile": JSFunction.new(PSModTeraoverrideMoves._electricterrain_onTryAddVolatile_16, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._electricterrain_onBasePower_17, true), "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._electricterrain_onFieldStart_18, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._electricterrain_onFieldEnd_19, true)}},
	"electrify": {"inherit": true, "condition": {"duration": 1, "onStart": JSFunction.new(PSModTeraoverrideMoves._electrify_onStart_20, true), "onModifyTypePriority": -2, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._electrify_onModifyType_21, true)}},
	"firepledge": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideMoves._firepledge_onModifyMove_22, true), "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModTeraoverrideMoves._firepledge_onSideStart_23, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModTeraoverrideMoves._firepledge_onResidual_24, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 8, "onSideEnd": JSFunction.new(PSModTeraoverrideMoves._firepledge_onSideEnd_25, true)}},
	"flowershield": {"inherit": true, "onHitField": JSFunction.new(PSModTeraoverrideMoves._flowershield_onHitField_26, true)},
	"flyingpress": {"inherit": true, "onEffectiveness": JSFunction.new(PSModTeraoverrideMoves._flyingpress_onEffectiveness_27, true)},
	"foresight": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModTeraoverrideMoves._foresight_onStart_28, true), "onNegateImmunity": JSFunction.new(PSModTeraoverrideMoves._foresight_onNegateImmunity_29, true), "onModifyBoost": JSFunction.new(PSModTeraoverrideMoves._foresight_onModifyBoost_30, true)}},
	"forestscurse": {"inherit": true, "onHit": JSFunction.new(PSModTeraoverrideMoves._forestscurse_onHit_31, true)},
	"freezedry": {"inherit": true, "onEffectiveness": JSFunction.new(PSModTeraoverrideMoves._freezedry_onEffectiveness_32, true)},
	"gmaxcannonade": {"inherit": true, "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModTeraoverrideMoves._gmaxcannonade_onSideStart_33, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModTeraoverrideMoves._gmaxcannonade_onResidual_34, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 11, "onSideEnd": JSFunction.new(PSModTeraoverrideMoves._gmaxcannonade_onSideEnd_35, true)}},
	"gmaxsteelsurge": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModTeraoverrideMoves._gmaxsteelsurge_onSideStart_36, true), "onSwitchIn": JSFunction.new(PSModTeraoverrideMoves._gmaxsteelsurge_onSwitchIn_37, true)}},
	"gmaxvinelash": {"inherit": true, "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModTeraoverrideMoves._gmaxvinelash_onSideStart_38, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModTeraoverrideMoves._gmaxvinelash_onResidual_39, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 11, "onSideEnd": JSFunction.new(PSModTeraoverrideMoves._gmaxvinelash_onSideEnd_40, true)}},
	"gmaxvolcalith": {"inherit": true, "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModTeraoverrideMoves._gmaxvolcalith_onSideStart_41, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModTeraoverrideMoves._gmaxvolcalith_onResidual_42, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 11, "onSideEnd": JSFunction.new(PSModTeraoverrideMoves._gmaxvolcalith_onSideEnd_43, true)}},
	"gmaxwildfire": {"inherit": true, "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModTeraoverrideMoves._gmaxwildfire_onSideStart_44, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModTeraoverrideMoves._gmaxwildfire_onResidual_45, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 11, "onSideEnd": JSFunction.new(PSModTeraoverrideMoves._gmaxwildfire_onSideEnd_46, true)}},
	"grasspledge": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideMoves._grasspledge_onModifyMove_47, true)},
	"grassyterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModTeraoverrideMoves._grassyterrain_durationCallback_48, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._grassyterrain_onBasePower_49, true), "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._grassyterrain_onFieldStart_50, true), "onResidualOrder": 5, "onResidualSubOrder": 2, "onResidual": JSFunction.new(PSModTeraoverrideMoves._grassyterrain_onResidual_51, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._grassyterrain_onFieldEnd_52, true)}},
	"iondeluge": {"inherit": true, "condition": {"duration": 1, "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._iondeluge_onFieldStart_53, true), "onModifyTypePriority": -2, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._iondeluge_onModifyType_54, true)}},
	"leechseed": {"inherit": true, "onTryImmunity": JSFunction.new(PSModTeraoverrideMoves._leechseed_onTryImmunity_55, true)},
	"magicpowder": {"inherit": true, "onHit": JSFunction.new(PSModTeraoverrideMoves._magicpowder_onHit_56, true)},
	"miracleeye": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModTeraoverrideMoves._miracleeye_onStart_57, true), "onNegateImmunity": JSFunction.new(PSModTeraoverrideMoves._miracleeye_onNegateImmunity_58, true), "onModifyBoost": JSFunction.new(PSModTeraoverrideMoves._miracleeye_onModifyBoost_59, true)}},
	"mistyterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_durationCallback_60, true), "onSetStatus": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_onSetStatus_61, true), "onTryAddVolatile": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_onTryAddVolatile_62, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_onBasePower_63, true), "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_onFieldStart_64, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._mistyterrain_onFieldEnd_65, true)}},
	"mudsport": {"inherit": true, "condition": {"duration": 5, "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._mudsport_onFieldStart_66, true), "onBasePowerPriority": 1, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._mudsport_onBasePower_67, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 4, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._mudsport_onFieldEnd_68, true)}},
	"naturalgift": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._naturalgift_onModifyType_69, true)},
	"powder": {"inherit": true, "condition": {"duration": 1, "onStart": JSFunction.new(PSModTeraoverrideMoves._powder_onStart_70, true), "onTryMovePriority": -1, "onTryMove": JSFunction.new(PSModTeraoverrideMoves._powder_onTryMove_71, true)}},
	"psychicterrain": {"inherit": true, "condition": {"effectType": "Terrain", "duration": 5, "durationCallback": JSFunction.new(PSModTeraoverrideMoves._psychicterrain_durationCallback_72, true), "onTryHitPriority": 4, "onTryHit": JSFunction.new(PSModTeraoverrideMoves._psychicterrain_onTryHit_73, true), "onBasePowerPriority": 6, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._psychicterrain_onBasePower_74, true), "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._psychicterrain_onFieldStart_75, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 7, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._psychicterrain_onFieldEnd_76, true)}},
	"tarshot": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModTeraoverrideMoves._tarshot_onStart_77, true), "onEffectivenessPriority": -2, "onEffectiveness": JSFunction.new(PSModTeraoverrideMoves._tarshot_onEffectiveness_78, true)}},
	"roost": {"inherit": true, "condition": {"duration": 1, "onResidualOrder": 25, "onStart": JSFunction.new(PSModTeraoverrideMoves._roost_onStart_79, true), "onTypePriority": -1, "onType": JSFunction.new(PSModTeraoverrideMoves._roost_onType_80, true)}},
	"rototiller": {"inherit": true, "onHitField": JSFunction.new(PSModTeraoverrideMoves._rototiller_onHitField_81, true)},
	"saltcure": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModTeraoverrideMoves._saltcure_onStart_82, true), "onResidualOrder": 13, "onResidual": JSFunction.new(PSModTeraoverrideMoves._saltcure_onResidual_83, true), "onEnd": JSFunction.new(PSModTeraoverrideMoves._saltcure_onEnd_84, true)}},
	"soak": {"inherit": true, "onHit": JSFunction.new(PSModTeraoverrideMoves._soak_onHit_85, true)},
	"stealthrock": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModTeraoverrideMoves._stealthrock_onSideStart_86, true), "onSwitchIn": JSFunction.new(PSModTeraoverrideMoves._stealthrock_onSwitchIn_87, true)}},
	"stoneaxe": {"inherit": true, "onAfterHit": JSFunction.new(PSModTeraoverrideMoves._stoneaxe_onAfterHit_88, true), "onAfterSubDamage": JSFunction.new(PSModTeraoverrideMoves._stoneaxe_onAfterSubDamage_89, true)},
	"terrainpulse": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._terrainpulse_onModifyType_90, true)},
	"toxicspikes": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModTeraoverrideMoves._toxicspikes_onSideStart_91, true), "onSideRestart": JSFunction.new(PSModTeraoverrideMoves._toxicspikes_onSideRestart_92, true), "onSwitchIn": JSFunction.new(PSModTeraoverrideMoves._toxicspikes_onSwitchIn_93, true)}},
	"trickortreat": {"inherit": true, "onHit": JSFunction.new(PSModTeraoverrideMoves._trickortreat_onHit_94, true)},
	"waterpledge": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideMoves._waterpledge_onModifyMove_95, true)},
	"watersport": {"inherit": true, "condition": {"duration": 5, "onFieldStart": JSFunction.new(PSModTeraoverrideMoves._watersport_onFieldStart_96, true), "onBasePowerPriority": 1, "onBasePower": JSFunction.new(PSModTeraoverrideMoves._watersport_onBasePower_97, true), "onFieldResidualOrder": 27, "onFieldResidualSubOrder": 3, "onFieldEnd": JSFunction.new(PSModTeraoverrideMoves._watersport_onFieldEnd_98, true)}},
	"weatherball": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideMoves._weatherball_onModifyType_99, true)},
}

static func _aurawheel_onModifyType_1(battle, move = null, pokemon = null):
	JS.setp(move, "type", pokemon.teraType)

static func _burnup_onTryMove_2(battle, pokemon = null, target = null, move = null):
	if pokemon.hasType(pokemon.teraType):
		return null
	battle.add("-fail", pokemon, "move: Burn Up")
	battle.attrLastMove("[still]")
	return JS.NULL

static func _charge_onStart_3(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["Electromorphosis", "Wind Power"], JS.getp(effect, "name")))):
		battle.add("-start", pokemon, "Charge", JS.getp(battle.activeMove, "name"), ("[from] ability: " + JS.getp(effect, "name")))
	else:
		battle.add("-start", pokemon, "Charge")

static func _charge_onRestart_4(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["Electromorphosis", "Wind Power"], JS.getp(effect, "name")))):
		battle.add("-start", pokemon, "Charge", JS.getp(battle.activeMove, "name"), ("[from] ability: " + JS.getp(effect, "name")))
	else:
		battle.add("-start", pokemon, "Charge")

static func _charge_onBasePower_5(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("charge boost")
		return battle.chainModify(2)

static func _charge_onMoveAborted_6(battle, pokemon = null, target = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and ((not JS.seq(JS.getp(move, "id"), "tailwind"))))) and ((not JS.seq(JS.getp(move, "id"), "charge")))):
		pokemon.removeVolatile("charge")

static func _charge_onAfterMove_7(battle, pokemon = null, target = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and ((not JS.seq(JS.getp(move, "id"), "tailwind"))))) and ((not JS.seq(JS.getp(move, "id"), "charge")))):
		pokemon.removeVolatile("charge")

static func _charge_onEnd_8(battle, pokemon = null):
	battle.add("-end", pokemon, "Charge", "[silent]")

static func _curse_onModifyMove_9(battle, move = null, source = null, target = null):
	if not (source.hasType(source.teraType)):
		JS.setp(move, "target", "self")
	elif source.isAlly(target):
		JS.setp(move, "target", "randomNormal")

static func _curse_onTryHit_10(battle, target = null, source = null, move = null):
	if not (source.hasType(source.teraType)):
		JS.del(move, "volatileStatus")
		JS.del(move, "onHit")
		JS.setp(move, "self", {"boosts": {"spe": -1, "atk": 1, "def": 1}})
	elif ((JS.getp(move, "volatileStatus")) and (JS.truthy(JS.getp(target.volatiles, "curse")))):
		return false

static func _doubleshock_onTryMove_11(battle, pokemon = null, target = null, move = null):
	if pokemon.hasType(pokemon.teraType):
		return null
	battle.add("-fail", pokemon, "move: Double Shock")
	battle.attrLastMove("[still]")
	return JS.NULL

static func _dragoncheer_onStart_12(battle, target = null, source = null, effect = null):
	if JS.truthy(JS.getp(target.volatiles, "focusenergy")):
		return false
	if ((JS.truthy(effect)) and (JS.includes(["costar", "imposter", "psychup", "transform"], JS.getp(effect, "id")))):
		battle.add("-start", target, "move: Dragon Cheer", "[silent]")
	else:
		battle.add("-start", target, "move: Dragon Cheer")
	JS.setp(battle.effectState, "hasDragonType", target.hasType(source.teraType))

static func _dragoncheer_onModifyCritRatio_13(battle, critRatio = null, source = null):
	return (critRatio + ((2 if JS.truthy(JS.getp(battle.effectState, "hasDragonType")) else 1)))

static func _electricterrain_durationCallback_14(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _electricterrain_onSetStatus_15(battle, status = null, target = null, source = null, effect = null):
	if ((((JS.seq(JS.getp(status, "id"), "slp")) and (target.isGrounded()))) and (not (JS.truthy(target.isSemiInvulnerable())))):
		if ((JS.seq(JS.getp(effect, "id"), "yawn")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			battle.add("-activate", target, "move: Electric Terrain")
		return false

static func _electricterrain_onTryAddVolatile_16(battle, status = null, target = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.add("-activate", target, "move: Electric Terrain")
		return JS.NULL

static func _electricterrain_onBasePower_17(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("electric terrain boost")
		return battle.chainModify([5325, 4096])

static func _electricterrain_onFieldStart_18(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Electric Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Electric Terrain")

static func _electricterrain_onFieldEnd_19(battle):
	battle.add("-fieldend", "move: Electric Terrain")

static func _electrify_onStart_20(battle, target = null):
	battle.add("-singleturn", target, "move: Electrify")

static func _electrify_onModifyType_21(battle, move = null, pokemon = null, target = null):
	if (not JS.seq(JS.getp(move, "id"), "struggle")):
		battle.debug("Electrify making move type electric")
		JS.setp(move, "type", pokemon.teraType)

static func _firepledge_onModifyMove_22(battle, move = null, pokemon = null):
	if (JS.getp(move, "sourceEffect") == "waterpledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "self", {"sideCondition": "waterpledge"})
	if (JS.getp(move, "sourceEffect") == "grasspledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "sideCondition", "firepledge")

static func _firepledge_onSideStart_23(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "Fire Pledge")

static func _firepledge_onResidual_24(battle, pokemon = null):
	if not (pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))):
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon)

static func _firepledge_onSideEnd_25(battle, targetSide = null):
	battle.add("-sideend", targetSide, "Fire Pledge")

static func _flowershield_onHitField_26(battle, t = null, source = null, move = null):
	var targets = []
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((pokemon.hasType(source.teraType)) and (((not (JS.truthy(JS.getp(pokemon.volatiles, "maxguard")))) or (JS.truthy(battle.runEvent("TryHit", pokemon, source, move)))))):
			targets.append(pokemon)
	var success = false
	var _it3 = targets
	var _i4 = 0
	while _i4 < _it3.size():
		var target = _it3[_i4]
		_i4 += 1
		var _t5 = battle.boost({"def": 1}, target, source, move)
		success = (_t5 if JS.truthy(_t5) else success)
	return success

static func _flyingpress_onEffectiveness_27(battle, typeMod = null, target = null, type = null, move = null):
	if not (target):
		return null
	return (typeMod + battle.dex.getEffectiveness(JS.getp(target.side.foe.active, 0).teraType, type))

static func _foresight_onStart_28(battle, pokemon = null):
	battle.add("-start", pokemon, "Foresight")

static func _foresight_onNegateImmunity_29(battle, pokemon = null, type = null):
	if ((pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (JS.includes(["Normal", "Fighting"], type))):
		return false

static func _foresight_onModifyBoost_30(battle, boosts = null):
	if ((JS.truthy(JS.getp(boosts, "evasion"))) and ((JS.to_num(JS.getp(boosts, "evasion")) > 0))):
		JS.setp(boosts, "evasion", 0)

static func _forestscurse_onHit_31(battle, target = null, source = null):
	if target.hasType(source.teraType):
		return false
	if not (target.addType(source.teraType)):
		return false
	battle.add("-start", target, "typeadd", source.teraType, "[from] move: Forest's Curse")

static func _freezedry_onEffectiveness_32(battle, typeMod = null, target = null, type = null):
	if JS.seq(type, (null if JS.nullish(target) else JS.getp(target.side.foe.active, 0).teraType)):
		return 1

static func _gmaxcannonade_onSideStart_33(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "G-Max Cannonade")

static func _gmaxcannonade_onResidual_34(battle, target = null):
	if not (target.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))):
		battle.damage(JS.div(target.baseMaxhp, 6), target)

static func _gmaxcannonade_onSideEnd_35(battle, targetSide = null):
	battle.add("-sideend", targetSide, "G-Max Cannonade")

static func _gmaxsteelsurge_onSideStart_36(battle, side = null):
	battle.add("-sidestart", side, "move: G-Max Steelsurge")

static func _gmaxsteelsurge_onSwitchIn_37(battle, pokemon = null):
	if pokemon.hasItem("heavydutyboots"):
		return null
	var steelHazard = battle.dex.getActiveMove("Stealth Rock")
	JS.setp(steelHazard, "type", JS.getp(JS.getp(battle.effectState, "source"), "teraType"))
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(steelHazard), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

static func _gmaxvinelash_onSideStart_38(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "G-Max Vine Lash")

static func _gmaxvinelash_onResidual_39(battle, target = null):
	if not (target.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))):
		battle.damage(JS.div(target.baseMaxhp, 6), target)

static func _gmaxvinelash_onSideEnd_40(battle, targetSide = null):
	battle.add("-sideend", targetSide, "G-Max Vine Lash")

static func _gmaxvolcalith_onSideStart_41(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "G-Max Volcalith")

static func _gmaxvolcalith_onResidual_42(battle, target = null):
	if not (target.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))):
		battle.damage(JS.div(target.baseMaxhp, 6), target)

static func _gmaxvolcalith_onSideEnd_43(battle, targetSide = null):
	battle.add("-sideend", targetSide, "G-Max Volcalith")

static func _gmaxwildfire_onSideStart_44(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "G-Max Wildfire")

static func _gmaxwildfire_onResidual_45(battle, target = null):
	if not (target.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))):
		battle.damage(JS.div(target.baseMaxhp, 6), target)

static func _gmaxwildfire_onSideEnd_46(battle, targetSide = null):
	battle.add("-sideend", targetSide, "G-Max Wildfire")

static func _grasspledge_onModifyMove_47(battle, move = null, pokemon = null):
	if (JS.getp(move, "sourceEffect") == "waterpledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "sideCondition", "grasspledge")
	if (JS.getp(move, "sourceEffect") == "firepledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "sideCondition", "firepledge")

static func _grassyterrain_durationCallback_48(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _grassyterrain_onBasePower_49(battle, basePower = null, attacker = null, defender = null, move = null):
	var weakenedMoves = ["earthquake", "bulldoze", "magnitude"]
	if ((((JS.includes(weakenedMoves, JS.getp(move, "id"))) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("move weakened by grassy terrain")
		return battle.chainModify(0.5)
	if ((JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (attacker.isGrounded())):
		battle.debug("grassy terrain boost")
		return battle.chainModify([5325, 4096])

static func _grassyterrain_onFieldStart_50(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Grassy Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Grassy Terrain")

static func _grassyterrain_onResidual_51(battle, pokemon = null):
	if ((pokemon.isGrounded()) and (not (JS.truthy(pokemon.isSemiInvulnerable())))):
		battle.heal(JS.div(pokemon.baseMaxhp, 16), pokemon, pokemon)
	else:
		battle.debug("Pokemon semi-invuln or not grounded; Grassy Terrain skipped")

static func _grassyterrain_onFieldEnd_52(battle):
	battle.add("-fieldend", "move: Grassy Terrain")

static func _iondeluge_onFieldStart_53(battle, target = null, source = null, sourceEffect = null):
	battle.add("-fieldactivate", "move: Ion Deluge")
	battle.hint(("Normal-type moves become Electric-type after using " + JS.string(sourceEffect) + "."))

static func _iondeluge_onModifyType_54(battle, move = null, pokemon = null, target = null):
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		JS.setp(move, "type", "Electric")
		battle.debug((JS.getp(move, "name") + "'s type changed to Electric"))

static func _leechseed_onTryImmunity_55(battle, target = null, source = null):
	return (not target.hasType(source.teraType))

static func _magicpowder_onHit_56(battle, target = null, source = null):
	if ((JS.seq(JS.join(target.getTypes()), source.teraType)) or (not (target.setType(source.teraType)))):
		return false
	battle.add("-start", target, "typechange", source.teraType)

static func _miracleeye_onStart_57(battle, pokemon = null):
	battle.add("-start", pokemon, "Miracle Eye")

static func _miracleeye_onNegateImmunity_58(battle, pokemon = null, type = null):
	if ((pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and ((type == "Psychic"))):
		return false

static func _miracleeye_onModifyBoost_59(battle, boosts = null):
	if ((JS.truthy(JS.getp(boosts, "evasion"))) and ((JS.to_num(JS.getp(boosts, "evasion")) > 0))):
		JS.setp(boosts, "evasion", 0)

static func _mistyterrain_durationCallback_60(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _mistyterrain_onSetStatus_61(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if ((JS.truthy(effect)) and (((JS.getp((effect), "status")) or (JS.seq(JS.getp(effect, "id"), "yawn"))))):
		battle.add("-activate", target, "move: Misty Terrain")
	return false

static func _mistyterrain_onTryAddVolatile_62(battle, status = null, target = null, source = null, effect = null):
	if ((not (target.isGrounded())) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.seq(JS.getp(status, "id"), "confusion"):
		if (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))):
			battle.add("-activate", target, "move: Misty Terrain")
		return JS.NULL

static func _mistyterrain_onBasePower_63(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (defender.isGrounded()))) and (not (JS.truthy(defender.isSemiInvulnerable())))):
		battle.debug("misty terrain weaken")
		return battle.chainModify(0.5)

static func _mistyterrain_onFieldStart_64(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Misty Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Misty Terrain")

static func _mistyterrain_onFieldEnd_65(battle):
	battle.add("-fieldend", "Misty Terrain")

static func _mudsport_onFieldStart_66(battle, field = null, source = null):
	battle.add("-fieldstart", "move: Mud Sport", ("[of] " + JS.string(source)))

static func _mudsport_onBasePower_67(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.debug("mud sport weaken")
		return battle.chainModify([1352, 4096])

static func _mudsport_onFieldEnd_68(battle):
	battle.add("-fieldend", "move: Mud Sport")

static func _naturalgift_onModifyType_69(battle, move = null, pokemon = null):
	if pokemon.ignoringItem():
		return null
	var item = pokemon.getItem()
	if not (JS.truthy(JS.getp(item, "naturalGift"))):
		return null
	JS.setp(move, "type", pokemon.teraType)

static func _powder_onStart_70(battle, target = null):
	battle.add("-singleturn", target, "Powder")

static func _powder_onTryMove_71(battle, pokemon = null, target = null, move = null):
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.add("-activate", pokemon, "move: Powder")
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.round_(JS.div(pokemon.maxhp, 4)), 1]))
		battle.attrLastMove("[still]")
		return false

static func _psychicterrain_durationCallback_72(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("terrainextender")):
		return 8
	return 5

static func _psychicterrain_onTryHit_73(battle, target = null, source = null, effect = null):
	if ((JS.truthy(effect)) and ((((JS.to_num(JS.getp(effect, "priority")) <= 0.1)) or ((JS.getp(effect, "target") == "self"))))):
		return null
	if ((JS.truthy(target.isSemiInvulnerable())) or (target.isAlly(source))):
		return null
	if not (target.isGrounded()):
		var baseMove = battle.dex.moves.get_(JS.getp(effect, "id"))
		if (JS.to_num(JS.getp(baseMove, "priority")) > 0):
			battle.hint("Psychic Terrain doesn't affect airborne Pokémon.")
		return null
	battle.add("-activate", target, "move: Psychic Terrain")
	return JS.NULL

static func _psychicterrain_onBasePower_74(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (attacker.isGrounded()))) and (not (JS.truthy(attacker.isSemiInvulnerable())))):
		battle.debug("psychic terrain boost")
		return battle.chainModify([5325, 4096])

static func _psychicterrain_onFieldStart_75(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		battle.add("-fieldstart", "move: Psychic Terrain", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-fieldstart", "move: Psychic Terrain")

static func _psychicterrain_onFieldEnd_76(battle):
	battle.add("-fieldend", "move: Psychic Terrain")

static func _tarshot_onStart_77(battle, pokemon = null):
	if pokemon.terastallized:
		return false
	battle.add("-start", pokemon, "Tar Shot")

static func _tarshot_onEffectiveness_78(battle, typeMod = null, target = null, type = null, move = null):
	if ((not (target)) or ((not JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType"))))):
		return null
	if (not JS.seq(type, JS.getp(target.getTypes(), 0))):
		return null
	return (typeMod + 1)

static func _roost_onStart_79(battle, target = null):
	if target.terastallized:
		if target.hasType(target.teraType):
			battle.add("-hint", "If a Terastallized Pokemon uses Roost, it remains Flying-type.")
		return false
	battle.add("-singleturn", target, "move: Roost")

static func _roost_onType_80(battle, types = null, pokemon = null):
	JS.setp(battle.effectState, "typeWas", types)
	var _f1 = func(type = null):
		return (not JS.seq(type, pokemon.teraType))
	return JS.filter(types, _f1)

static func _rototiller_onHitField_81(battle, target = null, source = null):
	var targets = []
	var anyAirborne = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (pokemon.runImmunity("Ground")):
			battle.add("-immune", pokemon)
			anyAirborne = true
			continue
		if pokemon.hasType(source.teraType):
			targets.append(pokemon)
	if ((not (JS.truthy(targets.size()))) and (not (anyAirborne))):
		return false
	var _it3 = targets
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		battle.boost({"atk": 1, "spa": 1}, pokemon_2, source)

static func _saltcure_onStart_82(battle, pokemon = null):
	battle.add("-start", pokemon, "Salt Cure")

static func _saltcure_onResidual_83(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, ((4 if pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType")) else 8))))

static func _saltcure_onEnd_84(battle, pokemon = null):
	battle.add("-end", pokemon, "Salt Cure")

static func _soak_onHit_85(battle, target = null, source = null):
	if ((JS.seq(JS.join(target.getTypes()), source.teraType)) or (not (target.setType(source.teraType)))):
		battle.add("-fail", target)
		return JS.NULL
	battle.add("-start", target, "typechange", source.teraType)

static func _stealthrock_onSideStart_86(battle, side = null):
	battle.add("-sidestart", side, "move: Stealth Rock")

static func _stealthrock_onSwitchIn_87(battle, pokemon = null):
	if pokemon.hasItem("heavydutyboots"):
		return null
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(JS.getp(JS.getp(battle.effectState, "source"), "teraType")), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

static func _stoneaxe_onAfterHit_88(battle, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stealthrock", source)

static func _stoneaxe_onAfterSubDamage_89(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.getp(move, "hasSheerForce"))) and (JS.truthy(source.hp))):
		var _it1 = source.side.foeSidesWithConditions()
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			side.addSideCondition("stealthrock", source)

static func _terrainpulse_onModifyType_90(battle, move = null, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if JS.truthy(battle.field.terrain):
		JS.setp(move, "type", pokemon.teraType)

static func _toxicspikes_onSideStart_91(battle, side = null):
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", 1)

static func _toxicspikes_onSideRestart_92(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		return false
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _toxicspikes_onSwitchIn_93(battle, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((pokemon.hasType("Steel")) or (pokemon.hasItem("heavydutyboots"))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(pokemon.side.foe.active, 0))
	else:
		pokemon.trySetStatus("psn", JS.getp(pokemon.side.foe.active, 0))

static func _trickortreat_onHit_94(battle, target = null, source = null):
	if target.hasType(source.teraType):
		return false
	if not (target.addType(source.teraType)):
		return false
	battle.add("-start", target, "typeadd", source.teraType, "[from] move: Trick-or-Treat")
	if ((JS.seq(target.side.active.size(), 2)) and (JS.seq(target.position, 1))):
		var action = battle.queue.willMove(target)
		if JS.seq((null if JS.nullish(action) else JS.getp(JS.getp(action, "move"), "id")), "curse"):
			JS.setp(action, "targetLoc", -1)

static func _waterpledge_onModifyMove_95(battle, move = null, pokemon = null):
	if (JS.getp(move, "sourceEffect") == "grasspledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "sideCondition", "grasspledge")
	if (JS.getp(move, "sourceEffect") == "firepledge"):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "self", {"sideCondition": "waterpledge"})

static func _watersport_onFieldStart_96(battle, field = null, source = null):
	battle.add("-fieldstart", "move: Water Sport", ("[of] " + JS.string(source)))

static func _watersport_onBasePower_97(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.debug("water sport weaken")
		return battle.chainModify([1352, 4096])

static func _watersport_onFieldEnd_98(battle):
	battle.add("-fieldend", "move: Water Sport")

static func _weatherball_onModifyType_99(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "type", pokemon.teraType)
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea"):
		JS.setp(move, "type", pokemon.teraType)
	elif JS.seq(_sw1, "sandstorm"):
		JS.setp(move, "type", pokemon.teraType)
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "type", pokemon.teraType)

