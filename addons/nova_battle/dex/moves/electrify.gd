extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (electrify).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if ((not (JS.truthy(battle.queue.willMove(target)))) and (JS.truthy(target.activeTurns))):
		return false

func condition__on_start(battle, target = null):
	battle.add("-singleturn", target, "move: Electrify")

func condition__on_modify_type(battle, move = null):
	if (not JS.seq(JS.getp(move, "id"), "struggle")):
		battle.debug("Electrify making move type electric")
		JS.setp(move, "type", "Electric")

