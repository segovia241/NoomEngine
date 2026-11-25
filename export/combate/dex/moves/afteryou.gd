extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (afteryou).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if JS.seq(battle.activePerHalf, 1):
		return false
	var action = battle.queue.willMove(target)
	if JS.truthy(action):
		battle.queue.prioritizeAction(action)
		battle.add("-activate", target, "move: After You")
	else:
		return false

