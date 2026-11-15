class_name PSModPassiveaggressiveMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/passiveaggressive/moves.ts.

static var Moves: Dictionary = {
	"stealthrock": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModPassiveaggressiveMoves._stealthrock_onSideStart_1, true), "onSwitchIn": JSFunction.new(PSModPassiveaggressiveMoves._stealthrock_onSwitchIn_2, true)}},
	"gmaxsteelsurge": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModPassiveaggressiveMoves._gmaxsteelsurge_onSideStart_3, true), "onSwitchIn": JSFunction.new(PSModPassiveaggressiveMoves._gmaxsteelsurge_onSwitchIn_4, true)}},
	"spikes": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModPassiveaggressiveMoves._spikes_onSideStart_5, true), "onSideRestart": JSFunction.new(PSModPassiveaggressiveMoves._spikes_onSideRestart_6, true), "onSwitchIn": JSFunction.new(PSModPassiveaggressiveMoves._spikes_onSwitchIn_7, true)}},
	"axekick": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._axekick_onMoveFail_8, true)},
	"curse": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPassiveaggressiveMoves._curse_onStart_9, true), "onResidualOrder": 12, "onResidual": JSFunction.new(PSModPassiveaggressiveMoves._curse_onResidual_10, true)}},
	"firepledge": {"inherit": true, "condition": {"duration": 4, "onSideStart": JSFunction.new(PSModPassiveaggressiveMoves._firepledge_onSideStart_11, true), "onResidualOrder": 5, "onResidualSubOrder": 1, "onResidual": JSFunction.new(PSModPassiveaggressiveMoves._firepledge_onResidual_12, true), "onSideResidualOrder": 26, "onSideResidualSubOrder": 8, "onSideEnd": JSFunction.new(PSModPassiveaggressiveMoves._firepledge_onSideEnd_13, true)}},
	"flameburst": {"inherit": true, "onHit": JSFunction.new(PSModPassiveaggressiveMoves._flameburst_onHit_14, true), "onAfterSubDamage": JSFunction.new(PSModPassiveaggressiveMoves._flameburst_onAfterSubDamage_15, true)},
	"highjumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._highjumpkick_onMoveFail_16, true)},
	"jumpkick": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._jumpkick_onMoveFail_17, true)},
	"leechseed": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModPassiveaggressiveMoves._leechseed_onStart_18, true), "onResidualOrder": 8, "onResidual": JSFunction.new(PSModPassiveaggressiveMoves._leechseed_onResidual_19, true)}},
	"mindblown": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._mindblown_onMoveFail_20, true)},
	"nightmare": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModPassiveaggressiveMoves._nightmare_onStart_21, true), "onResidualOrder": 11, "onResidual": JSFunction.new(PSModPassiveaggressiveMoves._nightmare_onResidual_22, true)}},
	"powder": {"inherit": true, "condition": {"duration": 1, "onStart": JSFunction.new(PSModPassiveaggressiveMoves._powder_onStart_23, true), "onTryMovePriority": -1, "onTryMove": JSFunction.new(PSModPassiveaggressiveMoves._powder_onTryMove_24, true)}},
	"saltcure": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModPassiveaggressiveMoves._saltcure_onStart_25, true), "onResidualOrder": 13, "onResidual": JSFunction.new(PSModPassiveaggressiveMoves._saltcure_onResidual_26, true), "onEnd": JSFunction.new(PSModPassiveaggressiveMoves._saltcure_onEnd_27, true)}},
	"spikyshield": {"inherit": true, "condition": {"duration": 1, "onStart": JSFunction.new(PSModPassiveaggressiveMoves._spikyshield_onStart_28, true), "onTryHitPriority": 3, "onTryHit": JSFunction.new(PSModPassiveaggressiveMoves._spikyshield_onTryHit_29, true), "onHit": JSFunction.new(PSModPassiveaggressiveMoves._spikyshield_onHit_30, true)}},
	"steelbeam": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._steelbeam_onMoveFail_31, true)},
	"supercellslam": {"inherit": true, "onMoveFail": JSFunction.new(PSModPassiveaggressiveMoves._supercellslam_onMoveFail_32, true)},
	"toxicspikes": {"inherit": true, "condition": {"onSideStart": JSFunction.new(PSModPassiveaggressiveMoves._toxicspikes_onSideStart_33, true), "onSideRestart": JSFunction.new(PSModPassiveaggressiveMoves._toxicspikes_onSideRestart_34, true), "onSwitchIn": JSFunction.new(PSModPassiveaggressiveMoves._toxicspikes_onSwitchIn_35, true)}},
}

