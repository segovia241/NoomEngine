class_name PSModThecardgameItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/thecardgame/items.ts.

static var Items: Dictionary = {
	"buggem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._buggem_onSourceTryPrimaryHit_1, true)},
	"chartiberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._chartiberry_onSourceModifyDamage_2, true)},
	"cobaberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._cobaberry_onSourceModifyDamage_3, true)},
	"earthplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._earthplate_onBasePower_4, true)},
	"fairygem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._fairygem_onSourceTryPrimaryHit_5, true)},
	"flyinggem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._flyinggem_onSourceTryPrimaryHit_6, true)},
	"ghostgem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._ghostgem_onSourceTryPrimaryHit_7, true)},
	"griseouscore": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._griseouscore_onBasePower_8, true)},
	"griseousorb": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._griseousorb_onBasePower_9, true)},
	"groundgem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._groundgem_onSourceTryPrimaryHit_10, true)},
	"hardstone": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._hardstone_onBasePower_11, true)},
	"icegem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._icegem_onSourceTryPrimaryHit_12, true)},
	"icicleplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._icicleplate_onBasePower_13, true)},
	"insectplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._insectplate_onBasePower_14, true)},
	"ironball": {"inherit": true, "onEffectiveness": JSFunction.new(PSModThecardgameItems._ironball_onEffectiveness_15, true)},
	"kasibberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._kasibberry_onSourceModifyDamage_16, true)},
	"kebiaberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._kebiaberry_onSourceModifyDamage_17, true)},
	"nevermeltice": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._nevermeltice_onBasePower_18, true)},
	"pixieplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._pixieplate_onBasePower_19, true)},
	"poisonbarb": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._poisonbarb_onBasePower_20, true)},
	"poisongem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._poisongem_onSourceTryPrimaryHit_21, true)},
	"rockgem": {"inherit": true, "onSourceTryPrimaryHit": JSFunction.new(PSModThecardgameItems._rockgem_onSourceTryPrimaryHit_22, true)},
	"rockincense": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._rockincense_onBasePower_23, true)},
	"roseliberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._roseliberry_onSourceModifyDamage_24, true)},
	"sharpbeak": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._sharpbeak_onBasePower_25, true)},
	"shucaberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._shucaberry_onSourceModifyDamage_26, true)},
	"silverpowder": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._silverpowder_onBasePower_27, true)},
	"skyplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._skyplate_onBasePower_28, true)},
	"snowball": {"inherit": true, "onDamagingHit": JSFunction.new(PSModThecardgameItems._snowball_onDamagingHit_29, true)},
	"softsand": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._softsand_onBasePower_30, true)},
	"spelltag": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._spelltag_onBasePower_31, true)},
	"spookyplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._spookyplate_onBasePower_32, true)},
	"stoneplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._stoneplate_onBasePower_33, true)},
	"tangaberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._tangaberry_onSourceModifyDamage_34, true)},
	"toxicplate": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._toxicplate_onBasePower_35, true)},
	"yacheberry": {"inherit": true, "onSourceModifyDamage": JSFunction.new(PSModThecardgameItems._yacheberry_onSourceModifyDamage_36, true)},
	"vilevial": {"inherit": true, "onBasePower": JSFunction.new(PSModThecardgameItems._vilevial_onBasePower_37, true)},
}

