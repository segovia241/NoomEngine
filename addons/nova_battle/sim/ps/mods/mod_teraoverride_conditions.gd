class_name PSModTeraoverrideConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/teraoverride/conditions.ts.

static var Conditions: Dictionary = {
	"frz": {"inherit": true, "onBeforeMove": JSFunction.new(PSModTeraoverrideConditions._frz_onBeforeMove_1, true), "onDamagingHit": JSFunction.new(PSModTeraoverrideConditions._frz_onDamagingHit_2, true)},
	"futuremove": {"inherit": true, "onEnd": JSFunction.new(PSModTeraoverrideConditions._futuremove_onEnd_3, true)},
	"raindance": {"inherit": true, "onWeatherModifyDamage": JSFunction.new(PSModTeraoverrideConditions._raindance_onWeatherModifyDamage_4, true)},
	"sunnyday": {"inherit": true, "onWeatherModifyDamage": JSFunction.new(PSModTeraoverrideConditions._sunnyday_onWeatherModifyDamage_5, true)},
	"sandstorm": {"inherit": true, "onModifySpD": JSFunction.new(PSModTeraoverrideConditions._sandstorm_onModifySpD_6, true)},
	"snowscape": {"inherit": true, "onModifyDef": JSFunction.new(PSModTeraoverrideConditions._snowscape_onModifyDef_7, true)},
}

static func _frz_onBeforeMove_1(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "defrost"))) and (not (((JS.seq(JS.getp(move, "id"), "burnup")) and (not (pokemon.hasType(pokemon.teraType))))))):
		return null
	if battle.randomChance(1, 5):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "frz")
	return false

static func _frz_onDamagingHit_2(battle, damage = null, target = null, source = null, move = null):
	if ((((JS.seq(JS.getp(move, "type"), target.teraType)) and ((not (JS.getp(move, "category") == "Status"))))) and ((not JS.seq(JS.getp(move, "id"), "polarflare")))):
		target.cureStatus()

static func _futuremove_onEnd_3(battle, target = null):
	var data = battle.effectState
	var move = battle.dex.moves.get_(JS.getp(data, "move"))
	if ((target.fainted) or (JS.seq(target, JS.getp(data, "source")))):
		battle.hint((JS.getp(move, "name") + " did not hit because the target is " + (("fainted" if target.fainted else "the user")) + "."))
		return null
	battle.add("-end", target, ("move: " + JS.getp(move, "name")))
	target.removeVolatile("Protect")
	target.removeVolatile("Endure")
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["infiltrator"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "infiltrates", true)
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["normalize"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "type", (JS.getp(JS.getp(data, "source"), "teraType") if JS.truthy(JS.getp(JS.getp(data, "source"), "teraType")) else "Normal"))
	var hitMove = battle.dex.Move.new(JS.getp(data, "moveData"))
	battle.actions.trySpreadMoveHit([target], JS.getp(data, "source"), hitMove, true)
	if ((((JS.truthy(JS.getp(JS.getp(data, "source"), "isActive"))) and (JS.truthy(JS.call_method(JS.getp(data, "source"), "hasItem", ["lifeorb"]))))) and ((JS.to_num(battle.gen) >= 5))):
		battle.singleEvent("AfterMoveSecondarySelf", JS.call_method(JS.getp(data, "source"), "getItem", []), JS.getp(JS.getp(data, "source"), "itemState"), JS.getp(data, "source"), target, JS.call_method(JS.getp(data, "source"), "getItem", []))
	battle.activeMove = JS.NULL
	battle.checkWin()

static func _raindance_onWeatherModifyDamage_4(battle, damage = null, attacker = null, defender = null, move = null):
	if defender.hasItem("utilityumbrella"):
		return null
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.debug("rain water boost")
		return battle.chainModify(0.75)

static func _sunnyday_onWeatherModifyDamage_5(battle, damage = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "hydrosteam")) and (not (attacker.hasItem("utilityumbrella")))):
		battle.debug("Sunny Day Hydro Steam boost")
		return battle.chainModify(1.5)
	if defender.hasItem("utilityumbrella"):
		return null
	if JS.seq(JS.getp(move, "type"), JS.getp(JS.getp(battle.effectState, "source"), "teraType")):
		battle.debug("Sunny Day fire boost")
		return battle.chainModify(0.75)

static func _sandstorm_onModifySpD_6(battle, spd = null, pokemon = null):
	if ((pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (battle.field.isWeather("sandstorm"))):
		return battle.modify(spd, 1.5)

static func _snowscape_onModifyDef_7(battle, def = null, pokemon = null):
	if ((pokemon.hasType(JS.getp(JS.getp(battle.effectState, "source"), "teraType"))) and (battle.field.isWeather("snowscape"))):
		return battle.modify(def, 1.5)