static func _stealthrock_onSideStart_1(battle, side = null, source = null):
	battle.add("-sidestart", side, "move: Stealth Rock")

static func _stealthrock_onSwitchIn_2(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "stealthrock")
	if ((pokemon.hasItem("heavydutyboots")) or (not (JS.truthy(calc)))):
		return null
	battle.damage(JS.div((calc * pokemon.maxhp), 8))

static func _gmaxsteelsurge_onSideStart_3(battle, side = null, source = null):
	battle.add("-sidestart", side, "move: G-Max Steelsurge")

static func _gmaxsteelsurge_onSwitchIn_4(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "stealthrock")
	if ((pokemon.hasItem("heavydutyboots")) or (not (JS.truthy(calc)))):
		return null
	battle.damage(JS.div((calc * pokemon.maxhp), 8))

static func _spikes_onSideStart_5(battle, side = null, source = null):
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", 1)

static func _spikes_onSideRestart_6(battle, side = null, source = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	battle.add("-sidestart", side, "Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _spikes_onSwitchIn_7(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "spikes")
	if ((((not (JS.truthy(calc))) or (not (pokemon.isGrounded())))) or (pokemon.hasItem("heavydutyboots"))):
		return null
	var damageAmounts = [0, 3, 4, 6]
	battle.damage(JS.div(((calc * JS.to_num(JS.getp(damageAmounts, JS.getp(battle.effectState, "layers")))) * pokemon.maxhp), 24))

static func _axekick_onMoveFail_8(battle, target = null, source = null, move = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "axekick")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * source.baseMaxhp), 2), source, source, battle.dex.conditions.get_("High Jump Kick"))

static func _curse_onStart_9(battle, pokemon = null, source = null):
	battle.add("-start", pokemon, "Curse", ("[of] " + JS.string(source)))

static func _curse_onResidual_10(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "curse")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * pokemon.baseMaxhp), 4))

static func _firepledge_onSideStart_11(battle, targetSide = null, source = null):
	battle.add("-sidestart", targetSide, "Fire Pledge")

static func _firepledge_onResidual_12(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "firepledge")
	if ((not (pokemon.hasType("Fire"))) and (JS.truthy(calc))):
		battle.damage(JS.div((calc * pokemon.baseMaxhp), 8), pokemon)

static func _firepledge_onSideEnd_13(battle, targetSide = null):
	battle.add("-sideend", targetSide, "Fire Pledge")

static func _flameburst_onHit_14(battle, target = null, source = null, move = null):
	var _it1 = target.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		var calc = PSModPassiveaggressiveMoves.calculate(battle, source, ally, "flameburst")
		if JS.truthy(calc):
			battle.damage(JS.div((calc * ally.baseMaxhp), 16), ally, source, battle.dex.conditions.get_("Flame Burst"))

static func _flameburst_onAfterSubDamage_15(battle, damage = null, target = null, source = null, move = null):
	var _it1 = target.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		var calc = PSModPassiveaggressiveMoves.calculate(battle, source, ally, "flameburst")
		if JS.truthy(calc):
			battle.damage(JS.div((calc * ally.baseMaxhp), 16), ally, source, battle.dex.conditions.get_("Flame Burst"))

static func _highjumpkick_onMoveFail_16(battle, target = null, source = null, move = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "highjumpkick")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * source.baseMaxhp), 2), source, source, battle.dex.conditions.get_("High Jump Kick"))

static func _jumpkick_onMoveFail_17(battle, target = null, source = null, move = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "jumpkick")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * source.baseMaxhp), 2), source, source, battle.dex.conditions.get_("Jump Kick"))

static func _leechseed_onStart_18(battle, target = null, source = null):
	battle.add("-start", target, "move: Leech Seed")

static func _leechseed_onResidual_19(battle, pokemon = null):
	var target = battle.getAtSlot(JS.getp(JS.getp(pokemon.volatiles, "leechseed"), "sourceSlot"))
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.debug("Nothing to leech into")
		return null
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "leechseed")
	var damage = battle.damage(JS.div((calc * pokemon.baseMaxhp), 8), pokemon, target)
	if JS.truthy(damage):
		battle.heal(damage, target, pokemon)

