extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (splinteredstormshards).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle):
	battle.field.clearTerrain()

func on_after_sub_damage(battle):
	battle.field.clearTerrain()

