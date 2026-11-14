extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (payback).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if ((target.newlySwitched) or (JS.truthy(battle.queue.willMove(target)))):
		battle.debug("Payback NOT boosted")
		return JS.getp(move, "basePower")
	battle.debug("Payback damage boost")
	return (JS.getp(move, "basePower") * 2)

