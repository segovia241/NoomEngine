extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (wideguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle):
	return (not not (JS.truthy(battle.queue.willAct())))

func on_hit_side(battle, side = null, source = null):
	source.addVolatile("stall")

func condition__on_side_start(battle, target = null, source = null):
	battle.add("-singleturn", source, "Wide Guard")

func condition__on_try_hit(battle, target = null, source = null, move = null):
	if (((not ((null if JS.nullish(move) else JS.getp(move, "target")) == "allAdjacent"))) and ((not (JS.getp(move, "target") == "allAdjacentFoes")))):
		return null
	if battle.checkMoveBypassesProtect(move, source, target):
		return null
	battle.add("-activate", target, "move: Wide Guard")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

