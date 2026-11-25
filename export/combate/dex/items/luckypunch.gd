extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (luckypunch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_crit_ratio(battle, critRatio = null, user = null):
	if (JS.getp(user.baseSpecies, "name") == "Chansey"):
		return (critRatio + 2)

