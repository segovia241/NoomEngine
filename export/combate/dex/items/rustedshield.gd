extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (rustedshield).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_take_item(battle, item = null, pokemon = null, source = null):
	if ((JS.seq((null if JS.nullish(source) else JS.getp(source.baseSpecies, "num")), 889)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 889))):
		return false
	return true

