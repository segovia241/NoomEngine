extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (focusenergy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null, source = null, effect = null):
	if JS.truthy(JS.getp(target.volatiles, "dragoncheer")):
		return false
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "zpower"):
		battle.add("-start", target, "move: Focus Energy", "[zeffect]")
	elif ((JS.truthy(effect)) and (JS.includes(["costar", "imposter", "psychup", "transform"], JS.getp(effect, "id")))):
		battle.add("-start", target, "move: Focus Energy", "[silent]")
	else:
		battle.add("-start", target, "move: Focus Energy")

func condition__on_modify_crit_ratio(battle, critRatio = null):
	return (critRatio + 2)

