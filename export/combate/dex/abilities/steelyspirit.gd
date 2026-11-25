extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (steelyspirit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_ally_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Steel"):
		battle.debug("Steely Spirit boost")
		return battle.chainModify(1.5)

