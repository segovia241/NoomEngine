class_name PSModGen9dlc1Abilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9dlc1/abilities.ts.

static var Abilities: Dictionary = {
	"commander": {"inherit": true, "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1}},
	"gulpmissile": {"inherit": true, "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "cantsuppress": 1, "notransform": 1}},
	"protosynthesis": {"inherit": true, "onWeatherChange": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onWeatherChange_1, true), "condition": {"inherit": true, "onModifyAtk": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onModifyAtk_2, true), "onModifyDef": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onModifyDef_3, true), "onModifySpA": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onModifySpA_4, true), "onModifySpD": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onModifySpD_5, true), "onModifySpe": JSFunction.new(PSModGen9dlc1Abilities._protosynthesis_onModifySpe_6, true)}, "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1, "cantsuppress": 1}},
	"quarkdrive": {"inherit": true, "condition": {"inherit": true, "onModifyAtk": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onModifyAtk_7, true), "onModifyDef": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onModifyDef_8, true), "onModifySpA": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onModifySpA_9, true), "onModifySpD": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onModifySpD_10, true), "onModifySpe": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onModifySpe_11, true), "onEnd": JSFunction.new(PSModGen9dlc1Abilities._quarkdrive_onEnd_12, true)}, "flags": {"failroleplay": 1, "noreceiver": 1, "noentrain": 1, "notrace": 1, "failskillswap": 1, "notransform": 1, "cantsuppress": 1}},
}

static func _protosynthesis_onWeatherChange_1(battle, pokemon = null):
	if battle.field.isWeather("sunnyday"):
		pokemon.addVolatile("protosynthesis")
	elif ((not (JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "protosynthesis")) else JS.getp(JS.getp(pokemon.volatiles, "protosynthesis"), "fromBooster"))))) and ((not JS.seq(battle.field.weather, "sunnyday")))):
		pokemon.removeVolatile("protosynthesis")

static func _protosynthesis_onModifyAtk_2(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "atk")):
		return null
	battle.debug("Protosynthesis atk boost")
	return battle.chainModify([5325, 4096])

static func _protosynthesis_onModifyDef_3(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "def")):
		return null
	battle.debug("Protosynthesis def boost")
	return battle.chainModify([5325, 4096])

static func _protosynthesis_onModifySpA_4(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spa")):
		return null
	battle.debug("Protosynthesis spa boost")
	return battle.chainModify([5325, 4096])

static func _protosynthesis_onModifySpD_5(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spd")):
		return null
	battle.debug("Protosynthesis spd boost")
	return battle.chainModify([5325, 4096])

static func _protosynthesis_onModifySpe_6(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spe")):
		return null
	battle.debug("Protosynthesis spe boost")
	return battle.chainModify(1.5)

static func _quarkdrive_onModifyAtk_7(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "atk")):
		return null
	battle.debug("Quark Drive atk boost")
	return battle.chainModify([5325, 4096])

static func _quarkdrive_onModifyDef_8(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "def")):
		return null
	battle.debug("Quark Drive def boost")
	return battle.chainModify([5325, 4096])

static func _quarkdrive_onModifySpA_9(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spa")):
		return null
	battle.debug("Quark Drive spa boost")
	return battle.chainModify([5325, 4096])

static func _quarkdrive_onModifySpD_10(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spd")):
		return null
	battle.debug("Quark Drive spd boost")
	return battle.chainModify([5325, 4096])

static func _quarkdrive_onModifySpe_11(battle):
	if (not JS.seq(JS.getp(battle.effectState, "bestStat"), "spe")):
		return null
	battle.debug("Quark Drive spe boost")
	return battle.chainModify(1.5)

static func _quarkdrive_onEnd_12(battle, pokemon = null):
	battle.add("-end", pokemon, "Quark Drive")

