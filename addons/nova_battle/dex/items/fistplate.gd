extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (fistplate).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Fighting"):
		return battle.chainModify([4915, 4096])

func on_take_item(battle, item = null, pokemon = null, source = null):
	if ((JS.seq((null if JS.nullish(source) else JS.getp(source.baseSpecies, "num")), 493)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 493))):
		return false
	return true

