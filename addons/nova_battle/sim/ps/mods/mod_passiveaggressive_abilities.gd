class_name PSModPassiveaggressiveAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/passiveaggressive/abilities.ts.

static var Abilities: Dictionary = {
	"aftermath": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveAbilities._aftermath_onDamagingHit_1, true)},
	"baddreams": {"inherit": true, "onResidual": JSFunction.new(PSModPassiveaggressiveAbilities._baddreams_onResidual_2, true)},
	"gulpmissile": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveAbilities._gulpmissile_onDamagingHit_3, true)},
	"ironbarbs": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveAbilities._ironbarbs_onDamagingHit_4, true)},
	"roughskin": {"inherit": true, "onDamagingHit": JSFunction.new(PSModPassiveaggressiveAbilities._roughskin_onDamagingHit_5, true)},
}

static func _aftermath_onDamagingHit_1(battle, damage = null, target = null, source = null, move = null):
	if ((not (JS.truthy(target.hp))) and (battle.checkMoveMakesContact(move, source, target, true))):
		var calc = PSModPassiveaggressiveAbilities.calculate(battle, target, source)
		battle.damage(JS.div((calc * source.baseMaxhp), 4), source, target)

static func _baddreams_onResidual_2(battle, pokemon = null):
	if not (JS.truthy(pokemon.hp)):
		return null
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if ((JS.seq(target.status, "slp")) or (target.hasAbility("comatose"))):
			var calc = PSModPassiveaggressiveAbilities.calculate(battle, pokemon, target)
			battle.damage(JS.div((calc * target.baseMaxhp), 8), target, pokemon)

static func _gulpmissile_onDamagingHit_3(battle, damage = null, target = null, source = null, move = null):
	if ((((not (JS.truthy(source.hp))) or (not (source.isActive)))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	if JS.includes(["cramorantgulping", "cramorantgorging"], JS.getp(target.species, "id")):
		var calc = PSModPassiveaggressiveAbilities.calculate(battle, target, source)
		if JS.truthy(calc):
			battle.damage(JS.div((calc * source.baseMaxhp), 4), source, target)
		if JS.seq(JS.getp(target.species, "id"), "cramorantgulping"):
			battle.boost({"def": -1}, source, target, JS.NULL, true)
		else:
			source.trySetStatus("par", target, move)
		target.formeChange("cramorant", move)

static func _ironbarbs_onDamagingHit_4(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target, true):
		var calc = PSModPassiveaggressiveAbilities.calculate(battle, target, source)
		battle.damage(JS.div((calc * source.baseMaxhp), 8), source, target)

static func _roughskin_onDamagingHit_5(battle, damage = null, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target, true):
		var calc = PSModPassiveaggressiveAbilities.calculate(battle, target, source)
		battle.damage(JS.div((calc * source.baseMaxhp), 8), source, target)

static func calculate(battle = null, source = null, pokemon = null):
	var move = battle.dex.getActiveMove("tackle")
	JS.setp(move, "type", JS.getp(source.getTypes(), 0))
	var typeMod = JS.num(pow(2, JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(move), -6, 6])))
	if not (pokemon.runImmunity(move)):
		return 0
	return typeMod

