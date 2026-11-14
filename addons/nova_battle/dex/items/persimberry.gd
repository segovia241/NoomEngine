extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (persimberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "confusion")):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	pokemon.removeVolatile("confusion")

