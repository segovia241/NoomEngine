extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (barbbarrage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null, target = null):
	if ((JS.seq(target.status, "psn")) or (JS.seq(target.status, "tox"))):
		return battle.chainModify(2)

