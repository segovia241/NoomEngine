class_name PSModChatbatsItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/chatbats/items.ts.

static var Items: Dictionary = {
	"bigroot": {"inherit": true, "onTryHealPriority": 1, "onTryHeal": JSFunction.new(PSModChatbatsItems._bigroot_onTryHeal_1, true), "shortDesc": "Holder gains 1.5x HP from draining, Aqua Ring, Ingrain, Leech Seed, Strength Sap."},
	"masquerainite": {"name": "Masquerainite", "spritenum": 1, "megaStone": {"Masquerain": "Masquerain-Mega"}, "itemUser": ["Masquerain"], "onTakeItem": JSFunction.new(PSModChatbatsItems._masquerainite_onTakeItem_2, true), "num": -1, "gen": 9, "desc": "If held by a Masquerain, this item allows it to Mega Evolve in battle."},
	"starfberry": {"name": "Starf Berry", "spritenum": 472, "isBerry": true, "naturalGift": {"basePower": 100, "type": "Psychic"}, "onUpdate": JSFunction.new(PSModChatbatsItems._starfberry_onUpdate_3, true), "onEat": JSFunction.new(PSModChatbatsItems._starfberry_onEat_4, true), "num": 207, "gen": 3},
	"typhlosionite": {"name": "Typhlosionite", "spritenum": 1, "megaStone": {"Typhlosion": "Typhlosion-Mega"}, "itemUser": ["Typhlosion"], "onTakeItem": JSFunction.new(PSModChatbatsItems._typhlosionite_onTakeItem_5, true), "num": -2, "gen": 9, "desc": "If held by a Typhlosion, this item allows it to Mega Evolve in battle."},
	"tartapple": {"name": "Tart Apple", "spritenum": 712, "isBerry": true, "fling": {"basePower": 30}, "onBasePowerPriority": 15, "onBasePower": JSFunction.new(PSModChatbatsItems._tartapple_onBasePower_6, true), "onUpdate": JSFunction.new(PSModChatbatsItems._tartapple_onUpdate_7, true), "onTryEatItem": JSFunction.new(PSModChatbatsItems._tartapple_onTryEatItem_8, true), "onEat": JSFunction.new(PSModChatbatsItems._tartapple_onEat_9, true), "itemUser": ["Flapple"], "num": 1117, "gen": 8, "desc": "Grass- and Ground-type moves have 1.2x power. Restores 1/4 max HP when at 1/2 max HP or less."},
	"thickclub": {"name": "Thick Club", "spritenum": 491, "fling": {"basePower": 130}, "onModifyAtkPriority": 1, "onModifyAtk": JSFunction.new(PSModChatbatsItems._thickclub_onModifyAtk_10, true), "itemUser": ["Marowak", "Marowak-Alola", "Marowak-Alola-Totem", "Cubone", "Mandibuzz", "Mew"], "num": 258, "gen": 2, "desc": "Doubles Attack."},
	"focusband": {"name": "Focus Band", "spritenum": 150, "fling": {"basePower": 10}, "onDamagePriority": -40, "onDamage": JSFunction.new(PSModChatbatsItems._focusband_onDamage_11, true), "num": 230, "gen": 2, "desc": "Chance to survive attack equal to percentage of remaining HP, minimum 10%."},
	"raticite": {"name": "Raticite", "spritenum": 1, "megaStone": {"Raticate": "Raticate-Mega"}, "itemUser": ["Raticate"], "onTakeItem": JSFunction.new(PSModChatbatsItems._raticite_onTakeItem_12, true), "num": -3, "gen": 9, "desc": "If held by a Raticate, this item allows it to Mega Evolve in battle."},
}

static func _bigroot_onTryHeal_1(battle, damage = null, target = null, source = null, effect = null):
	var heals = ["drain", "leechseed", "ingrain", "aquaring", "strengthsap"]
	if JS.includes(heals, JS.getp(effect, "id")):
		return battle.chainModify([6144, 4096])

static func _masquerainite_onTakeItem_2(battle, item = null, source = null):
	return (not (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "baseSpecies"))))

static func _starfberry_onUpdate_3(battle, pokemon = null):
	if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) or ((((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and (pokemon.hasAbility("gluttony")))) and (JS.truthy(JS.getp(pokemon.abilityState, "gluttony")))))):
		pokemon.eatItem()

static func _starfberry_onEat_4(battle, pokemon = null):
	var stats = []
	var stat = null
	for _k1 in JS.keys(pokemon.boosts):
		stat = _k1
		if (((((not (stat == "accuracy"))) and ((not (stat == "evasion"))))) and ((JS.to_num(JS.getp(pokemon.boosts, stat)) < 6))):
			stats.append(stat)
	if JS.truthy(stats.size()):
		var randomStat = battle.sample(stats)
		var boost = {}
		JS.setp(boost, randomStat, 2)
		battle.boost(boost)

static func _typhlosionite_onTakeItem_5(battle, item = null, source = null):
	return (not (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "baseSpecies"))))

static func _tartapple_onBasePower_6(battle, basePower = null, user = null, target = null, move = null):
	if ((((JS.truthy(move)) and (JS.seq(JS.getp(user.baseSpecies, "num"), 841)))) and ((((JS.getp(move, "type") == "Grass")) or ((JS.getp(move, "type") == "Ground"))))):
		return battle.chainModify([4915, 4096])

static func _tartapple_onUpdate_7(battle, pokemon = null):
	if (JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2)):
		pokemon.eatItem()

static func _tartapple_onTryEatItem_8(battle, item = null, pokemon = null):
	if not (JS.truthy(battle.runEvent("TryHeal", pokemon, JS.NULL, battle.effect, JS.div(pokemon.baseMaxhp, 4)))):
		return false

static func _tartapple_onEat_9(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 4))

static func _thickclub_onModifyAtk_10(battle, atk = null, pokemon = null):
	if (((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Mandibuzz")) or ((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Mew"))):
		return battle.chainModify(2)

static func _focusband_onDamage_11(battle, damage = null, target = null, source = null, effect = null):
	var chance = JS.max_(JS.floor_((100 - ((target.maxhp - target.hp)))), 10)
	if ((((battle.randomChance(chance, 100)) and ((damage >= JS.to_num(target.hp))))) and (((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"))):
		battle.add("-activate", target, "item: Focus Band")
		return (target.hp - 1)
	else:
		return damage

static func _raticite_onTakeItem_12(battle, item = null, source = null):
	return (not (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "baseSpecies"))))

