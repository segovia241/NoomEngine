extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (kingsshield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

func on_hit(battle, pokemon = null):
	pokemon.addVolatile("stall")

func condition__on_start(battle, target = null):
	battle.add("-singleturn", target, "Protect")

func condition__on_try_hit(battle, target = null, source = null, move = null):
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Protect")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	if battle.checkMoveMakesContact(move, source, target):
		battle.boost({"atk": -1}, source, target, battle.dex.getActiveMove("King's Shield"))
	return battle.NOT_FAIL

func condition__on_hit(battle, target = null, source = null, move = null):
	if ((JS.getp(move, "isZOrMaxPowered")) and (battle.checkMoveMakesContact(move, source, target))):
		battle.boost({"atk": -1}, source, target, battle.dex.getActiveMove("King's Shield"))

