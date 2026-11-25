extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (dragonenergy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var bp = JS.div((JS.getp(move, "basePower") * pokemon.hp), pokemon.maxhp)
	battle.debug(("BP: " + JS.string(bp)))
	return bp

