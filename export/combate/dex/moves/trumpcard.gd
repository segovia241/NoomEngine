extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (trumpcard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, source = null, target = null, move = null):
	var callerMoveId = (JS.getp(move, "sourceEffect") if (JS.getp(move, "sourceEffect")) else JS.getp(move, "id"))
	var moveSlot = (source.getMoveData(JS.getp(move, "id")) if (callerMoveId == "instruct") else source.getMoveData(callerMoveId))
	var bp = null
	if not (JS.truthy(moveSlot)):
		bp = 40
	else:
		var _sw1 = JS.getp(moveSlot, "pp")
		if JS.seq(_sw1, 0):
			bp = 200
		elif JS.seq(_sw1, 1):
			bp = 80
		elif JS.seq(_sw1, 2):
			bp = 60
		elif JS.seq(_sw1, 3):
			bp = 50
		else:
			bp = 40
	battle.debug(("BP: " + JS.string(bp)))
	return bp

