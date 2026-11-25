extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (regenerator).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_out(battle, pokemon = null):
	pokemon.heal(JS.div(pokemon.baseMaxhp, 3))

