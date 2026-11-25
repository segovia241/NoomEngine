extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (ragepowder).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null):
	return (JS.to_num(battle.activePerHalf) > 1)

func condition__on_start(battle, pokemon = null):
	battle.add("-singleturn", pokemon, "move: Rage Powder")

func condition__on_foe_redirect_target(battle, target = null, source = null, source2 = null, move = null):
	var ragePowderUser = JS.getp(battle.effectState, "target")
	if JS.truthy(JS.call_method(ragePowderUser, "isSkyDropped", [])):
		return null
	if ((source.runStatusImmunity("powder")) and (battle.validTarget(ragePowderUser, source, JS.getp(move, "target")))):
		if JS.getp(move, "smartTarget"):
			JS.setp(move, "smartTarget", false)
		battle.debug("Rage Powder redirected target of move")
		return ragePowderUser

