extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (pollenpuff).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if source.isAlly(target):
		JS.setp(move, "basePower", 0)
		JS.setp(move, "infiltrates", true)

func on_try_move(battle, source = null, target = null, move = null):
	if ((source.isAlly(target)) and (JS.truthy(JS.getp(source.volatiles, "healblock")))):
		battle.attrLastMove("[still]")
		battle.add("cant", source, "move: Heal Block", move)
		return false

func on_hit(battle, target = null, source = null, move = null):
	if source.isAlly(target):
		if not (JS.truthy(battle.heal(JS.floor_((target.baseMaxhp * 0.5))))):
			return battle.NOT_FAIL

