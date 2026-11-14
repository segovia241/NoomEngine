extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (trapped).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_trap_pokemon(battle, pokemon = null):
	pokemon.tryTrap()

func on_start(battle, target = null):
	battle.add("-activate", target, "trapped")

