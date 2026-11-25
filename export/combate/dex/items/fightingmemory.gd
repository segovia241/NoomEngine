extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (fightingmemory).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, pokemon = null, source = null):
	if ((JS.seq((null if JS.nullish(source) else JS.getp(source.baseSpecies, "num")), 773)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 773))):
		return false
	return true

