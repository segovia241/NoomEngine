extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (colorchange).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary(battle, target = null, source = null, move = null):
	if not (JS.truthy(target.hp)):
		return null
	var type = JS.getp(move, "type")
	if ((((((((target.isActive) and ((JS.getp(move, "effectType") == "Move")))) and ((not (JS.getp(move, "category") == "Status"))))) and ((not (type == "???"))))) and (not (target.hasType(type)))):
		if not (target.setType(type)):
			return false
		battle.add("-start", target, "typechange", type, "[from] ability: Color Change")
		if ((JS.seq(target.side.active.size(), 2)) and (JS.seq(target.position, 1))):
			var action = battle.queue.willMove(target)
			if JS.seq((null if JS.nullish(action) else JS.getp(JS.getp(action, "move"), "id")), "curse"):
				JS.setp(action, "targetLoc", -1)

