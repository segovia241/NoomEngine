extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (glaiverush).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	battle.add("-singlemove", pokemon, "Glaive Rush", "[silent]")

func condition__on_accuracy(battle):
	return true

func condition__on_source_modify_damage(battle):
	return battle.chainModify(2)

func condition__on_before_move(battle, pokemon = null):
	battle.debug("removing Glaive Rush drawback before attack")
	pokemon.removeVolatile("glaiverush")

