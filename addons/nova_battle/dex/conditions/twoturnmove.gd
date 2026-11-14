extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (twoturnmove).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, attacker = null, defender = null, effect = null):
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))
	attacker.addVolatile(JS.getp(effect, "id"))
	var moveTargetLoc = attacker.lastMoveTargetLoc
	if ((JS.getp(effect, "sourceEffect")) and ((not (JS.getp(battle.dex.moves.get_(JS.getp(effect, "id")), "target") == "self")))):
		if defender.fainted:
			defender = battle.sample(attacker.foes(true))
		moveTargetLoc = attacker.getLocOf(defender)
	JS.setp(JS.getp(attacker.volatiles, JS.getp(effect, "id")), "targetLoc", moveTargetLoc)
	battle.attrLastMove("[still]")
	battle.runEvent("PrepareHit", attacker, defender, effect)

func on_end(battle, target = null):
	target.removeVolatile(JS.getp(battle.effectState, "move"))

func on_lock_move(battle):
	return JS.getp(battle.effectState, "move")

func on_move_aborted(battle, pokemon = null):
	pokemon.removeVolatile("twoturnmove")

