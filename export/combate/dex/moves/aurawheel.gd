extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (aurawheel).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	if (JS.getp(source.species, "baseSpecies") == "Morpeko"):
		return null
	battle.attrLastMove("[still]")
	battle.add("-fail", source, "move: Aura Wheel")
	battle.hint("Only a Pokemon whose form is Morpeko or Morpeko-Hangry can use this move.")
	return JS.NULL

func on_modify_type(battle, move = null, pokemon = null):
	if (JS.getp(pokemon.species, "name") == "Morpeko-Hangry"):
		JS.setp(move, "type", "Dark")
	else:
		JS.setp(move, "type", "Electric")