static func _mindblown_onMoveFail_20(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(move, "multihit")):
		return null
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "mindblown")
	battle.damage(JS.round_(JS.div((calc * source.maxhp), 2)), source, source, battle.dex.conditions.get_("Mind Blown"))

static func _nightmare_onStart_21(battle, pokemon = null, source = null):
	if (((not JS.seq(pokemon.status, "slp"))) and (not (pokemon.hasAbility("comatose")))):
		return false
	battle.add("-start", pokemon, "Nightmare")
	JS.setp(battle.effectState, "source", source)

static func _nightmare_onResidual_22(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "nightmare")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * pokemon.baseMaxhp), 4))

static func _powder_onStart_23(battle, target = null, source = null):
	battle.add("-singleturn", target, "Powder")

static func _powder_onTryMove_24(battle, pokemon = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.add("-activate", pokemon, "move: Powder")
		var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "powder")
		if JS.truthy(calc):
			battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.round_(JS.div((calc * pokemon.maxhp), 4)), 1]))
		battle.attrLastMove("[still]")
		return false

static func _saltcure_onStart_25(battle, pokemon = null, source = null):
	battle.add("-start", pokemon, "Salt Cure")
	JS.setp(battle.effectState, "source", source)

static func _saltcure_onResidual_26(battle, pokemon = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, JS.getp(battle.effectState, "source"), pokemon, "saltcure")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * pokemon.baseMaxhp), ((4 if pokemon.hasType(["Water", "Steel"]) else 8))))

static func _saltcure_onEnd_27(battle, pokemon = null):
	battle.add("-end", pokemon, "Salt Cure")

static func _spikyshield_onStart_28(battle, target = null):
	battle.add("-singleturn", target, "move: Protect")

static func _spikyshield_onTryHit_29(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	var calc = PSModPassiveaggressiveMoves.calculate(battle, target, source, "spikyshield")
	if ((battle.checkMoveMakesContact(move, source, target)) and (JS.truthy(calc))):
		battle.damage(JS.div((calc * source.baseMaxhp), 8), source, target)
	return battle.NOT_FAIL

static func _spikyshield_onHit_30(battle, target = null, source = null, move = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, target, source, "spikyshield")
	if ((((JS.truthy(calc)) and (JS.getp(move, "isZOrMaxPowered")))) and (battle.checkMoveMakesContact(move, source, target))):
		battle.damage(JS.div((calc * source.baseMaxhp), 8), source, target)

static func _steelbeam_onMoveFail_31(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(move, "multihit")):
		return null
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "steelbeam")
	battle.damage(JS.round_(JS.div((calc * source.maxhp), 2)), source, source, battle.dex.conditions.get_("Mind Blown"))

static func _supercellslam_onMoveFail_32(battle, target = null, source = null, move = null):
	var calc = PSModPassiveaggressiveMoves.calculate(battle, source, source, "supercellslam")
	if JS.truthy(calc):
		battle.damage(JS.div((calc * source.baseMaxhp), 2), source, source, battle.dex.conditions.get_("Supercell Slam"))

static func _toxicspikes_onSideStart_33(battle, side = null):
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", 1)

static func _toxicspikes_onSideRestart_34(battle, side = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		return false
	battle.add("-sidestart", side, "move: Toxic Spikes")
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)

static func _toxicspikes_onSwitchIn_35(battle, pokemon = null):
	if not (pokemon.isGrounded()):
		return null
	if pokemon.hasType("Poison"):
		battle.add("-sideend", pokemon.side, "move: Toxic Spikes", ("[of] " + JS.string(pokemon)))
		pokemon.side.removeSideCondition("toxicspikes")
	elif ((pokemon.hasType("Steel")) or (pokemon.hasItem("heavydutyboots"))):
		pass
	elif (JS.to_num(JS.getp(battle.effectState, "layers")) >= 2):
		pokemon.trySetStatus("tox", JS.getp(battle.effectState, "source"))
	else:
		pokemon.trySetStatus("psn", JS.getp(battle.effectState, "source"))

static func calculate(battle = null, source = null, pokemon = null, moveid = null):
	if moveid == null:
		moveid = "tackle"
	var move = battle.dex.getActiveMove(moveid)
	JS.setp(move, "type", JS.getp(source.getTypes(), 0))
	var typeMod = JS.num(pow(2, JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(move), -6, 6])))
	if not (pokemon.runImmunity(move)):
		return 0
	return typeMod

