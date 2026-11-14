extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (hurricane).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, pokemon = null, target = null):
	var _sw1 = (null if JS.nullish(target) else target.effectiveWeather())
	if JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea"):
		JS.setp(move, "accuracy", true)
	elif JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		JS.setp(move, "accuracy", 50)

