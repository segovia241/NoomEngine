extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (cornerstonemask).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, user = null, target = null, move = null):
	if JS.getp(user.baseSpecies, "name").begins_with("Ogerpon-Cornerstone"):
		return battle.chainModify([4915, 4096])

func on_take_item(battle, item = null, source = null):
	if (JS.getp(source.baseSpecies, "baseSpecies") == "Ogerpon"):
		return false
	return true

