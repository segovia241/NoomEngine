extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (flareboost).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((JS.seq(attacker.status, "brn")) and ((JS.getp(move, "category") == "Special"))):
		return battle.chainModify(1.5)

