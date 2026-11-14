extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (dragoncheer).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null, source = null, effect = null):
	if JS.truthy(JS.getp(target.volatiles, "focusenergy")):
		return false
	if ((JS.truthy(effect)) and (JS.includes(["costar", "imposter", "psychup", "transform"], JS.getp(effect, "id")))):
		battle.add("-start", target, "move: Dragon Cheer", "[silent]")
	else:
		battle.add("-start", target, "move: Dragon Cheer")
	JS.setp(battle.effectState, "hasDragonType", target.hasType("Dragon"))

func condition__on_modify_crit_ratio(battle, critRatio = null, source = null):
	return (critRatio + ((2 if JS.truthy(JS.getp(battle.effectState, "hasDragonType")) else 1)))

