extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (venomdrench).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	if ((JS.seq(target.status, "psn")) or (JS.seq(target.status, "tox"))):
		return (not not (JS.truthy(battle.boost({"atk": -1, "spa": -1, "spe": -1}, target, source, move))))
	return false

