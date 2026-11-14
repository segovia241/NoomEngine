class_name PSModGen3Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3/conditions.ts.

static var Conditions: Dictionary = {
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen3Conditions._slp_onStart_1, true), "onSwitchOut": JSFunction.new(PSModGen3Conditions._slp_onSwitchOut_2, true), "onBeforeMovePriority": 10, "onBeforeMove": JSFunction.new(PSModGen3Conditions._slp_onBeforeMove_3, true)},
	"frz": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen3Conditions._frz_onDamagingHit_4, true)},
	"sandstorm": {"inherit": true, "onModifySpD": null},
}

static func _slp_onStart_1(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "time", battle.random(2, 6))
	JS.setp(battle.effectState, "skippedTime", 0)
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onSwitchOut_2(battle, target = null):
	JS.setp(battle.effectState, "time", JS.add(JS.getp(battle.effectState, "time"), JS.getp(battle.effectState, "skippedTime")))
	JS.setp(battle.effectState, "skippedTime", 0)

static func _slp_onBeforeMove_3(battle, pokemon = null, target = null, move = null):
	if pokemon.hasAbility("earlybird"):
		JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		JS.setp(battle.effectState, "skippedTime", JS.to_num(JS.getp(battle.effectState, "skippedTime")) + 1)
		return null
	JS.setp(battle.effectState, "skippedTime", 0)
	return false

static func _frz_onDamagingHit_4(battle, damage = null, target = null, source = null, move = null):
	if (((JS.getp(battle.dex.moves.get_(JS.getp(move, "id")), "type") == "Fire")) and ((not (JS.getp(move, "category") == "Status")))):
		target.cureStatus()

