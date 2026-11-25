extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (present).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null, target = null):
	var rand = battle.random(10)
	if (rand < 2):
		JS.setp(move, "heal", [1, 4])
		JS.setp(move, "infiltrates", true)
	elif (rand < 6):
		JS.setp(move, "basePower", 40)
	elif (rand < 9):
		JS.setp(move, "basePower", 80)
	else:
		JS.setp(move, "basePower", 120)

