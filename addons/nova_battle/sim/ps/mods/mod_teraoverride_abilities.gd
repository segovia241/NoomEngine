class_name PSModTeraoverrideAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/teraoverride/abilities.ts.

static var Abilities: Dictionary = {
	"aerilate": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._aerilate_onModifyType_1, true)},
	"blaze": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._blaze_onModifyAtk_2, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._blaze_onModifySpA_3, true)},
	"darkaura": {"inherit": true, "onAnyBasePower": JSFunction.new(PSModTeraoverrideAbilities._darkaura_onAnyBasePower_4, true)},
	"dragonsmaw": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._dragonsmaw_onModifyAtk_5, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._dragonsmaw_onModifySpA_6, true)},
	"dryskin": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._dryskin_onTryHit_7, true), "onSourceBasePower": JSFunction.new(PSModTeraoverrideAbilities._dryskin_onSourceBasePower_8, true)},
	"eartheater": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._eartheater_onTryHit_9, true)},
	"fairyaura": {"inherit": true, "onAnyBasePower": JSFunction.new(PSModTeraoverrideAbilities._fairyaura_onAnyBasePower_10, true)},
	"flashfire": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._flashfire_onTryHit_11, true), "condition": {"noCopy": true, "onStart": JSFunction.new(PSModTeraoverrideAbilities._flashfire_onStart_12, true), "onModifyAtkPriority": 5, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._flashfire_onModifyAtk_13, true), "onModifySpAPriority": 5, "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._flashfire_onModifySpA_14, true), "onEnd": JSFunction.new(PSModTeraoverrideAbilities._flashfire_onEnd_15, true)}},
	"flowerveil": {"inherit": true, "onAllyTryBoost": JSFunction.new(PSModTeraoverrideAbilities._flowerveil_onAllyTryBoost_16, true), "onAllySetStatus": JSFunction.new(PSModTeraoverrideAbilities._flowerveil_onAllySetStatus_17, true), "onAllyTryAddVolatile": JSFunction.new(PSModTeraoverrideAbilities._flowerveil_onAllyTryAddVolatile_18, true)},
	"fluffy": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModTeraoverrideAbilities._fluffy_onSourceModifyDamage_19, true)},
	"galewings": {"inherit": true, "onModifyPriority": JSFunction.new(PSModTeraoverrideAbilities._galewings_onModifyPriority_20, true)},
	"galvanize": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._galvanize_onModifyType_21, true)},
	"heatproof": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._heatproof_onSourceModifyAtk_22, true), "onSourceModifySpA": JSFunction.new(PSModTeraoverrideAbilities._heatproof_onSourceModifySpA_23, true)},
	"justified": {"inherit": true, "onDamagingHit": JSFunction.new(PSModTeraoverrideAbilities._justified_onDamagingHit_24, true)},
	"lightningrod": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._lightningrod_onTryHit_25, true), "onAnyRedirectTarget": JSFunction.new(PSModTeraoverrideAbilities._lightningrod_onAnyRedirectTarget_26, true)},
	"liquidvoice": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._liquidvoice_onModifyType_27, true)},
	"magnetpull": {"inherit": true, "onFoeTrapPokemon": JSFunction.new(PSModTeraoverrideAbilities._magnetpull_onFoeTrapPokemon_28, true), "onFoeMaybeTrapPokemon": JSFunction.new(PSModTeraoverrideAbilities._magnetpull_onFoeMaybeTrapPokemon_29, true)},
	"mindseye": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideAbilities._mindseye_onModifyMove_30, true)},
	"motordrive": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._motordrive_onTryHit_31, true)},
	"normalize": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._normalize_onModifyType_32, true)},
	"overgrow": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._overgrow_onModifyAtk_33, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._overgrow_onModifySpA_34, true)},
	"pixilate": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._pixilate_onModifyType_35, true)},
	"purifyingsalt": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._purifyingsalt_onSourceModifyAtk_36, true), "onSourceModifySpA": JSFunction.new(PSModTeraoverrideAbilities._purifyingsalt_onSourceModifySpA_37, true)},
	"rattled": {"inherit": true, "onDamagingHit": JSFunction.new(PSModTeraoverrideAbilities._rattled_onDamagingHit_38, true)},
	"refrigerate": {"inherit": true, "onModifyType": JSFunction.new(PSModTeraoverrideAbilities._refrigerate_onModifyType_39, true)},
	"rockypayload": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._rockypayload_onModifyAtk_40, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._rockypayload_onModifySpA_41, true)},
	"sandforce": {"inherit": true, "onBasePower": JSFunction.new(PSModTeraoverrideAbilities._sandforce_onBasePower_42, true)},
	"sapsipper": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._sapsipper_onTryHit_43, true), "onAllyTryHitSide": JSFunction.new(PSModTeraoverrideAbilities._sapsipper_onAllyTryHitSide_44, true)},
	"scrappy": {"inherit": true, "onModifyMove": JSFunction.new(PSModTeraoverrideAbilities._scrappy_onModifyMove_45, true)},
	"steamengine": {"inherit": true, "onDamagingHit": JSFunction.new(PSModTeraoverrideAbilities._steamengine_onDamagingHit_46, true)},
	"steelworker": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._steelworker_onModifyAtk_47, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._steelworker_onModifySpA_48, true)},
	"steelyspirit": {"inherit": true, "onAllyBasePower": JSFunction.new(PSModTeraoverrideAbilities._steelyspirit_onAllyBasePower_49, true)},
	"stormdrain": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._stormdrain_onTryHit_50, true), "onAnyRedirectTarget": JSFunction.new(PSModTeraoverrideAbilities._stormdrain_onAnyRedirectTarget_51, true)},
	"swarm": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._swarm_onModifyAtk_52, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._swarm_onModifySpA_53, true)},
	"thermalexchange": {"inherit": true, "onDamagingHit": JSFunction.new(PSModTeraoverrideAbilities._thermalexchange_onDamagingHit_54, true)},
	"thickfat": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._thickfat_onSourceModifyAtk_55, true), "onSourceModifySpAPriority": 5, "onSourceModifySpA": JSFunction.new(PSModTeraoverrideAbilities._thickfat_onSourceModifySpA_56, true)},
	"torrent": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._torrent_onModifyAtk_57, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._torrent_onModifySpA_58, true)},
	"transistor": {"inherit": true, "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._transistor_onModifyAtk_59, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._transistor_onModifySpA_60, true)},
	"voltabsorb": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._voltabsorb_onTryHit_61, true)},
	"waterabsorb": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._waterabsorb_onTryHit_62, true)},
	"waterbubble": {"inherit": true, "onSourceModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._waterbubble_onSourceModifyAtk_63, true), "onSourceModifySpA": JSFunction.new(PSModTeraoverrideAbilities._waterbubble_onSourceModifySpA_64, true), "onModifyAtk": JSFunction.new(PSModTeraoverrideAbilities._waterbubble_onModifyAtk_65, true), "onModifySpA": JSFunction.new(PSModTeraoverrideAbilities._waterbubble_onModifySpA_66, true)},
	"watercompaction": {"inherit": true, "onDamagingHit": JSFunction.new(PSModTeraoverrideAbilities._watercompaction_onDamagingHit_67, true)},
	"wellbakedbody": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._wellbakedbody_onTryHit_68, true)},
	"mountaineer": {"inherit": true, "onTryHit": JSFunction.new(PSModTeraoverrideAbilities._mountaineer_onTryHit_69, true)},
}

