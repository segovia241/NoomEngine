extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (adrenalineorb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_boost(battle, boost = null, target = null, source = null, effect = null):
	if ((JS.seq(JS.getp(target.boosts, "spe"), 6)) or (JS.seq(JS.getp(boost, "atk"), 0))):
		return null
	if (JS.getp(effect, "name") == "Intimidate"):
		target.useItem()

