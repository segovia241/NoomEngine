class_name PSModSharedpowerScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharedpower/scripts.ts.

static var Scripts: Dictionary = {
	"field": {"suppressingWeather": JSFunction.new(PSModSharedpowerScripts._field_suppressingWeather_1, true)},
	"pokemon": {"hasAbility": JSFunction.new(PSModSharedpowerScripts._pokemon_hasAbility_2, true), "ignoringAbility": JSFunction.new(PSModSharedpowerScripts._pokemon_ignoringAbility_3, true)},
}

static func _field_suppressingWeather_1(this_):
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var _f3 = func(x = null):
			return x.begins_with("ability:")
		var innates = JS.filter(JS.keys(pokemon.volatiles), _f3)
		var _f4 = func(x_2 = null):
			return (JS.getp(this_.battle.dex.abilities.get_(JS.replace(x_2, "ability:", "")), "suppressWeather"))
		if ((((pokemon) and (not (pokemon.ignoringAbility())))) and (((JS.getp(pokemon.getAbility(), "suppressWeather")) or (JS.some(innates, _f4))))):
			return true
	return false

static func _pokemon_hasAbility_2(this_, ability = null):
	if this_.ignoringAbility():
		return false
	if (ability is Array):
		var _f1 = func(abil = null):
			return this_.hasAbility(abil)
		return JS.some(ability, _f1)
	var abilityid = JS.call_fn(this_.battle.toID, this_.battle, [ability])
	return ((JS.seq(this_.ability, abilityid)) or (not (not (JS.truthy(JS.getp(this_.volatiles, ("ability:" + JS.string(abilityid))))))))

static func _pokemon_ignoringAbility_3(this_):
	var neutralizinggas = false
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((((((JS.seq(pokemon.ability, ("neutralizinggas"))) or (JS.truthy((null if JS.nullish(JS.getp(pokemon.m, "abils")) else JS.call_method(JS.getp(pokemon.m, "abils"), "includes", ["ability:neutralizinggas"])))))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "gastroacid")))))) and (not (JS.truthy(JS.getp(pokemon.abilityState, "ending"))))):
			neutralizinggas = true
			break
	return (not not ((((((JS.to_num(this_.battle.gen) >= 5)) and (not (this_.isActive)))) or (((((JS.truthy(JS.getp(this_.volatiles, "gastroacid"))) or (((neutralizinggas) and ((((not JS.seq(this_.ability, ("neutralizinggas")))) or (JS.truthy((null if JS.nullish(JS.getp(this_.m, "abils")) else JS.call_method(JS.getp(this_.m, "abils"), "includes", ["ability:neutralizinggas"])))))))))) and (not (JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress")))))))))

