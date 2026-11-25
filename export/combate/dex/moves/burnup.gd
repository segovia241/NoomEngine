extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (burnup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, pokemon = null, target = null, move = null):
	if pokemon.hasType("Fire"):
		return null
	battle.add("-fail", pokemon, "move: Burn Up")
	battle.attrLastMove("[still]")
	return JS.NULL

func self__on_hit(battle, pokemon = null):
	var _f1 = func(type = null):
		return ("???" if (type == "Fire") else type)
	pokemon.setType(JS.map(pokemon.getTypes(true), _f1))
	battle.add("-start", pokemon, "typechange", JS.join(pokemon.getTypes(), "/"), "[from] move: Burn Up")

