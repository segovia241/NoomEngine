extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (detect).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

func on_hit(battle, pokemon = null):
	pokemon.addVolatile("stall")

