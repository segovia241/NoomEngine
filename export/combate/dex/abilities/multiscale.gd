extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (multiscale).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (JS.to_num(target.hp) >= JS.to_num(target.maxhp)):
		battle.debug("Multiscale weaken")
		return battle.chainModify(0.5)

