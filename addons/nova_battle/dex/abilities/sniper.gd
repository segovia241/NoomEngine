extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (sniper).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if JS.getp(target.getMoveHitData(move), "crit"):
		battle.debug("Sniper boost")
		return battle.chainModify(1.5)

