extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (miracleseed).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if (JS.getp(move, "type") == "Grass"):
		return battle.chainModify([4915, 4096])

