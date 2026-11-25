extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mindblown).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_move_fail(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(move, "multihit")):
		return null
	battle.damage(JS.round_(JS.div(source.maxhp, 2)), source, source, battle.dex.conditions.get_("Mind Blown"))

