extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (stick).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_crit_ratio(battle, critRatio = null, user = null):
	if JS.seq(JS.call_fn(battle.toID, battle, [JS.getp(user.baseSpecies, "baseSpecies")]), "farfetchd"):
		return (critRatio + 2)

