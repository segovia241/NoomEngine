extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (vilevial).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), -66)) and (JS.includes(["Poison", "Flying"], JS.getp(move, "type")))):
		return battle.chainModify([4915, 4096])

func on_take_item(battle, item = null, pokemon = null, source = null):
	if ((JS.seq((null if JS.nullish(source) else JS.getp(source.baseSpecies, "num")), -66)) or (JS.seq(JS.getp(pokemon.baseSpecies, "num"), -66))):
		return false
	return true

