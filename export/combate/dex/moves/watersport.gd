extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (watersport).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_field_start(battle, field = null, source = null):
	battle.add("-fieldstart", "move: Water Sport", ("[of] " + JS.string(source)))

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("water sport weaken")
		return battle.chainModify([1352, 4096])

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Water Sport")

