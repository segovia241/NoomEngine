extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var move = target.lastMove
	if ((not (JS.truthy(move))) or (JS.getp(move, "isZ"))):
		return false
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	var ppDeducted = target.deductPP(JS.getp(move, "id"), 4)
	if not (JS.truthy(ppDeducted)):
		return false
	battle.add("-activate", target, "move: Spite", JS.getp(move, "name"), ppDeducted)

