extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (risingvoltage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, source = null, target = null, move = null):
	if ((battle.field.isTerrain("electricterrain")) and (target.isGrounded())):
		if not (source.isAlly(target)):
			battle.hint((JS.getp(move, "name") + "'s BP doubled on grounded target."))
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

