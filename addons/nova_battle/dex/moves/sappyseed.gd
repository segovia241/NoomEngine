extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (sappyseed).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if target.hasType("Grass"):
		return JS.NULL
	target.addVolatile("leechseed", source)

