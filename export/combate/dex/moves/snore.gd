extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (snore).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	return ((JS.seq(source.status, "slp")) or (source.hasAbility("comatose")))

