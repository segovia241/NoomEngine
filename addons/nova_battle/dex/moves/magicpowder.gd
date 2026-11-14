extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magicpowder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if (((JS.join(target.getTypes()) == "Psychic")) or (not (target.setType("Psychic")))):
		return false
	battle.add("-start", target, "typechange", "Psychic")

