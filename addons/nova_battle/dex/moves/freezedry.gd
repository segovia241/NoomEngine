extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (freezedry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_effectiveness(battle, typeMod = null, target = null, type = null):
	if (type == "Water"):
		return 1

