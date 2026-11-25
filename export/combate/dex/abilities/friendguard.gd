extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (friendguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_any_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if (((not JS.seq(target, JS.getp(battle.effectState, "target")))) and (target.isAlly(JS.getp(battle.effectState, "target")))):
		battle.debug("Friend Guard weaken")
		return battle.chainModify(0.75)

