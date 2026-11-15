extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (adamantcrystal).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), 483)) and ((((JS.getp(move, "type") == "Steel")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify([4915, 4096])

func on_take_item(battle, item = null, pokemon = null, source = null):
	if ((JS.seq((null if JS.nullish(source) else JS.getp(source.baseSpecies, "num")), 483)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), 483))):
		return false
	return true

