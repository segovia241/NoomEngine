extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (floatstone).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_weight(battle, weighthg = null):
	return JS.call_fn(battle.trunc, battle, [JS.div(weighthg, 2)])

