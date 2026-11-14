extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (minimize).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_restart(battle):
	return JS.NULL

func condition__on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "minimize")):
		return battle.chainModify(2)

func condition__on_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "minimize")):
		return true
	return accuracy

