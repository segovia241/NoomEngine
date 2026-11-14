extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (direclaw).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func secondary__on_hit(battle, target = null, source = null):
	var status = battle.sample(["psn", "par", "slp"])
	target.trySetStatus(status, source)

