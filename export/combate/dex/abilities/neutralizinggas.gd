extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (neutralizinggas).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_in(battle, pokemon = null):
	battle.add("-ability", pokemon, "Neutralizing Gas")
	JS.setp(pokemon.abilityState, "ending", false)
	var strongWeathers = ["desolateland", "primordialsea", "deltastream"]
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if target.hasItem("Ability Shield"):
			battle.add("-block", target, "item: Ability Shield")
			continue
		if JS.truthy(JS.getp(target.volatiles, "commanding")):
			continue
		if target.illusion:
			battle.singleEvent("End", battle.dex.abilities.get_("Illusion"), target.abilityState, target, pokemon, "neutralizinggas")
		if JS.truthy(JS.getp(target.volatiles, "slowstart")):
			JS.del(target.volatiles, "slowstart")
			battle.add("-end", target, "Slow Start", "[silent]")
		if JS.includes(strongWeathers, JS.getp(target.getAbility(), "id")):
			battle.singleEvent("End", battle.dex.abilities.get_(JS.getp(target.getAbility(), "id")), target.abilityState, target, pokemon, "neutralizinggas")

func on_end(battle, source = null):
	if JS.getp(source, "transformed"):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(pokemon, source))) and (pokemon.hasAbility("Neutralizing Gas"))):
			return null
	battle.add("-end", source, "ability: Neutralizing Gas")
	if JS.truthy(JS.getp(JS.getp(source, "abilityState"), "ending")):
		return null
	JS.setp(JS.getp(source, "abilityState"), "ending", true)
	var sortedActive = battle.getAllActive()
	battle.speedSort(sortedActive)
	var _it3 = sortedActive
	var _i4 = 0
	while _i4 < _it3.size():
		var pokemon_2 = _it3[_i4]
		_i4 += 1
		if (not JS.seq(pokemon_2, source)):
			if JS.truthy(JS.getp(JS.getp(pokemon_2.getAbility(), "flags"), "cantsuppress")):
				continue
			if pokemon_2.hasItem("abilityshield"):
				continue
			battle.singleEvent("Start", pokemon_2.getAbility(), pokemon_2.abilityState, pokemon_2)
			if JS.seq(pokemon_2.ability, "gluttony"):
				JS.setp(pokemon_2.abilityState, "gluttony", false)

