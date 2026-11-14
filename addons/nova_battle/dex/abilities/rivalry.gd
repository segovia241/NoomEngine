extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (rivalry).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if ((attacker.gender) and (defender.gender)):
		if JS.seq(attacker.gender, defender.gender):
			battle.debug("Rivalry boost")
			return battle.chainModify(1.25)
		else:
			battle.debug("Rivalry weaken")
			return battle.chainModify(0.75)

