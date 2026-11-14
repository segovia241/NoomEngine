extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mudsport).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_field_start(battle, field = null, source = null):
	battle.add("-fieldstart", "move: Mud Sport", ("[of] " + JS.string(source)))

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Electric"):
		battle.debug("mud sport weaken")
		return battle.chainModify([1352, 4096])

func condition__on_field_end(battle):
	battle.add("-fieldend", "move: Mud Sport")

