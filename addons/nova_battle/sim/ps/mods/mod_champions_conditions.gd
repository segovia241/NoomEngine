class_name PSModChampionsConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/champions/conditions.ts.

static var Conditions: Dictionary = {
	"par": {"inherit": true, "onBeforeMove": JSFunction.new(PSModChampionsConditions._par_onBeforeMove_1, true)},
	"slp": {"inherit": true, "onStart": JSFunction.new(PSModChampionsConditions._slp_onStart_2, true)},
	"frz": {"inherit": true, "onStart": JSFunction.new(PSModChampionsConditions._frz_onStart_3, true), "onBeforeMove": JSFunction.new(PSModChampionsConditions._frz_onBeforeMove_4, true)},
}

static func _par_onBeforeMove_1(battle, pokemon = null):
	if battle.randomChance(1, 8):
		battle.add("cant", pokemon, "par")
		return false

static func _slp_onStart_2(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "slp", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "startTime", battle.sample([2, 3, 3]))
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _frz_onStart_3(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "frz", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-status", target, "frz")
	if (((JS.getp(target.species, "name") == "Shaymin-Sky")) and ((JS.getp(target.baseSpecies, "baseSpecies") == "Shaymin"))):
		target.formeChange("Shaymin", battle.effect, true)
	JS.setp(battle.effectState, "startTime", 3)
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))

static func _frz_onBeforeMove_4(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost"))) and (not (((JS.seq(JS.getp(move, "id"), "burnup")) and (not (pokemon.hasType("Fire"))))))):
		return null
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (((JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0)) or (battle.randomChance(1, 4))):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "frz")
	return false

