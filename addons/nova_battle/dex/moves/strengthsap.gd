extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (strengthsap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if JS.seq(JS.getp(target.boosts, "atk"), -6):
		return false
	var atk = target.getStat("atk", false, true)
	var success = battle.boost({"atk": -1}, target, source, JS.NULL, false, true)
	return (not not (((JS.truthy(battle.heal(atk, source, target))) or (JS.truthy(success)))))

