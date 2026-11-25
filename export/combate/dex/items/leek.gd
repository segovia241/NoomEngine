extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (leek).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_crit_ratio(battle, critRatio = null, user = null):
	if JS.includes(["farfetchd", "sirfetchd"], JS.call_fn(battle.toID, battle, [JS.getp(user.baseSpecies, "baseSpecies")])):
		return (critRatio + 2)

