class_name PSModGen2stadium2Conditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2stadium2/conditions.ts.

static var Conditions: Dictionary = {
	"brn": {"name": "brn", "effectType": "Status", "onStart": JSFunction.new(PSModGen2stadium2Conditions._brn_onStart_1, true), "onAfterMoveSelfPriority": 3, "onAfterMoveSelf": JSFunction.new(PSModGen2stadium2Conditions._brn_onAfterMoveSelf_2, true), "onEntryHazard": JSFunction.new(PSModGen2stadium2Conditions._brn_onEntryHazard_3, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2stadium2Conditions._brn_onAfterSwitchInSelf_4, true)},
	"par": {"name": "par", "effectType": "Status", "onStart": JSFunction.new(PSModGen2stadium2Conditions._par_onStart_5, true), "onBeforeMovePriority": 2, "onBeforeMove": JSFunction.new(PSModGen2stadium2Conditions._par_onBeforeMove_6, true), "onEntryHazard": JSFunction.new(PSModGen2stadium2Conditions._par_onEntryHazard_7, true)},
	"slp": {"name": "slp", "effectType": "Status", "onStart": JSFunction.new(PSModGen2stadium2Conditions._slp_onStart_8, true), "onBeforeMovePriority": 10, "onBeforeMove": JSFunction.new(PSModGen2stadium2Conditions._slp_onBeforeMove_9, true)},
	"confusion": {"inherit": true, "onStart": JSFunction.new(PSModGen2stadium2Conditions._confusion_onStart_10, true), "onBeforeMove": JSFunction.new(PSModGen2stadium2Conditions._confusion_onBeforeMove_11, true)},
	"residualdmg": {"name": "residualdmg", "onStart": JSFunction.new(PSModGen2stadium2Conditions._residualdmg_onStart_12, true), "onAfterMoveSelfPriority": 100, "onAfterMoveSelf": JSFunction.new(PSModGen2stadium2Conditions._residualdmg_onAfterMoveSelf_13, true), "onAfterSwitchInSelf": JSFunction.new(PSModGen2stadium2Conditions._residualdmg_onAfterSwitchInSelf_14, true)},
}

static func _brn_onStart_1(battle, target = null):
	battle.add("-status", target, "brn")
	target.addVolatile("brnattackdrop")

static func _brn_onAfterMoveSelf_2(battle, pokemon = null):
	PSModGen2stadium2Conditions.residualdmg(battle, pokemon)

static func _brn_onEntryHazard_3(battle, pokemon = null):
	pokemon.addVolatile("brnattackdrop")

static func _brn_onAfterSwitchInSelf_4(battle, pokemon = null):
	PSModGen2stadium2Conditions.residualdmg(battle, pokemon)

static func _par_onStart_5(battle, target = null):
	battle.add("-status", target, "par")
	target.addVolatile("parspeeddrop")

static func _par_onBeforeMove_6(battle, pokemon = null):
	if battle.randomChance(1, 4):
		battle.add("cant", pokemon, "par")
		return false

static func _par_onEntryHazard_7(battle, pokemon = null):
	pokemon.addVolatile("parspeeddrop")

static func _slp_onStart_8(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "time", battle.random(2, 5))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

static func _slp_onBeforeMove_9(battle, pokemon = null, target = null, move = null):
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		return null
	return false

static func _confusion_onStart_10(battle, target = null, source = null, sourceEffect = null):
	if JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "id")), "lockedmove"):
		battle.add("-start", target, "confusion", "[silent]")
	else:
		battle.add("-start", target, "confusion")
	JS.setp(battle.effectState, "time", battle.random(2, 6))

static func _confusion_onBeforeMove_11(battle, pokemon = null, target = null, move = null):
	JS.setp(JS.getp(pokemon.volatiles, "confusion"), "time", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time")) - 1)
	if not (JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "confusion"), "time"))):
		pokemon.removeVolatile("confusion")
		return null
	battle.add("-activate", pokemon, "confusion")
	if battle.randomChance(1, 2):
		return null
	move = {"basePower": 40, "type": "???", "baseMoveType": JS.getp(move, "type"), "category": "Physical", "willCrit": false, "isConfusionSelfHit": true, "noDamageVariance": true, "flags": {}, "selfdestruct": JS.getp(move, "selfdestruct")}
	var damage = battle.actions.getDamage(pokemon, pokemon, move)
	if (not (JS.type_of(damage) == "number")):
		JS.throw_error(JS.error("Confusion damage not dealt", "Error"))
		return null
	battle.directDamage(damage)
	return false

static func _residualdmg_onStart_12(battle, target = null):
	JS.setp(JS.getp(target.volatiles, "residualdmg"), "counter", 0)

static func _residualdmg_onAfterMoveSelf_13(battle, pokemon = null):
	if JS.includes(["brn", "psn", "tox"], pokemon.status):
		JS.setp(JS.getp(pokemon.volatiles, "residualdmg"), "counter", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter")) + 1)

static func _residualdmg_onAfterSwitchInSelf_14(battle, pokemon = null):
	if JS.includes(["brn", "psn", "tox"], pokemon.status):
		JS.setp(JS.getp(pokemon.volatiles, "residualdmg"), "counter", JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter")) + 1)

static func residualdmg(battle = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "residualdmg")):
		var residualDmg = JS.call_fn(battle.clampIntRange, battle, [(JS.floor_(JS.div(pokemon.maxhp, 16)) * JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "residualdmg"), "counter"))), 1])
		battle.damage(residualDmg, pokemon)
		battle.hint("In Gen 2, Toxic's counter is retained through Baton Pass/Heal Bell and applies to PSN/BRN.", true)
	else:
		battle.damage(JS.call_fn(battle.clampIntRange, battle, [JS.floor_(JS.div(pokemon.maxhp, 8)), 1]), pokemon)

