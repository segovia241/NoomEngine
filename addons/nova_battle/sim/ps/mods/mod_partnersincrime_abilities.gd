class_name PSModPartnersincrimeAbilities
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/partnersincrime/abilities.ts.

static var Abilities: Dictionary = {
	"neutralizinggas": {"inherit": true, "onSwitchIn": JSFunction.new(PSModPartnersincrimeAbilities._neutralizinggas_onSwitchIn_1, true), "onEnd": JSFunction.new(PSModPartnersincrimeAbilities._neutralizinggas_onEnd_2, true)},
	"trace": {"inherit": true, "onUpdate": JSFunction.new(PSModPartnersincrimeAbilities._trace_onUpdate_3, true)},
}

static func _neutralizinggas_onSwitchIn_1(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if target.hasItem("Ability Shield"):
			battle.add("-block", target, "item: Ability Shield")
			continue
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.getp(target.m, "innate"):
			if not (JS.truthy(JS.getp(JS.getp(battle.dex.abilities.get_(JS.str_slice(JS.getp(target.m, "innate"), 8)), "flags"), "cantsuppress"))):
				target.removeVolatile(JS.getp(target.m, "innate"))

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
		if JS.getp(pokemon.m, "innate"):
			if not (JS.truthy(JS.getp(pokemon.volatiles, JS.getp(pokemon.m, "innate")))):
				pokemon.addVolatile(JS.getp(pokemon.m, "innate"), pokemon)
		if (not JS.seq(pokemon, source)):
			battle.singleEvent("Start", pokemon.getAbility(), pokemon.abilityState, pokemon)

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
	battle.add("-ability", pokemon, ability, "[from] ability: Trace", ("[of] " + JS.string(target_2)))
	if isAbility:
		pokemon.setAbility(ability)
	else:
		pokemon.removeVolatile("ability:trace")
		pokemon.addVolatile(("ability:" + JS.string(JS.getp(ability, "id"))), pokemon)

