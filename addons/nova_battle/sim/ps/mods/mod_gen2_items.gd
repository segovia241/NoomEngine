class_name PSModGen2Items
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2/items.ts.

static var Items: Dictionary = {
	"berryjuice": {"inherit": true, "onResidual": JSFunction.new(PSModGen2Items._berryjuice_onResidual_1, true), "isNonstandard": JS.NULL},
	"blackbelt": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._blackbelt_onModifyDamage_2, true)},
	"blackglasses": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._blackglasses_onModifyDamage_3, true)},
	"brightpowder": {"inherit": true, "onModifyAccuracy": JSFunction.new(PSModGen2Items._brightpowder_onModifyAccuracy_4, true)},
	"charcoal": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._charcoal_onModifyDamage_5, true)},
	"dragonfang": {"inherit": true, "onModifySpA": null},
	"dragonscale": {"inherit": true, "onModifyDamage": JSFunction.new(PSModGen2Items._dragonscale_onModifyDamage_6, true)},
	"fastball": {"inherit": true, "isNonstandard": JS.NULL},
	"focusband": {"inherit": true, "onDamage": JSFunction.new(PSModGen2Items._focusband_onDamage_7, true)},
	"hardstone": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._hardstone_onModifyDamage_8, true)},
	"heavyball": {"inherit": true, "isNonstandard": JS.NULL},
	"kingsrock": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen2Items._kingsrock_onModifyMove_9, true)},
	"leftovers": {"inherit": true, "onResidualOrder": 5, "onResidualSubOrder": 1},
	"levelball": {"inherit": true, "isNonstandard": JS.NULL},
	"lightball": {"inherit": true, "onModifySpA": null},
	"loveball": {"inherit": true, "isNonstandard": JS.NULL},
	"luckypunch": {"inherit": true, "onModifyCritRatioPriority": -1, "onModifyCritRatio": JSFunction.new(PSModGen2Items._luckypunch_onModifyCritRatio_10, true)},
	"lureball": {"inherit": true, "isNonstandard": JS.NULL},
	"magnet": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._magnet_onModifyDamage_11, true)},
	"metalcoat": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._metalcoat_onModifyDamage_12, true)},
	"metalpowder": {"inherit": true, "onModifyDef": null, "onModifySpD": null},
	"miracleseed": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._miracleseed_onModifyDamage_13, true)},
	"moonball": {"inherit": true, "isNonstandard": JS.NULL},
	"mysticwater": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._mysticwater_onModifyDamage_14, true)},
	"nevermeltice": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._nevermeltice_onModifyDamage_15, true)},
	"poisonbarb": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._poisonbarb_onModifyDamage_16, true)},
	"sharpbeak": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._sharpbeak_onModifyDamage_17, true)},
	"silverpowder": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._silverpowder_onModifyDamage_18, true)},
	"softsand": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._softsand_onModifyDamage_19, true)},
	"spelltag": {"inherit": true, "onModifyAtk": null, "onModifyDamage": JSFunction.new(PSModGen2Items._spelltag_onModifyDamage_20, true)},
	"sportball": {"inherit": true, "isNonstandard": JS.NULL},
	"stick": {"inherit": true, "onModifyCritRatioPriority": -1, "onModifyCritRatio": JSFunction.new(PSModGen2Items._stick_onModifyCritRatio_21, true)},
	"thickclub": {"inherit": true, "onModifyAtk": null},
	"twistedspoon": {"inherit": true, "onModifySpA": null, "onModifyDamage": JSFunction.new(PSModGen2Items._twistedspoon_onModifyDamage_22, true)},
	"berry": {"inherit": true, "isNonstandard": JS.NULL},
	"berserkgene": {"inherit": true, "isNonstandard": JS.NULL},
	"bitterberry": {"inherit": true, "isNonstandard": JS.NULL},
	"burntberry": {"inherit": true, "isNonstandard": JS.NULL},
	"goldberry": {"inherit": true, "isNonstandard": JS.NULL},
	"iceberry": {"inherit": true, "isNonstandard": JS.NULL},
	"mintberry": {"inherit": true, "isNonstandard": JS.NULL},
	"miracleberry": {"inherit": true, "isNonstandard": JS.NULL},
	"mysteryberry": {"inherit": true, "isNonstandard": JS.NULL},
	"pinkbow": {"inherit": true, "onBasePower": null, "onModifyDamage": JSFunction.new(PSModGen2Items._pinkbow_onModifyDamage_23, true), "isNonstandard": JS.NULL},
	"polkadotbow": {"inherit": true, "onBasePower": null, "onModifyDamage": JSFunction.new(PSModGen2Items._polkadotbow_onModifyDamage_24, true), "isNonstandard": JS.NULL},
	"przcureberry": {"inherit": true, "isNonstandard": JS.NULL},
	"psncureberry": {"inherit": true, "isNonstandard": JS.NULL},
}

