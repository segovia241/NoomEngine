extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (clearsmog).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	target.clearBoosts()
	battle.add("-clearboost", target)

