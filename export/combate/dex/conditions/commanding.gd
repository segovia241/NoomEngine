extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (commanding).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_drag_out(battle):
	return false

func on_trap_pokemon(battle, pokemon = null):
	pokemon.trapped = true

func on_before_turn(battle, pokemon = null):
	battle.queue.cancelAction(pokemon)

