extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (cheekpouch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_eat_item(battle, item = null, pokemon = null):
	battle.heal(JS.div(pokemon.baseMaxhp, 3))

