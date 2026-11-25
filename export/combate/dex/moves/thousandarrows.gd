extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (thousandarrows).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if (not (JS.getp(move, "type") == "Ground")):
		return null
	if not (target):
		return null
	if not (target.runImmunity("Ground")):
		if target.hasType("Flying"):
			return 0

