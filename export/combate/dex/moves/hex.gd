extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (hex).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if ((JS.truthy(target.status)) or (target.hasAbility("comatose"))):
		battle.debug("BP doubled from status condition")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

