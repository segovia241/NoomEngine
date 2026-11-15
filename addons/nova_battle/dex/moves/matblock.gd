extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (matblock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (JS.to_num(source.activeMoveActions) > 1):
		battle.hint("Mat Block only works on your first turn out.")
		return false
	return (not not (JS.truthy(battle.queue.willAct())))

func condition__on_side_start(battle, target = null, source = null):
	battle.add("-singleturn", source, "Mat Block")

func condition__on_try_hit(battle, target = null, source = null, move = null):
	if (JS.getp(move, "target") == "self"):
		return null
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	battle.add("-activate", target, "move: Mat Block", JS.getp(move, "name"))
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

