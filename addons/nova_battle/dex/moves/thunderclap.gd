extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (thunderclap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null):
	var action = battle.queue.willMove(target)
	var move = (JS.getp(action, "move") if JS.seq((null if JS.nullish(action) else JS.getp(action, "choice")), "move") else JS.NULL)
	if ((((not (JS.truthy(move))) or ((((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "mefirst"))))))) or (JS.truthy(JS.getp(target.volatiles, "mustrecharge")))):
		return false

