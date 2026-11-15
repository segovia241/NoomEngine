extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (micleberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if (((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 4))) or ((((((JS.to_num(pokemon.hp) <= JS.div(pokemon.maxhp, 2))) and (pokemon.hasAbility("gluttony")))) and (JS.truthy(JS.getp(pokemon.abilityState, "gluttony")))))):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	pokemon.addVolatile("micleberry")

func condition__on_source_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if not (JS.getp(move, "ohko")):
		battle.add("-enditem", source, "Micle Berry")
		source.removeVolatile("micleberry")
		if (JS.type_of(accuracy) == "number"):
			return battle.chainModify([4915, 4096])

