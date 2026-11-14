extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (partingshot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	var success = battle.boost({"atk": -1, "spa": -1}, target, source)
	if ((not (JS.truthy(success))) and (not (target.hasAbility("mirrorarmor")))):
		JS.del(move, "selfSwitch")

