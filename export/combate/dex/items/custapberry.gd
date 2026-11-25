extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (custapberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_fractional_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and (pokemon.hasAbility("myceliummight"))):
		return null
	if (((priority <= 0)) and ((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 4))) or ((((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and (pokemon.hasAbility("gluttony")))) and (JS.truthy(JS.getp(pokemon.abilityState, "gluttony")))))))):
		if pokemon.eatItem():
			battle.add("-activate", pokemon, "item: Custap Berry", "[consumed]")
			return 0.1

func on_eat(battle):
	pass

