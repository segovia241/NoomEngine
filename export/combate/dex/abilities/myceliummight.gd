extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (myceliummight).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_fractional_priority(battle, priority = null, pokemon = null, target = null, move = null):
	if (JS.getp(move, "category") == "Status"):
		return -0.1

func on_modify_move(battle, move = null):
	if (JS.getp(move, "category") == "Status"):
		JS.setp(move, "ignoreAbility", true)

