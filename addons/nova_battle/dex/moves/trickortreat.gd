extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (trickortreat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if target.hasType("Ghost"):
		return false
	if not (target.addType("Ghost")):
		return false
	battle.add("-start", target, "typeadd", "Ghost", "[from] move: Trick-or-Treat")
	if ((JS.seq(target.side.active.size(), 2)) and (JS.seq(target.position, 1))):
		var action = battle.queue.willMove(target)
		if JS.seq((null if JS.nullish(action) else JS.getp(JS.getp(action, "move"), "id")), "curse"):
			JS.setp(action, "targetLoc", -1)

