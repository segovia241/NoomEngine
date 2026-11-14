extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (berserkgene).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_update(battle, pokemon = null):
	if pokemon.useItem():
		pokemon.addVolatile("confusion")

