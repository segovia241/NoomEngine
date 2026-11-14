extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (grassyglide).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_priority(battle, priority = null, source = null, target = null, move = null):
	if ((battle.field.isTerrain("grassyterrain")) and (source.isGrounded())):
		return (priority + 1)

