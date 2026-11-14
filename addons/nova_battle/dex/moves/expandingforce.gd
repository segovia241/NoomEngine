extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (expandingforce).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, source = null):
	if ((battle.field.isTerrain("psychicterrain")) and (source.isGrounded())):
		battle.debug("terrain buff")
		return battle.chainModify(1.5)

func on_modify_move(battle, move = null, source = null, target = null):
	if ((battle.field.isTerrain("psychicterrain")) and (source.isGrounded())):
		JS.setp(move, "target", "allAdjacentFoes")