static func _buggem_onSourceTryPrimaryHit_1(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Grass")) and (source.useItem())):
		source.addVolatile("gem")

static func _chartiberry_onSourceModifyDamage_2(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Fighting")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _cobaberry_onSourceModifyDamage_3(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Normal")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _earthplate_onBasePower_4(battle, basePower = null, user = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Fighting"):
		return battle.chainModify([4915, 4096])

static func _fairygem_onSourceTryPrimaryHit_5(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Psychic")) and (source.useItem())):
		source.addVolatile("gem")

static func _flyinggem_onSourceTryPrimaryHit_6(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Normal")) and (source.useItem())):
		source.addVolatile("gem")

static func _ghostgem_onSourceTryPrimaryHit_7(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Psychic")) and (source.useItem())):
		source.addVolatile("gem")

static func _griseouscore_onBasePower_8(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), 487)) and ((((JS.getp(move, "type") == "Psychic")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify([4915, 4096])

static func _griseousorb_onBasePower_9(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), 487)) and ((((JS.getp(move, "type") == "Psychic")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify([4915, 4096])

static func _groundgem_onSourceTryPrimaryHit_10(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Fighting")) and (source.useItem())):
		source.addVolatile("gem")

static func _hardstone_onBasePower_11(battle, basePower = null, user = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Fighting"):
		return battle.chainModify([4915, 4096])

static func _icegem_onSourceTryPrimaryHit_12(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Water")) and (source.useItem())):
		source.addVolatile("gem")

static func _icicleplate_onBasePower_13(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify([4915, 4096])

static func _insectplate_onBasePower_14(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Grass"):
		return battle.chainModify([4915, 4096])

static func _ironball_onEffectiveness_15(battle, typeMod = null, target = null, type = null, move = null):
	if not (target):
		return null
	if ((((JS.truthy(JS.getp(target.volatiles, "ingrain"))) or (JS.truthy(JS.getp(target.volatiles, "smackdown"))))) or (battle.field.getPseudoWeather("gravity"))):
		return null
	if (((JS.getp(move, "type") == "Fighting")) and (target.hasType("Normal"))):
		return 0

static func _kasibberry_onSourceModifyDamage_16(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Psychic")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _kebiaberry_onSourceModifyDamage_17(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Dark")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _nevermeltice_onBasePower_18(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		return battle.chainModify([4915, 4096])

static func _pixieplate_onBasePower_19(battle, basePower = null, user = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Psychic"):
		return battle.chainModify([4915, 4096])

static func _poisonbarb_onBasePower_20(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Dark"):
		return battle.chainModify([4915, 4096])

static func _poisongem_onSourceTryPrimaryHit_21(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Dark")) and (source.useItem())):
		source.addVolatile("gem")

static func _rockgem_onSourceTryPrimaryHit_22(battle, target = null, source = null, move = null):
	if ((JS.seq(target, source)) or ((JS.getp(move, "category") == "Status"))):
		return null
	if (((JS.getp(move, "type") == "Fighting")) and (source.useItem())):
		source.addVolatile("gem")

static func _rockincense_onBasePower_23(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fighting"):
		return battle.chainModify([4915, 4096])

static func _roseliberry_onSourceModifyDamage_24(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Psychic")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _sharpbeak_onBasePower_25(battle, basePower = null, user = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Normal"):
		return battle.chainModify([4915, 4096])

static func _shucaberry_onSourceModifyDamage_26(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Fighting")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _silverpowder_onBasePower_27(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Grass"):
		return battle.chainModify([4915, 4096])

static func _skyplate_onBasePower_28(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Normal"):
		return battle.chainModify([4915, 4096])

static func _snowball_onDamagingHit_29(battle, damage = null, target = null, source = null, move = null):
	if (JS.getp(move, "type") == "Water"):
		target.useItem()

static func _softsand_onBasePower_30(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fighting"):
		return battle.chainModify([4915, 4096])

static func _spelltag_onBasePower_31(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Psychic"):
		return battle.chainModify([4915, 4096])

static func _spookyplate_onBasePower_32(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Psychic"):
		return battle.chainModify([4915, 4096])

static func _stoneplate_onBasePower_33(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Fighting"):
		return battle.chainModify([4915, 4096])

static func _tangaberry_onSourceModifyDamage_34(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Grass")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _toxicplate_onBasePower_35(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Dark"):
		return battle.chainModify([4915, 4096])

static func _yacheberry_onSourceModifyDamage_36(battle, damage = null, source = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Water")) and ((JS.to_num(JS.getp(target.getMoveHitData(move), "typeMod")) > 0))):
		var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
		if hitSub:
			return null
		if target.eatItem():
			battle.debug("-50% reduction")
			battle.add("-enditem", target, battle.effect, "[weaken]")
			return battle.chainModify(0.5)

static func _vilevial_onBasePower_37(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), -66)) and (JS.includes(["Dark", "Normal"], JS.getp(move, "type")))):
		return battle.chainModify([4915, 4096])

