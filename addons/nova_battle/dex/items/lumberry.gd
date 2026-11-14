extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (lumberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_set_status(battle, status = null, pokemon = null):
	pokemon.eatItem()

func on_update(battle, pokemon = null):
	if ((JS.truthy(pokemon.status)) or (JS.truthy(JS.getp(pokemon.volatiles, "confusion")))):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	pokemon.cureStatus()
	pokemon.removeVolatile("confusion")

