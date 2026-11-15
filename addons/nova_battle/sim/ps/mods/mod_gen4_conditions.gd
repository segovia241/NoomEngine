class_name PSModGen4Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 6},
	"par": {"inherit": true, "onModifySpe": JSFunction.new(PSModGen4Conditions._par_onModifySpe_1, true), "onBeforeMove": JSFunction.new(PSModGen4Conditions._par_onBeforeMove_2, true)},
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen4Conditions._slp_onStart_3, true), "onBeforeMovePriority": 10, "onBeforeMove": JSFunction.new(PSModGen4Conditions._slp_onBeforeMove_4, true)},
	"psn": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 6},
	"tox": {"inherit": true, "onResidualOrder": 10, "onResidualSubOrder": 6},
	"confusion": {"inherit": true, "onBeforeMove": JSFunction.new(PSModGen4Conditions._confusion_onBeforeMove_5, true)},
	"frz": {"inherit": true, "onBeforeMove": JSFunction.new(PSModGen4Conditions._frz_onBeforeMove_6, true)},
	"substitutebroken": {"noCopy": true},
	"trapped": {"inherit": true, "noCopy": false},
	"trapper": {"inherit": true, "noCopy": false},
	"partiallytrapped": {"inherit": true, "durationCallback": JSFunction.new(PSModGen4Conditions._partiallytrapped_durationCallback_7, true), "onResidualOrder": 10, "onResidualSubOrder": 9},
	"lockedmove": {"inherit": true, "onAfterMove": null},
	"choicelock": {"inherit": true, "onStart": JSFunction.new(PSModGen4Conditions._choicelock_onStart_8, true)},
	"mustrecharge": {"inherit": true, "onBeforeMove": JSFunction.new(PSModGen4Conditions._mustrecharge_onBeforeMove_9, true)},
	"futuremove": {"inherit": true, "onResidualOrder": 11},
	"stall": {"inherit": true, "counterMax": 8},
	"raindance": {"inherit": true, "onFieldResidualOrder": 8},
	"sunnyday": {"inherit": true, "onFieldResidualOrder": 8},
	"sandstorm": {"inherit": true, "onFieldResidualOrder": 8},
	"hail": {"inherit": true, "onFieldResidualOrder": 8},
	"arceus": {"name": "Arceus", "onBeforeSwitchIn": JSFunction.new(PSModGen4Conditions._arceus_onBeforeSwitchIn_10, true), "onSwitchIn": JSFunction.new(PSModGen4Conditions._arceus_onSwitchIn_11, true)},
}

static func _par_onModifySpe_1(battle, spe = null, pokemon = null):
	if not (pokemon.hasAbility("quickfeet")):
		return battle.chainModify(0.25)
	return spe

static func _par_onBeforeMove_2(battle, pokemon = null):
	if ((not (pokemon.hasAbility("magicguard"))) and (battle.randomChance(1, 4))):
		battle.add("cant", pokemon, "par")
		return false

static func _slp_onStart_3(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "time", battle.random(2, 6))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onBeforeMove_4(battle, pokemon = null, target = null, move = null):
	if pokemon.hasAbility("earlybird"):
		JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		return null
	return false

static func _confusion_onBeforeMove_5(battle, pokemon = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if battle.randomChance(1, 2):
		return null
	var damage = battle.actions.getDamage(pokemon, pokemon, 40)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	battle.damage(damage, pokemon, pokemon, {"id": "confused", "effectType": "Move", "type": "???"})
	return false

static func _frz_onBeforeMove_6(battle, pokemon = null, target = null, move = null):
	if battle.randomChance(1, 5):
		pokemon.cureStatus()
		return null
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost")):
		return null
	battle.add("cant", pokemon, "frz")
	return false

static func _partiallytrapped_durationCallback_7(battle, target = null, source = null):
	if source.hasItem("gripclaw"):
		return 6
	return battle.random(3, 7)

static func _choicelock_onStart_8(battle, pokemon = null):
	if not (JS.truthy(pokemon.lastMove)):
		return false
	JS.setp(battle.effectState, "move", JS.getp(pokemon.lastMove, "id"))

static func _mustrecharge_onBeforeMove_9(battle, pokemon = null):
	battle.add("cant", pokemon, "recharge")
	pokemon.removeVolatile("mustrecharge")
	return JS.NULL

static func _arceus_onBeforeSwitchIn_10(battle, pokemon = null):
	pokemon.setType("Normal")

static func _arceus_onSwitchIn_11(battle, pokemon = null):
	if JS.seq(pokemon.ability, "multitype"):
		var item = pokemon.getItem()
		var targetForme = ((("Arceus-" + JS.getp(item, "onPlate")) if (null if JS.nullish(item) else JS.getp(item, "onPlate")) else "Arceus"))
		if (not JS.seq(JS.getp(pokemon.species, "name"), targetForme)):
			pokemon.formeChange(targetForme)

