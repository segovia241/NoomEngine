class_name PSModSharedpowerAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharedpower/abilities.ts.

static var Abilities: Dictionary = {
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModSharedpowerAbilities._neutralizinggas_onSwitchIn_1, true), "onEnd": JSFunction.new(PSModSharedpowerAbilities._neutralizinggas_onEnd_2, true)},
	"trace": {"inherit": true, "onUpdate": JSFunction.new(PSModSharedpowerAbilities._trace_onUpdate_3, true)},
}

static func _neutralizinggas_onSwitchIn_1(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.truthy((null if JS.nullish(JS.getp(target.m, "abils")) else JS.getp(JS.getp(target.m, "abils"), "length"))):
			var _it3 = JS.iter(JS.getp(target.m, "abils"))
			var _i4 = 0
			while _i4 < _it3.size():
				var key = _it3[_i4]
				_i4 += 1
				if JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(JS.call_method(key, "slice", [8])), "flags"), "cantsuppress")):
					continue
				target.removeVolatile(key)

static func _neutralizinggas_onEnd_2(battle, source = null):
	battle.add("-end", source, "ability: Neutralizing Gas")
	if JS.truthy(JS.getp(JS.getp(source, "abilityState"), "ending")):
		return null
	JS.setp(JS.getp(source, "abilityState"), "ending", true)
	var sortedActive = battle.getAllActive()
	battle.speedSort(sortedActive)
	var _it1 = sortedActive
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (not JS.seq(pokemon, source)):
			battle.singleEvent("Start", pokemon.getAbility(), pokemon.abilityState, pokemon)
		if JS.truthy((null if JS.nullish(JS.getp(pokemon.m, "abils")) else JS.getp(JS.getp(pokemon.m, "abils"), "length"))):
			var _it3 = JS.iter(JS.getp(pokemon.m, "abils"))
			var _i4 = 0
			while _i4 < _it3.size():
				var innate = _it3[_i4]
				_i4 += 1
				if JS.truthy(JS.getp(pokemon.volatiles, innate)):
					continue
				pokemon.addVolatile(innate, pokemon)

static func _trace_onUpdate_3(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "seek"))):
		return null
	var isAbility = JS.seq(pokemon.ability, "trace")
	var _f1 = func(target = null):
		return ((not (JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "notrace")))) and ((not JS.seq(target.ability, "noability"))))
	var possibleTargets = JS.filter(pokemon.adjacentFoes(), _f1)
	if not (JS.truthy(possibleTargets.size())):
		return null
	var target_2 = battle.sample(possibleTargets)
	var ability = target_2.getAbility()
	if isAbility:
		if JS.truthy(pokemon.setAbility(ability)):
			battle.add("-ability", pokemon, ability, "[from] ability: Trace", ("[of] " + JS.string(target_2)))
	else:
		pokemon.removeVolatile("ability:trace")
		pokemon.addVolatile(("ability:" + JS.string(JS.getp(ability, "id"))), pokemon)
		battle.add("-ability", pokemon, ability, "[from] ability: Trace", ("[of] " + JS.string(target_2)))

