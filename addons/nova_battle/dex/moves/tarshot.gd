extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (tarshot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null):
	if pokemon.terastallized:
		return false
	battle.add("-start", pokemon, "Tar Shot")

func condition__on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if (not (JS.getp(move, "type") == "Fire")):
		return null
	if not (target):
		return null
	if (not JS.seq(type, JS.getp(target.getTypes(), 0))):
		return null
	return (typeMod + 1)

