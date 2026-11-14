extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (roost).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	if target.terastallized:
		if target.hasType("Flying"):
			battle.add("-hint", "If a Terastallized Pokemon uses Roost, it remains Flying-type.")
		return false
	battle.add("-singleturn", target, "move: Roost")

func condition__on_type(battle, types = null, pokemon = null):
	JS.setp(battle.effectState, "typeWas", types)
	var _f1 = func(type = null):
		return (not (type == "Flying"))
	return JS.filter(types, _f1)

