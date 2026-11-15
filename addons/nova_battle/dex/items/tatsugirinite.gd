extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (tatsugirinite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, source = null):
	return ((not (JS.truthy(JS.getp(item, "megaStone")))) or (((not (JS.getp(JS.getp(item, "megaStone"), JS.getp(source.baseSpecies, "name")))) and (not (JS.includes(JS.values(JS.getp(item, "megaStone")), JS.getp(source.baseSpecies, "name")))))))

