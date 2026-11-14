extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (toxicboost).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((((JS.seq(attacker.status, "psn")) or (JS.seq(attacker.status, "tox")))) and ((JS.getp(move, "category") == "Physical"))):
		return battle.chainModify(1.5)

