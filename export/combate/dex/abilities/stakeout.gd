extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (stakeout).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, attacker = null, defender = null):
	if not (JS.truthy(defender.activeTurns)):
		battle.debug("Stakeout boost")
		return battle.chainModify(2)

func on_modify_sp_a(battle, atk = null, attacker = null, defender = null):
	if not (JS.truthy(defender.activeTurns)):
		battle.debug("Stakeout boost")
		return battle.chainModify(2)

