extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (veeveevolley).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null):
	var _t1 = JS.floor_(JS.div(((pokemon.happiness * 10)), 25))
	var bp = (_t1 if JS.truthy(_t1) else 1)
	battle.debug(("BP: " + JS.string(bp)))
	return bp

