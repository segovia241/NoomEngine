extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (brine).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null, target = null):
	if ((target.hp * 2) <= JS.to_num(target.maxhp)):
		return battle.chainModify(2)

