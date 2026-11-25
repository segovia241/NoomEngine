extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (lustrousorb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if ((JS.seq(JS.getp(user.baseSpecies, "num"), 484)) and ((((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Dragon"))))):
		return battle.chainModify([4915, 4096])

