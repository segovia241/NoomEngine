extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (thickfat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Ice")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

func on_source_modify_sp_a(battle, atk = null, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Ice")) or ((JS.getp(move, "type") == "Fire"))):
		battle.debug("Thick Fat weaken")
		return battle.chainModify(0.5)

