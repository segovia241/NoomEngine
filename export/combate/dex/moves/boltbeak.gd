extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (boltbeak).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if ((target.newlySwitched) or (JS.truthy(battle.queue.willMove(target)))):
		battle.debug("Bolt Beak damage boost")
		return (JS.getp(move, "basePower") * 2)
	battle.debug("Bolt Beak NOT boosted")
	return JS.getp(move, "basePower")

