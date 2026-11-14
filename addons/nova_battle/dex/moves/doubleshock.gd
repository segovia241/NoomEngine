extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (doubleshock).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, pokemon = null, target = null, move = null):
	if pokemon.hasType("Electric"):
		return null
	battle.add("-fail", pokemon, "move: Double Shock")
	battle.attrLastMove("[still]")
	return JS.NULL

func self__on_hit(battle, pokemon = null):
	var _f1 = func(type = null):
		return ("???" if (type == "Electric") else type)
	pokemon.setType(JS.map(pokemon.getTypes(true), _f1))
	battle.add("-start", pokemon, "typechange", JS.join(pokemon.getTypes(), "/"), "[from] move: Double Shock")

