extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (icespinner).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_hit(battle, target = null, source = null):
	battle.field.clearTerrain()

func on_after_sub_damage(battle, damage = null, target = null, source = null):
	if JS.truthy(source.hp):
		battle.field.clearTerrain()

