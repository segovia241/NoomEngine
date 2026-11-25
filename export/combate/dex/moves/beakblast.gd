extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (beakblast).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func priority_charge_callback(battle, pokemon = null):
	pokemon.addVolatile("beakblast")

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Beak Blast")

func condition__on_hit(battle, target = null, source = null, move = null):
	if battle.checkMoveMakesContact(move, source, target):
		source.trySetStatus("brn", target)

func on_after_move(battle, pokemon = null):
	pokemon.removeVolatile("beakblast")

