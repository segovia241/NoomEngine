extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (dragonsmaw).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Dragon"):
		battle.debug("Dragon's Maw boost")
		return battle.chainModify(1.5)

func on_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Dragon"):
		battle.debug("Dragon's Maw boost")
		return battle.chainModify(1.5)