static func _berryjuice_onResidual_1(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) < JS.div(pokemon.maxhp, 2)):
		if ((JS.truthy(battle.runEvent("TryHeal", pokemon, JS.NULL, battle.effect, 20))) and (pokemon.useItem())):
			battle.heal(20)

static func _blackbelt_onModifyDamage_2(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Fighting"):
		return (damage * 1.1)

static func _blackglasses_onModifyDamage_3(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Dark"):
		return (damage * 1.1)

static func _brightpowder_onModifyAccuracy_4(battle, accuracy = null):
	if (not (JS.type_of(accuracy) == "number")):
		return null
	battle.debug("brightpowder - decreasing accuracy")
	return (accuracy - 20)

static func _charcoal_onModifyDamage_5(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Fire"):
		return (damage * 1.1)

static func _dragonscale_onModifyDamage_6(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Dragon"):
		return (damage * 1.1)

static func _focusband_onDamage_7(battle, damage = null, target = null, source = null, effect = null):
	if ((((battle.randomChance(30, 256)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		battle.add("-activate", target, "item: Focus Band")
		return (target.hp - 1)

static func _hardstone_onModifyDamage_8(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Rock"):
		return (damage * 1.1)

static func _kingsrock_onModifyMove_9(battle, move = null):
	var affectedByKingsRock = ["absorb", "aeroblast", "barrage", "beatup", "bide", "bonerush", "bonemerang", "cometpunch", "counter", "crabhammer", "crosschop", "cut", "dig", "doublekick", "doubleslap", "doubleedge", "dragonrage", "drillpeck", "eggbomb", "explosion", "extremespeed", "falseswipe", "feintattack", "flail", "fly", "frustration", "furyattack", "furycutter", "furyswipes", "gigadrain", "hiddenpower", "highjumpkick", "hornattack", "hydropump", "jumpkick", "karatechop", "leechlife", "machpunch", "magnitude", "megadrain", "megakick", "megapunch", "megahorn", "mirrorcoat", "nightshade", "outrage", "payday", "peck", "petaldance", "pinmissile", "pound", "present", "pursuit", "psywave", "quickattack", "rage", "rapidspin", "razorleaf", "razorwind", "return", "reversal", "rockthrow", "rollout", "scratch", "seismictoss", "selfdestruct", "skullbash", "skyattack", "slam", "slash", "snore", "solarbeam", "sonicboom", "spikecannon", "strength", "struggle", "submission", "superfang", "surf", "swift", "tackle", "takedown", "thief", "thrash", "triplekick", "twineedle", "visegrip", "vinewhip", "vitalthrow", "watergun", "waterfall", "wingattack"]
	if JS.includes(affectedByKingsRock, JS.getp(move, "id")):
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		JS.getp(move, "secondaries").append({"chance": 12, "volatileStatus": "flinch", "kingsrock": true})

static func _luckypunch_onModifyCritRatio_10(battle, critRatio = null, user = null):
	if (JS.getp(user.species, "name") == "Chansey"):
		return 3

static func _magnet_onModifyDamage_11(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Electric"):
		return (damage * 1.1)

static func _metalcoat_onModifyDamage_12(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Steel"):
		return (damage * 1.1)

static func _miracleseed_onModifyDamage_13(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Grass"):
		return (damage * 1.1)

static func _mysticwater_onModifyDamage_14(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Water"):
		return (damage * 1.1)

static func _nevermeltice_onModifyDamage_15(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Ice"):
		return (damage * 1.1)

static func _poisonbarb_onModifyDamage_16(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Poison"):
		return (damage * 1.1)

static func _sharpbeak_onModifyDamage_17(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Flying"):
		return (damage * 1.1)

static func _silverpowder_onModifyDamage_18(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Bug"):
		return (damage * 1.1)

static func _softsand_onModifyDamage_19(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Ground"):
		return (damage * 1.1)

static func _spelltag_onModifyDamage_20(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Ghost"):
		return (damage * 1.1)

static func _stick_onModifyCritRatio_21(battle, critRatio = null, user = null):
	if JS.seq(JS.getp(user.species, "id"), "farfetchd"):
		return 3

static func _twistedspoon_onModifyDamage_22(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Psychic"):
		return (damage * 1.1)

static func _pinkbow_onModifyDamage_23(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Normal"):
		return (damage * 1.1)

static func _polkadotbow_onModifyDamage_24(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Normal"):
		return (damage * 1.1)

