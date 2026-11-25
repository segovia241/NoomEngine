extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (upperhand).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	var move = (JS.getp(action, "move") if JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move") else JS.NULL)
	if ((((not (JS.truthy(move))) or ((JS.to_num(JS.getp(move, "priority")) <= 0.1)))) or ((JS.getp(move, "category") == "Status"))):
		return false

