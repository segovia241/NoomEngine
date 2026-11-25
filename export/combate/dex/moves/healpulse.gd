extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (healpulse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var success = false
	if source.hasAbility("megalauncher"):
		success = (not not (JS.truthy(battle.heal(battle.modify(target.baseMaxhp, 0.75)))))
	else:
		success = (not not (JS.truthy(battle.heal(JS.ceil_((target.baseMaxhp * 0.5))))))
	if ((success) and (not (target.isAlly(source)))):
		target.staleness = "external"
	if not (success):
		battle.add("-fail", target, "heal")
		return battle.NOT_FAIL
	return success

