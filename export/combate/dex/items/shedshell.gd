extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (shedshell).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_trap_pokemon(battle, pokemon = null):
	pokemon.trapped = false

func on_maybe_trap_pokemon(battle, pokemon = null):
	pokemon.maybeTrapped = false

