extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (followme).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	return (JS.to_num(battle.activePerHalf) > 1)

func condition__on_start(battle, target = null, source = null, effect = null):
	if JS.seq((null if JS.nullish(effect) else JS.getp(effect, "id")), "zpower"):
		battle.add("-singleturn", target, "move: Follow Me", "[zeffect]")
	else:
		battle.add("-singleturn", target, "move: Follow Me")

func condition__on_foe_redirect_target(battle, target = null, source = null, source2 = null, move = null):
	if ((not (JS.truthy(JS.call_method(JS.getp(battle.effectState, "target"), "isSkyDropped", [])))) and (battle.validTarget(JS.getp(battle.effectState, "target"), source, JS.getp(move, "target")))):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		battle.debug("Follow Me redirected target of move")
		return JS.getp(battle.effectState, "target")

