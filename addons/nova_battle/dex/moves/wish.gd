extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (wish).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null, source = null):
	JS.setp(battle.effectState, "hp", JS.div(source.maxhp, 2))
	JS.setp(battle.effectState, "startingTurn", battle.getOverflowedTurnCount())
	if (((JS.to_num(battle.gen) >= 8)) and (JS.seq(JS.getp(battle.effectState, "startingTurn"), 255))):
		battle.hint(("In Gen 8+, Wish will never resolve when used on the " + JS.string(battle.turn) + "th turn."))

func condition__on_restart(battle):
	if (((JS.to_num(battle.gen) >= 8)) and (JS.seq(JS.getp(battle.effectState, "startingTurn"), 255))):
		battle.hint("A previous Wish is stuck on this slot and will never resolve.")
	return false

func condition__on_residual(battle, target = null):
	if (battle.getOverflowedTurnCount() <= JS.to_num(JS.getp(battle.effectState, "startingTurn"))):
		return null
	target.side.removeSlotCondition(battle.getAtSlot(JS.getp(battle.effectState, "sourceSlot")), "wish")

func condition__on_end(battle, target = null):
	if ((target) and (not (target.fainted))):
		var damage = battle.heal(JS.getp(battle.effectState, "hp"), target, target)
		if JS.truthy(damage):
			battle.add("-heal", target, target.getHealth, "[from] move: Wish", ("[wisher] " + JS.string(JS.getp(JS.getp(battle.effectState, "source"), "name"))))

