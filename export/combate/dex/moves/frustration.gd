extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (frustration).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null):
	var _t1 = JS.floor_(JS.div(((((255 - pokemon.happiness)) * 10)), 25))
	return (_t1 if JS.truthy(_t1) else 1)

