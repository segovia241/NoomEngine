extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (bigroot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_heal(battle, damage = null, target = null, source = null, effect = null):
	var heals = ["drain", "leechseed", "ingrain", "aquaring", "strengthsap"]
	if JS.includes(heals, JS.getp(effect, "id")):
		return battle.chainModify([5324, 4096])

