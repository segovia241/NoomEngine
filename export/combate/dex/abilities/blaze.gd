extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (blaze).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Blaze boost")
		return battle.chainModify(1.5)

func on_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Fire")) and ((JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 3)))):
		battle.debug("Blaze boost")
		return battle.chainModify(1.5)

