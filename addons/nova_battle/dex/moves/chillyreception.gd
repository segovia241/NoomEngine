extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (chillyreception).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func priority_charge_callback(battle, source = null):
	source.addVolatile("chillyreception")

func condition__on_before_move(battle, source = null, target = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), "chillyreception")):
		return null
	battle.add("-prepare", source, "Chilly Reception", "[premajor]")

