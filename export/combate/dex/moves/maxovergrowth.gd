extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (maxovergrowth).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	if not (JS.truthy(JS.getp(source.volatiles, "dynamax"))):
		return null
	battle.field.setTerrain("grassyterrain")

