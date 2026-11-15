class_name PSModChampionsAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/champions/abilities.ts.

static var Abilities: Dictionary = {
	"angershell": {"inherit": true, "onDamage": JSFunction.new(PSModChampionsAbilities._angershell_onDamage_1, true)},
	"auraguard": {"inherit": true, "isNonstandard": JS.NULL},
	"berserk": {"inherit": true, "onDamage": JSFunction.new(PSModChampionsAbilities._berserk_onDamage_2, true)},
	"dragonize": {"inherit": true, "isNonstandard": JS.NULL},
	"eelevate": {"inherit": true, "isNonstandard": JS.NULL},
	"emergencyexit": {"inherit": true, "onEmergencyExit": JSFunction.new(PSModChampionsAbilities._emergencyexit_onEmergencyExit_3, true)},
	"firemane": {"inherit": true, "isNonstandard": JS.NULL},
	"healer": {"inherit": true, "onResidual": JSFunction.new(PSModChampionsAbilities._healer_onResidual_4, true)},
	"megasol": {"inherit": true, "isNonstandard": JS.NULL},
	"naturalcure": {"inherit": true, "onCheckShow": null, "onSwitchOut": JSFunction.new(PSModChampionsAbilities._naturalcure_onSwitchOut_5, true)},
	"piercingdrill": {"inherit": true, "isNonstandard": JS.NULL},
	"regenerator": {"inherit": true, "onSwitchOut": JSFunction.new(PSModChampionsAbilities._regenerator_onSwitchOut_6, true)},
	"runaway": {"inherit": true, "onTrapPokemonPriority": -10, "onTrapPokemon": JSFunction.new(PSModChampionsAbilities._runaway_onTrapPokemon_7, true), "onMaybeTrapPokemonPriority": -10, "onMaybeTrapPokemon": JSFunction.new(PSModChampionsAbilities._runaway_onMaybeTrapPokemon_8, true)},
	"spicyspray": {"inherit": true, "isNonstandard": JS.NULL},
	"unseenfist": {"inherit": true, "onModifyMove": null, "onHitProtect": JSFunction.new(PSModChampionsAbilities._unseenfist_onHitProtect_9, true)},
	"wimpout": {"inherit": true, "onEmergencyExit": JSFunction.new(PSModChampionsAbilities._wimpout_onEmergencyExit_10, true)},
}

static func _angershell_onDamage_1(battle, damage = null, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "checkedAngerShell", (not (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "multihit")))))))

static func _berserk_onDamage_2(battle, damage = null, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "checkedBerserk", (not (((JS.getp(effect, "effectType") == "Move")) and (not (JS.truthy(JS.getp(effect, "multihit")))))))

static func _emergencyexit_onEmergencyExit_3(battle, originalHp = null, target = null):
	if ((((not (JS.truthy(target.hp))) or ((JS.to_num(target.hp) > JS.div(target.maxhp, 2))))) or ((originalHp <= JS.div(target.maxhp, 2)))):
		return null
	if ((((not (JS.truthy(battle.canSwitch(target.side)))) or (target.forceSwitchFlag))) or (JS.truthy(target.switchFlag))):
		return null
	target.switchFlag = true
	battle.add("-activate", target, "ability: Emergency Exit")

static func _healer_onResidual_4(battle, pokemon = null):
	var _it1 = pokemon.adjacentAllies()
	var _i2 = 0
	while _i2 < _it1.size():
		var allyActive = _it1[_i2]
		_i2 += 1
		if ((JS.truthy(allyActive.status)) and (battle.randomChance(1, 2))):
			battle.add("-activate", pokemon, "ability: Healer")
			allyActive.cureStatus()

static func _naturalcure_onSwitchOut_5(battle, pokemon = null):
	if ((not (JS.truthy(pokemon.status))) or (JS.seq(pokemon.status, "fnt"))):
		return null
	battle.add("-curestatus", pokemon, pokemon.status, "[from] ability: Natural Cure", "[silent]")
	pokemon.clearStatus()

static func _regenerator_onSwitchOut_6(battle, pokemon = null):
	if JS.truthy(pokemon.heal(JS.div(pokemon.baseMaxhp, 3))):
		battle.add("-heal", pokemon, pokemon.getHealth, "[from] ability: Regenerator", "[silent]")

static func _runaway_onTrapPokemon_7(battle, pokemon = null):
	pokemon.trapped = false

static func _runaway_onMaybeTrapPokemon_8(battle, pokemon = null):
	pokemon.maybeTrapped = false

static func _unseenfist_onHitProtect_9(battle, source = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		JS.setp(target.getMoveHitData(move), "bypassProtect", battle.effect)
		return false

static func _wimpout_onEmergencyExit_10(battle, originalHp = null, target = null):
	if ((((not (JS.truthy(target.hp))) or ((JS.to_num(target.hp) > JS.div(target.maxhp, 2))))) or ((originalHp <= JS.div(target.maxhp, 2)))):
		return null
	if ((((not (JS.truthy(battle.canSwitch(target.side)))) or (target.forceSwitchFlag))) or (JS.truthy(target.switchFlag))):
		return null
	target.switchFlag = true
	battle.add("-activate", target, "ability: Wimp Out")

