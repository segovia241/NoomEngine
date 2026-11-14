extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (flyingpress).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	return (typeMod + battle.dex.getEffectiveness("Flying", type))

