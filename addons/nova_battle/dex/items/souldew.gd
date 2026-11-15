extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (souldew).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if ((((JS.truthy(move)) and (((JS.seq(JS.getp(user.baseSpecies, "num"), 380)) or (JS.seq(JS.getp(user.baseSpecies, "num"), 381)))))) and ((((JS.getp(move, "type") == "Psychic")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify([4915, 4096])

