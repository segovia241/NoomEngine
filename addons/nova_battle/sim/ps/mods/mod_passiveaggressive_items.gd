class_name PSModPassiveaggressiveItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/passiveaggressive/items.ts.

static var Items: Dictionary = {
	"blacksludge": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveItems._blacksludge_onResidual_1, true)},
	"jabocaberry": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveItems._jabocaberry_onDamagingHit_2, true)},
	"lifeorb": {"inherit": true, "onAfterMoveSecondarySelf": JSFunction.new(PSModPassiveaggressiveItems._lifeorb_onAfterMoveSecondarySelf_3, true)},
	"rockyhelmet": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveItems._rockyhelmet_onDamagingHit_4, true)},
	"rowapberry": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveItems._rowapberry_onDamagingHit_5, true)},
	"stickybarb": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveItems._stickybarb_onResidual_6, true)},
}

static func _blacksludge_onResidual_1(battle, pokemon = null):
	if pokemon.hasType("Poison"):
		battle.heal(JS.div(pokemon.baseMaxhp, 16))
	else:
		var calc = PSModPassiveaggressiveItems.calculate(battle, pokemon, pokemon)
		if JS.truthy(calc):
			battle.damage(JS.div((calc * pokemon.baseMaxhp), 8))

static func _jabocaberry_onDamagingHit_2(battle, damage = null, target = null, source = null, move = null):
	if (((((((JS.getp(move, "category") == "Physical")) and (JS.truthy(source.hp)))) and (source.isActive))) and (not (source.hasAbility("magicguard")))):
		if target.eatItem():
			var calc = PSModPassiveaggressiveItems.calculate(battle, target, source)
			if JS.truthy(calc):
				battle.damage(JS.div((calc * source.baseMaxhp), ((4 if target.hasAbility("ripen") else 8))), source, target)

static func _lifeorb_onAfterMoveSecondarySelf_3(battle, source = null, target = null, move = null):
	if ((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status"))))) and (not (source.forceSwitchFlag))):
		var calc = PSModPassiveaggressiveItems.calculate(battle, source, source)
		if JS.truthy(calc):
			battle.damage(JS.div((calc * source.baseMaxhp), 10), source, source, battle.dex.items.get_("lifeorb"))

static func _rockyhelmet_onDamagingHit_4(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		var calc = PSModPassiveaggressiveItems.calculate(battle, target, source)
		if JS.truthy(calc):
			battle.damage(JS.div((calc * source.baseMaxhp), 6), source, target)

static func _rowapberry_onDamagingHit_5(battle, damage = null, target = null, source = null, move = null):
	if (((((((JS.getp(move, "category") == "Special")) and (JS.truthy(source.hp)))) and (source.isActive))) and (not (source.hasAbility("magicguard")))):
		if target.eatItem():
			var calc = PSModPassiveaggressiveItems.calculate(battle, target, source)
			if JS.truthy(calc):
				battle.damage(JS.div((calc * source.baseMaxhp), ((4 if target.hasAbility("ripen") else 8))), source, target)

static func _stickybarb_onResidual_6(battle, pokemon = null):
	var calc = PSModPassiveaggressiveItems.calculate(battle, pokemon, pokemon)
	if JS.truthy(calc):
		battle.damage(JS.div((calc * pokemon.baseMaxhp), 8))

static func calculate(battle = null, source = null, pokemon = null):
	var move = battle.dex.getActiveMove("tackle")
	JS.setp(move, "type", JS.getp(source.getTypes(), 0))
	var typeMod = JS.num(pow(2, JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(move), -6, 6])))
	if not (pokemon.runImmunity(move)):
		return 0
	return typeMod

