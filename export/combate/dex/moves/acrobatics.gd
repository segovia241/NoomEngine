extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (acrobatics).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy(pokemon.item)):
		battle.debug("BP doubled for no item")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