static func _aerilate_onModifyType_1(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if ((((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _blaze_onModifyAtk_2(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Blaze boost")
		return battle.chainModify(1.5)

static func _blaze_onModifySpA_3(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Blaze boost")
		return battle.chainModify(1.5)

static func _darkaura_onAnyBasePower_4(battle, basePower = null, source = null, target = null, move = null):
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or ((not JS.seq(JS.getp(move, "type"), source.teraType)))):
		return null
	if not ((null if JS.nullish(JS.getp(move, "auraBooster")) else JS.getp(move, "auraBooster").hasAbility("Dark Aura"))):
		JS.setp(move, "auraBooster", JS.getp(battle.effectState, "target"))
	if (not JS.seq(JS.getp(move, "auraBooster"), JS.getp(battle.effectState, "target"))):
		return null
	return battle.chainModify([(3072 if JS.getp(move, "hasAuraBreak") else 5448), 4096])

static func _dragonsmaw_onModifyAtk_5(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Dragon's Maw boost")
		return battle.chainModify(1.5)

static func _dragonsmaw_onModifySpA_6(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Dragon's Maw boost")
		return battle.chainModify(1.5)

static func _dryskin_onTryHit_7(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Dry Skin")
		return JS.NULL

static func _dryskin_onSourceBasePower_8(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		return battle.chainModify(1.25)

static func _eartheater_onTryHit_9(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Earth Eater")
		return JS.NULL

static func _fairyaura_onAnyBasePower_10(battle, basePower = null, source = null, target = null, move = null):
	if ((((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status")))) or ((not JS.seq(JS.getp(move, "type"), source.teraType)))):
		return null
	if not ((null if JS.nullish(JS.getp(move, "auraBooster")) else JS.getp(move, "auraBooster").hasAbility("Fairy Aura"))):
		JS.setp(move, "auraBooster", JS.getp(battle.effectState, "target"))
	if (not JS.seq(JS.getp(move, "auraBooster"), JS.getp(battle.effectState, "target"))):
		return null
	return battle.chainModify([(3072 if JS.getp(move, "hasAuraBreak") else 5448), 4096])

static func _flashfire_onTryHit_11(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		JS.setp(move, "accuracy", true)
		if not (JS.truthy(target.addVolatile("flashfire"))):
			battle.add("-immune", target, "[from] ability: Flash Fire")
		return JS.NULL

static func _flashfire_onStart_12(battle, target = null):
	battle.add("-start", target, "ability: Flash Fire")

static func _flashfire_onModifyAtk_13(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and (attacker.hasAbility("flashfire"))):
		battle.debug("Flash Fire boost")
		return battle.chainModify(1.5)

static func _flashfire_onModifySpA_14(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and (attacker.hasAbility("flashfire"))):
		battle.debug("Flash Fire boost")
		return battle.chainModify(1.5)

static func _flashfire_onEnd_15(battle, target = null):
	battle.add("-end", target, "ability: Flash Fire", "[silent]")

static func _flowerveil_onAllyTryBoost_16(battle, boost = null, target = null, source = null, effect = null):
	if ((((source) and (JS.seq(target, source)))) or (not (target.hasType(JS.getp(JS.getp(battle.effectState, "target"), "teraType"))))):
		return null
	var showMsg = false
	var i = null
	for _k1 in JS.keys(boost):
		i = _k1
		if (JS.to_num(JS.getp(boost, i)) < 0):
			JS.del(boost, i)
			showMsg = true
	if ((showMsg) and (not (JS.truthy(JS.getp((effect), "secondaries"))))):
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))

static func _flowerveil_onAllySetStatus_17(battle, status = null, target = null, source = null, effect = null):
	if ((((((((target.hasType(JS.getp(JS.getp(battle.effectState, "target"), "teraType"))) and (source))) and ((not JS.seq(target, source))))) and (JS.truthy(effect)))) and ((not JS.seq(JS.getp(effect, "id"), "yawn")))):
		battle.debug("interrupting setStatus with Flower Veil")
		if (((JS.getp(effect, "name") == "Synchronize")) or ((((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "secondaries"))))))):
			var effectHolder = JS.getp(battle.effectState, "target")
			battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

static func _flowerveil_onAllyTryAddVolatile_18(battle, status = null, target = null, source = null):
	if ((target.hasType(JS.getp(JS.getp(battle.effectState, "target"), "teraType"))) and (JS.seq(JS.getp(status, "id"), "yawn"))):
		battle.debug("Flower Veil blocking yawn")
		var effectHolder = JS.getp(battle.effectState, "target")
		battle.add("-block", target, "ability: Flower Veil", ("[of] " + JS.string(effectHolder)))
		return JS.NULL

static func _fluffy_onSourceModifyDamage_19(battle, damage = null, source = null, target = null, move = null):
	var mod = 1
	if JS.seq(JS.getp(move, "type"), target.teraType):
		mod = mod * 2
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		mod = JS.div(mod, 2)
	return battle.chainModify(mod)

static func _galewings_onModifyPriority_20(battle, priority = null, pokemon = null, target = null, move = null):
	if ((JS.seq((null if JS.nullish(move) else JS.getp(move, "type")), pokemon.teraType)) and (JS.seq(pokemon.hp, pokemon.maxhp))):
		return (priority + 1)

static func _galvanize_onModifyType_21(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if ((((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _heatproof_onSourceModifyAtk_22(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Heatproof Atk weaken")
		return battle.chainModify(0.5)

static func _heatproof_onSourceModifySpA_23(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Heatproof SpA weaken")
		return battle.chainModify(0.5)

static func _justified_onDamagingHit_24(battle, damage = null, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "type"), target.teraType):
		battle.boost({"atk": 1})

static func _lightningrod_onTryHit_25(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Lightning Rod")
		return JS.NULL

static func _lightningrod_onAnyRedirectTarget_26(battle, target = null, source = null, source2 = null, move = null):
	if (((not JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "target"), "teraType")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "pledgecombo")))):
		return null
	var redirectTarget = ("normal" if JS.includes(["randomNormal", "adjacentFoe"], JS.getp(move, "target")) else JS.getp(move, "target"))
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, redirectTarget):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		if (not JS.seq(JS.getp(battle.effectState, "target"), target)):
			battle.add("-activate", JS.getp(battle.effectState, "target"), "ability: Lightning Rod")
		return JS.getp(battle.effectState, "target")

static func _liquidvoice_onModifyType_27(battle, move = null, pokemon = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "sound"))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "dynamax"))))):
		JS.setp(move, "type", pokemon.teraType)

static func _magnetpull_onFoeTrapPokemon_28(battle, pokemon = null):
	if ((pokemon.hasType(JS.getp(JS.getp(battle.effectState, "target"), "teraType"))) and (pokemon.isAdjacent(JS.getp(battle.effectState, "target")))):
		pokemon.tryTrap(true)

static func _magnetpull_onFoeMaybeTrapPokemon_29(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if ((not (pokemon.knownType)) or (pokemon.hasType(source.teraType))):
		pokemon.maybeTrapped = true

static func _mindseye_onModifyMove_30(battle, move = null, pokemon = null):
	JS.setp(move, "ignoreEvasion", true)
	if not (JS.truthy(JS.getp(move, "ignoreImmunity"))):
		JS.setp(move, "ignoreImmunity", {})
	if (not JS.seq(JS.getp(move, "ignoreImmunity"), true)):
		JS.setp(JS.getp(move, "ignoreImmunity"), pokemon.teraType, true)

static func _motordrive_onTryHit_31(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.boost({"spe": 1}))):
			battle.add("-immune", target, "[from] ability: Motor Drive")
		return JS.NULL

static func _normalize_onModifyType_32(battle, move = null, pokemon = null):
	var noModifyType = ["hiddenpower", "judgment", "multiattack", "naturalgift", "revelationdance", "struggle", "technoblast", "terrainpulse", "weatherball"]
	if ((((not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _overgrow_onModifyAtk_33(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Overgrow boost")
		return battle.chainModify(1.5)

static func _overgrow_onModifySpA_34(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Overgrow boost")
		return battle.chainModify(1.5)

static func _pixilate_onModifyType_35(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if ((((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _purifyingsalt_onSourceModifyAtk_36(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

static func _purifyingsalt_onSourceModifySpA_37(battle, spa = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

static func _rattled_onDamagingHit_38(battle, damage = null, target = null, source = null, move = null):
	if JS.includes([target.teraType], JS.getp(move, "type")):
		battle.boost({"spe": 1})

static func _refrigerate_onModifyType_39(battle, move = null, pokemon = null):
	var noModifyType = ["judgment", "multiattack", "naturalgift", "revelationdance", "technoblast", "terrainpulse", "weatherball"]
	if ((((((JS.seq(JS.getp(move, "type"), pokemon.teraType)) and (((not (JS.includes(noModifyType, JS.getp(move, "id")))) or ((null if JS.nullish(battle.activeMove) else JS.getp(battle.activeMove, "isMax"))))))) and (not (((JS.getp(move, "isZ")) and ((not (JS.getp(move, "category") == "Status")))))))) and (not ((((JS.getp(move, "name") == "Tera Blast")) and (pokemon.terastallized))))):
		JS.setp(move, "type", pokemon.teraType)
		JS.setp(move, "typeChangerBoosted", battle.effect)

static func _rockypayload_onModifyAtk_40(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Rocky Payload boost")
		return battle.chainModify(1.5)

static func _rockypayload_onModifySpA_41(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Rocky Payload boost")
		return battle.chainModify(1.5)

static func _sandforce_onBasePower_42(battle, basePower = null, attacker = null, defender = null, move = null):
	if battle.field.isWeather("sandstorm"):
		if JS.seq(JS.getp(move, "type"), attacker.teraType):
			battle.debug("Sand Force boost")
			return battle.chainModify([5325, 4096])

static func _sapsipper_onTryHit_43(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.boost({"atk": 1}))):
			battle.add("-immune", target, "[from] ability: Sap Sipper")
		return JS.NULL

static func _sapsipper_onAllyTryHitSide_44(battle, target = null, source = null, move = null):
	if ((JS.seq(source, JS.getp(battle.effectState, "target"))) or (not (target.isAlly(source)))):
		return null
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "target"), "teraType")):
		battle.boost({"atk": 1}, JS.getp(battle.effectState, "target"))

static func _scrappy_onModifyMove_45(battle, move = null, pokemon = null):
	if not (JS.truthy(JS.getp(move, "ignoreImmunity"))):
		JS.setp(move, "ignoreImmunity", {})
	if (not JS.seq(JS.getp(move, "ignoreImmunity"), true)):
		JS.setp(JS.getp(move, "ignoreImmunity"), pokemon.teraType, true)

static func _steamengine_onDamagingHit_46(battle, damage = null, target = null, source = null, move = null):
	if JS.includes([target.teraType], JS.getp(move, "type")):
		battle.boost({"spe": 6})

static func _steelworker_onModifyAtk_47(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Steelworker boost")
		return battle.chainModify(1.5)

static func _steelworker_onModifySpA_48(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Steelworker boost")
		return battle.chainModify(1.5)

static func _steelyspirit_onAllyBasePower_49(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "target"), "teraType")):
		battle.debug("Steely Spirit boost")
		return battle.chainModify(1.5)

static func _stormdrain_onTryHit_50(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.boost({"spa": 1}))):
			battle.add("-immune", target, "[from] ability: Storm Drain")
		return JS.NULL

static func _stormdrain_onAnyRedirectTarget_51(battle, target = null, source = null, source2 = null, move = null):
	if (((not JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "target"), "teraType")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "pledgecombo")))):
		return null
	var redirectTarget = ("normal" if JS.includes(["randomNormal", "adjacentFoe"], JS.getp(move, "target")) else JS.getp(move, "target"))
	if battle.validTarget(JS.getp(battle.effectState, "target"), source, redirectTarget):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		if (not JS.seq(JS.getp(battle.effectState, "target"), target)):
			battle.add("-activate", JS.getp(battle.effectState, "target"), "ability: Storm Drain")
		return JS.getp(battle.effectState, "target")

static func _swarm_onModifyAtk_52(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Swarm boost")
		return battle.chainModify(1.5)

static func _swarm_onModifySpA_53(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Swarm boost")
		return battle.chainModify(1.5)

static func _thermalexchange_onDamagingHit_54(battle, damage = null, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "type"), target.teraType):
		battle.boost({"atk": 1})

static func _thickfat_onSourceModifyAtk_55(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

static func _thickfat_onSourceModifySpA_56(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

static func _torrent_onModifyAtk_57(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Torrent boost")
		return battle.chainModify(1.5)

static func _torrent_onModifySpA_58(battle, atk = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), attacker.teraType)) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Torrent boost")
		return battle.chainModify(1.5)

static func _transistor_onModifyAtk_59(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Transistor boost")
		return battle.chainModify([5325, 4096])

static func _transistor_onModifySpA_60(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		battle.debug("Transistor boost")
		return battle.chainModify([5325, 4096])

static func _voltabsorb_onTryHit_61(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Volt Absorb")
		return JS.NULL

static func _waterabsorb_onTryHit_62(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Water Absorb")
		return JS.NULL

static func _waterbubble_onSourceModifyAtk_63(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		return battle.chainModify(0.5)

static func _waterbubble_onSourceModifySpA_64(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), defender.teraType):
		return battle.chainModify(0.5)

static func _waterbubble_onModifyAtk_65(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		return battle.chainModify(2)

static func _waterbubble_onModifySpA_66(battle, atk = null, attacker = null, defender = null, move = null):
	if JS.seq(JS.getp(move, "type"), attacker.teraType):
		return battle.chainModify(2)

static func _watercompaction_onDamagingHit_67(battle, damage = null, target = null, source = null, move = null):
	if JS.seq(JS.getp(move, "type"), target.teraType):
		battle.boost({"def": 2})

static func _wellbakedbody_onTryHit_68(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.seq(JS.getp(move, "type"), target.teraType))):
		if not (JS.truthy(battle.boost({"def": 2}))):
			battle.add("-immune", target, "[from] ability: Well-Baked Body")
		return JS.NULL

static func _mountaineer_onTryHit_69(battle, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "type"), target.teraType)) and (not (JS.truthy(target.activeTurns)))):
		battle.add("-immune", target, "[from] ability: Mountaineer")
		return JS.NULL

