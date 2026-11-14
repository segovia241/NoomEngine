extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (tatsugirinite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, source = null):
	return ((not (JS.truthy(item.megaStone))) or (((not (JS.getp(item.megaStone, source.baseSpecies.name))) and (not (JS.includes(JS.values(item.megaStone), source.baseSpecies.name))))))

