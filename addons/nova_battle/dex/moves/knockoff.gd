extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (knockoff).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, source = null, target = null, move = null):
	var item = target.getItem()
	if not (JS.truthy(battle.singleEvent("TakeItem", item, target.itemState, target, target, move, item))):
		return null
	if JS.truthy(JS.getp(item, "id")):
		return battle.chainModify(1.5)

func on_after_hit(battle, target = null, source = null):
	var item = target.takeItem()
	if item:
		battle.add("-enditem", target, JS.getp(item, "name"), "[from] move: Knock Off", ("[of] " + JS.string(source)))

