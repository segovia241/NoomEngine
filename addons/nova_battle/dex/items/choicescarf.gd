extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (choicescarf).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "choicelock")):
		battle.debug("removing choicelock")
	pokemon.removeVolatile("choicelock")

func on_modify_move(battle, move = null, pokemon = null):
	pokemon.addVolatile("choicelock")

func on_modify_spe(battle, spe = null, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	return battle.chainModify(1.5)

