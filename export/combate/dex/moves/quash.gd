extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (quash).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if JS.seq(battle.activePerHalf, 1):
		return false
	var action = battle.queue.willMove(target)
	if not (JS.truthy(action)):
		return false
	JS.setp(action, "order", 201)
	battle.add("-activate", target, "move: Quash")

