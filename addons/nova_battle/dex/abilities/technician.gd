extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (technician).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	var basePowerAfterMultiplier = battle.modify(basePower, JS.getp(battle.event, "modifier"))
	battle.debug(("Base Power: " + JS.string(basePowerAfterMultiplier)))
	if (basePowerAfterMultiplier <= 60):
		battle.debug("Technician boost")
		return battle.chainModify(1.5)

