extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (ironfist).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
		battle.debug("Iron Fist boost")
		return battle.chainModify([4915, 4096])

