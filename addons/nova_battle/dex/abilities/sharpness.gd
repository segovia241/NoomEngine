extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sharpness).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "slicing")):
		battle.debug("Sharpness boost")
		return battle.chainModify(1.5)

