extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (commanded).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.boost({"atk": 2, "spa": 2, "spe": 2, "def": 2, "spd": 2}, pokemon)

func on_drag_out(battle):
	return false

func on_trap_pokemon(battle, pokemon = null):
	pokemon.trapped = true

