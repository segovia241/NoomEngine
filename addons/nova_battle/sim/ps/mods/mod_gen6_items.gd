class_name PSModGen6Items
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen6/items.ts.

static var Items: Dictionary = {
	"aguavberry": {"inherit": true, "onUpdate": JSFunction.new(PSModGen6Items._aguavberry_onUpdate_1, true), "onEat": JSFunction.new(PSModGen6Items._aguavberry_onEat_2, true)},
	"belueberry": {"inherit": true, "isNonstandard": JS.NULL},
	"cornnberry": {"inherit": true, "isNonstandard": JS.NULL},
	"durinberry": {"inherit": true, "isNonstandard": JS.NULL},
	"fastball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"figyberry": {"inherit": true, "onUpdate": JSFunction.new(PSModGen6Items._figyberry_onUpdate_3, true), "onEat": JSFunction.new(PSModGen6Items._figyberry_onEat_4, true)},
	"heavyball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"iapapaberry": {"inherit": true, "onUpdate": JSFunction.new(PSModGen6Items._iapapaberry_onUpdate_5, true), "onEat": JSFunction.new(PSModGen6Items._iapapaberry_onEat_6, true)},
	"jabocaberry": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Items._jabocaberry_onDamagingHit_7, true)},
	"levelball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"lifeorb": {"inherit": true, "onAfterMoveSecondarySelf": JSFunction.new(PSModGen6Items._lifeorb_onAfterMoveSecondarySelf_8, true)},
	"loveball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"lureball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"machobrace": {"inherit": true, "isNonstandard": JS.NULL},
	"magoberry": {"inherit": true, "onUpdate": JSFunction.new(PSModGen6Items._magoberry_onUpdate_9, true), "onEat": JSFunction.new(PSModGen6Items._magoberry_onEat_10, true)},
	"magostberry": {"inherit": true, "isNonstandard": JS.NULL},
	"moonball": {"inherit": true, "isNonstandard": "Unobtainable"},
	"nanabberry": {"inherit": true, "isNonstandard": JS.NULL},
	"nomelberry": {"inherit": true, "isNonstandard": JS.NULL},
	"oldamber": {"inherit": true, "isNonstandard": JS.NULL},
	"pamtreberry": {"inherit": true, "isNonstandard": JS.NULL},
	"rabutaberry": {"inherit": true, "isNonstandard": JS.NULL},
	"razzberry": {"inherit": true, "isNonstandard": JS.NULL},
	"rockyhelmet": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Items._rockyhelmet_onDamagingHit_11, true)},
	"rowapberry": {"inherit": true, "onDamagingHit": JSFunction.new(PSModGen6Items._rowapberry_onDamagingHit_12, true)},
	"spelonberry": {"inherit": true, "isNonstandard": JS.NULL},
	"souldew": {"inherit": true, "onBasePower": null, "onModifySpAPriority": 1, "onModifySpA": JSFunction.new(PSModGen6Items._souldew_onModifySpA_13, true), "onModifySpDPriority": 2, "onModifySpD": JSFunction.new(PSModGen6Items._souldew_onModifySpD_14, true)},
	"watmelberry": {"inherit": true, "isNonstandard": JS.NULL},
	"wepearberry": {"inherit": true, "isNonstandard": JS.NULL},
	"wikiberry": {"inherit": true, "onUpdate": JSFunction.new(PSModGen6Items._wikiberry_onUpdate_15, true), "onEat": JSFunction.new(PSModGen6Items._wikiberry_onEat_16, true)},
}

static func _aguavberry_onUpdate_1(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _aguavberry_onEat_2(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 8))
	if JS.seq(JS.getp(pokemon.getNature(), "minus"), "spd"):
		pokemon.addVolatile("confusion")

static func _figyberry_onUpdate_3(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _figyberry_onEat_4(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 8))
	if JS.seq(JS.getp(pokemon.getNature(), "minus"), "atk"):
		pokemon.addVolatile("confusion")

static func _iapapaberry_onUpdate_5(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _iapapaberry_onEat_6(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 8))
	if JS.seq(JS.getp(pokemon.getNature(), "minus"), "def"):
		pokemon.addVolatile("confusion")

static func _jabocaberry_onDamagingHit_7(battle, damage = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Physical")) and (not (source.hasAbility("magicguard")))):
		if target.eatItem():
			battle.damage(JS.div(source.baseMaxhp, 8), source, target, JS.NULL, true)

static func _lifeorb_onAfterMoveSecondarySelf_8(battle, source = null, target = null, move = null):
	if ((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status"))))) and (not (JS.getp(move, "ohko")))):
		battle.damage(JS.div(source.baseMaxhp, 10), source, source, battle.dex.items.get_("lifeorb"))

static func _magoberry_onUpdate_9(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _magoberry_onEat_10(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 8))
	if JS.seq(JS.getp(pokemon.getNature(), "minus"), "spe"):
		pokemon.addVolatile("confusion")

static func _rockyhelmet_onDamagingHit_11(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "contact")):
		battle.damage(JS.div(source.baseMaxhp, 6), source, target, JS.NULL, true)

static func _rowapberry_onDamagingHit_12(battle, damage = null, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Special")) and (not (source.hasAbility("magicguard")))):
		if target.eatItem():
			battle.damage(JS.div(source.baseMaxhp, 8), source, target, JS.NULL, true)

static func _souldew_onModifySpA_13(battle, spa = null, pokemon = null):
	if ((JS.seq(JS.getp(pokemon.baseSpecies, "num"), 380)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 381))):
		return battle.chainModify(1.5)

static func _souldew_onModifySpD_14(battle, spd = null, pokemon = null):
	if ((JS.seq(JS.getp(pokemon.baseSpecies, "num"), 380)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 381))):
		return battle.chainModify(1.5)

static func _wikiberry_onUpdate_15(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _wikiberry_onEat_16(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 8))
	if JS.seq(JS.getp(pokemon.getNature(), "minus"), "spa"):
		pokemon.addVolatile("confusion")

