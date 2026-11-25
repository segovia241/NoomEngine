extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (forestscurse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	if target.hasType("Grass"):
		return false
	if not (target.addType("Grass")):
		return false
	battle.add("-start", target, "typeadd", "Grass", "[from] move: Forest's Curse")

