extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (fairylock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_field_start(battle, target = null):
	battle.add("-fieldactivate", "move: Fairy Lock")

func condition__on_trap_pokemon(battle, pokemon = null):
	pokemon.tryTrap()

