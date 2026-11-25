extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (flinch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_before_move(battle, pokemon = null):
	battle.add("cant", pokemon, "flinch")
	battle.runEvent("Flinch", pokemon)
	return false

