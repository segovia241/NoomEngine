extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (battery).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (((not JS.seq(attacker, JS.getp(battle.effectState, "target")))) and ((JS.getp(move, "category") == "Special"))):
		battle.debug("Battery boost")
		return battle.chainModify([5325, 4096])

