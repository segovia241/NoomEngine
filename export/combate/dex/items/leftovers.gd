extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (leftovers).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 16))

