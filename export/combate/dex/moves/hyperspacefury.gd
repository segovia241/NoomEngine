extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (hyperspacefury).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (JS.getp(source.species, "name") == "Hoopa-Unbound"):
		return null
	battle.hint("Only a Pokemon whose form is Hoopa Unbound can use this move.")
	if (JS.getp(source.species, "name") == "Hoopa"):
		battle.attrLastMove("[still]")
		battle.add("-fail", source, "move: Hyperspace Fury", "[forme]")
		return JS.NULL
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Hyperspace Fury")
	return JS.NULL

