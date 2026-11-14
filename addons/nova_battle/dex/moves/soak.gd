extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (soak).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if (((JS.join(target.getTypes()) == "Water")) or (not (target.setType("Water")))):
		battle.add("-fail", target)
		return JS.NULL
	battle.add("-start", target, "typechange", "Water")

