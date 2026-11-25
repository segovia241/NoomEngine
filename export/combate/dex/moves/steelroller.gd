extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (steelroller).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle):
	return (not battle.field.isTerrain(""))

func on_hit(battle):
	battle.field.clearTerrain()

func on_after_sub_damage(battle):
	battle.field.clearTerrain()

