extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (instruct).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	if ((not (JS.truthy(target.lastMove))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	var lastMove = target.lastMove
	var moveSlot = target.getMoveData(JS.getp(lastMove, "id"))
	if ((((((((((((((((JS.truthy(JS.getp(JS.getp(lastMove, "flags"), "failinstruct"))) or (JS.getp(lastMove, "isZ")))) or (JS.getp(lastMove, "isMax")))) or (JS.truthy(JS.getp(JS.getp(lastMove, "flags"), "charge"))))) or (JS.truthy(JS.getp(JS.getp(lastMove, "flags"), "recharge"))))) or (JS.truthy(JS.getp(target.volatiles, "beakblast"))))) or (JS.truthy(JS.getp(target.volatiles, "focuspunch"))))) or (JS.truthy(JS.getp(target.volatiles, "shelltrap"))))) or (((JS.truthy(moveSlot)) and ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))))):
		return false
	battle.add("-singleturn", target, "move: Instruct", ("[of] " + JS.string(source)))
	battle.queue.prioritizeAction(JS.getp(battle.queue.resolveAction({"choice": "move", "pokemon": target, "moveid": JS.getp(target.lastMove, "id"), "targetLoc": target.lastMoveTargetLoc}), 0))

