extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (redcard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if ((((((((((source) and ((not JS.seq(source, target))))) and (JS.truthy(source.hp)))) and (JS.truthy(target.hp)))) and (JS.truthy(move)))) and ((not (JS.getp(move, "category") == "Status")))):
		if ((((((not (source.isActive)) or (not (JS.truthy(battle.canSwitch(source.side)))))) or (source.forceSwitchFlag))) or (target.forceSwitchFlag)):
			return null
		if target.useItem(source):
			if JS.truthy(battle.runEvent("DragOut", source, target, move)):
				source.forceSwitchFlag = true

