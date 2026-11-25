extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (corrosivegas).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var item = target.takeItem(source)
	if item:
		battle.add("-enditem", target, JS.getp(item, "name"), "[from] move: Corrosive Gas", ("[of] " + JS.string(source)))
	else:
		battle.add("-fail", target, "move: Corrosive Gas")

