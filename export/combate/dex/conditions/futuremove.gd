extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (futuremove).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null):
	JS.setp(battle.effectState, "targetSlot", target.getSlot())
	JS.setp(battle.effectState, "endingTurn", (((battle.turn - 1)) + 2))
	if (((JS.to_num(battle.gen) >= 8)) and ((JS.to_num(JS.getp(battle.effectState, "endingTurn")) >= 256))):
		battle.hint("In Gen 8+, Future attacks will never resolve when used on the 255th turn or later.")

func on_restart(battle):
	if (((JS.to_num(battle.gen) >= 8)) and ((JS.to_num(JS.getp(battle.effectState, "endingTurn")) >= 256))):
		battle.hint("A previous future attack is stuck on this slot and will never resolve.")
	return false

func on_residual(battle, target = null):
	if (battle.getOverflowedTurnCount() < JS.to_num(JS.getp(battle.effectState, "endingTurn"))):
		return null
	target.side.removeSlotCondition(battle.getAtSlot(JS.getp(battle.effectState, "targetSlot")), "futuremove")

func on_end(battle, target = null):
	var data = battle.effectState
	var move = battle.dex.moves.get_(JS.getp(data, "move"))
	if ((target.fainted) or (JS.seq(target, JS.getp(data, "source")))):
		battle.hint((JS.getp(move, "name") + " did not hit because the target is " + (("fainted" if target.fainted else "the user")) + "."))
		return null
	battle.add("-end", target, ("move: " + JS.getp(move, "name")))
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["infiltrator"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "infiltrates", true)
	if ((JS.truthy(JS.call_method(JS.getp(data, "source"), "hasAbility", ["normalize"]))) and ((JS.to_num(battle.gen) >= 6))):
		JS.setp(JS.getp(data, "moveData"), "type", "Normal")
	var hitMove = battle.dex.Move.new(JS.getp(data, "moveData"))
	battle.actions.trySpreadMoveHit([target], JS.getp(data, "source"), hitMove, true)
	if ((((JS.truthy(JS.getp(JS.getp(data, "source"), "isActive"))) and (JS.truthy(JS.call_method(JS.getp(data, "source"), "hasItem", ["lifeorb"]))))) and ((JS.to_num(battle.gen) >= 5))):
		battle.singleEvent("AfterMoveSecondarySelf", JS.call_method(JS.getp(data, "source"), "getItem", []), JS.getp(JS.getp(data, "source"), "itemState"), JS.getp(data, "source"), target, JS.call_method(JS.getp(data, "source"), "getItem", []))
	battle.activeMove = JS.NULL
	battle.checkWin()

