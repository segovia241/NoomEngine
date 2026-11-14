extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (dreameater).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_immunity(battle, target = null):
	return ((JS.seq(target.status, "slp")) or (target.hasAbility("comatose")))

