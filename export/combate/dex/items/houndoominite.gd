extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (houndoominite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, source = null):
	return (not (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "baseSpecies"))))

