extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magnitude).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null):
	var i = battle.random(100)
	if (i < 5):
		JS.setp(move, "magnitude", 4)
		JS.setp(move, "basePower", 10)
	elif (i < 15):
		JS.setp(move, "magnitude", 5)
		JS.setp(move, "basePower", 30)
	elif (i < 35):
		JS.setp(move, "magnitude", 6)
		JS.setp(move, "basePower", 50)
	elif (i < 65):
		JS.setp(move, "magnitude", 7)
		JS.setp(move, "basePower", 70)
	elif (i < 85):
		JS.setp(move, "magnitude", 8)
		JS.setp(move, "basePower", 90)
	elif (i < 95):
		JS.setp(move, "magnitude", 9)
		JS.setp(move, "basePower", 110)
	else:
		JS.setp(move, "magnitude", 10)
		JS.setp(move, "basePower", 150)

func on_use_move_message(battle, pokemon = null, target = null, move = null):
	battle.add("-activate", pokemon, "move: Magnitude", JS.getp(move, "magnitude"))

