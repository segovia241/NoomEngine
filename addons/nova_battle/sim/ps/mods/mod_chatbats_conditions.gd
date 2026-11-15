class_name PSModChatbatsConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/chatbats/conditions.ts.

static var Conditions: Dictionary = {
	"frostbite": {"name": "frostbite", "effectType": "Status", "onStart": JSFunction.new(PSModChatbatsConditions._frostbite_onStart_1, true), "onSwitchIn": JSFunction.new(PSModChatbatsConditions._frostbite_onSwitchIn_2, true), "onResidualOrder": 10, "onResidual": JSFunction.new(PSModChatbatsConditions._frostbite_onResidual_3, true), "onBasePower": JSFunction.new(PSModChatbatsConditions._frostbite_onBasePower_4, true)},
}

static func _frostbite_onStart_1(battle, target = null):
	battle.add("-start", target, "Frostbite", "[silent]")
	battle.add("-message", (JS.getp(target.species, "name") + " is inflicted with frostbite!"))

static func _frostbite_onSwitchIn_2(battle, pokemon = null):
	battle.add("-start", pokemon, "Frostbite", "[silent]")

static func _frostbite_onResidual_3(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, 16))

static func _frostbite_onBasePower_4(battle, basePower = null, source = null, target = null):
	return JS.div(basePower, 2)

