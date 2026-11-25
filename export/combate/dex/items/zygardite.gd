extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (zygardite).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, source = null):
	return (not (JS.getp(source.baseSpecies, "baseSpecies") == "Zygarde"))

