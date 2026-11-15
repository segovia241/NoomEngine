extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (darkvoid).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if (((JS.getp(source.species, "baseSpecies") == "Darkrai")) or (JS.getp(move, "hasBounced"))):
		return null
	battle.add("-fail", source, "move: Dark Void")
	battle.hint("Only a Pokemon whose form is Darkrai can use this move.")
	return JS.NULL

