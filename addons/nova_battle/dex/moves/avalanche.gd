extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (avalanche).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var _f1 = func(p = null):
		return ((((JS.seq(JS.getp(p, "source"), target)) and ((JS.to_num(JS.getp(p, "damage")) > 0)))) and (JS.getp(p, "thisTurn")))
	var damagedByTarget = JS.some(pokemon.attackedBy, _f1)
	if damagedByTarget:
		battle.debug(("BP doubled for getting hit by " + JS.string(target)))
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

