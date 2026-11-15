class_name PSModPokemovesAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/pokemoves/abilities.ts.

static var Abilities: Dictionary = {
	"trace": {"inherit": true, "onUpdate": JSFunction.new(PSModPokemovesAbilities._trace_onUpdate_1, true)},
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModPokemovesAbilities._neutralizinggas_onSwitchIn_2, true), "onEnd": JSFunction.new(PSModPokemovesAbilities._neutralizinggas_onEnd_3, true)},
}

static func _trace_onUpdate_1(battle, pokemon = null):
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

static func _neutralizinggas_onSwitchIn_2(battle, pokemon = null):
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
		if ((JS.truthy(JS.getp(target.m, "pokemove"))) and (not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(JS.getp(JS.getp(JS.getp(target.m, "pokemove"), "abilities"), "0")), "flags"), "cantsuppress"))))):
			target.removeVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(target.m, "pokemove"), "abilities"), "0")]))))

static func _neutralizinggas_onEnd_3(battle, source = null):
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
		if ((JS.truthy(JS.getp(pokemon.m, "pokemove"))) and (not (JS.truthy(JS.getp(pokemon.volatiles, ("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(pokemon.m, "pokemove"), "abilities"), "0")])))))))):
			pokemon.addVolatile(("ability:" + JS.string(JS.call_fn(battle.toID, battle, [JS.getp(JS.getp(JS.getp(pokemon.m, "pokemove"), "abilities"), "0")]))), pokemon)

