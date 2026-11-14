extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (przcureberry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if JS.seq(pokemon.status, "par"):
		pokemon.eatItem()

func on_eat(battle, pokemon = null):
	if JS.seq(pokemon.status, "par"):
		pokemon.cureStatus()

