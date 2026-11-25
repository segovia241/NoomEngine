extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (weatherball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "type", "Fire")
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea"):
		JS.setp(move, "type", "Water")
	elif JS.seq(_sw1, "sandstorm"):
		JS.setp(move, "type", "Rock")
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "type", "Ice")

func on_modify_move(battle, move = null, pokemon = null):
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea"):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	elif JS.seq(_sw1, "sandstorm"):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		JS.setp(move, "basePower", JS.getp(move, "basePower") * 2)
	battle.debug(("BP: " + JS.string(JS.getp(move, "basePower"))))

