extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (craftyshield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle):
	return (not not (JS.truthy(battle.queue.willAct())))

func condition__on_side_start(battle, target = null, source = null):
	battle.add("-singleturn", source, "Crafty Shield")

func condition__on_try_hit(battle, target = null, source = null, move = null):
	if ((JS.includes(["self", "all"], JS.getp(move, "target"))) or ((not (JS.getp(move, "category") == "Status")))):
		return null
	battle.add("-activate", target, "move: Crafty Shield")
	return battle.NOT_FAIL

