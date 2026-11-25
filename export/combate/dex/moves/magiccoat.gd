extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magiccoat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null, source = null, effect = null):
	battle.add("-singleturn", target, "move: Magic Coat")
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move"):
		JS.setp(battle.effectState, "pranksterBoosted", JS.getp(effect, "pranksterBoosted"))

func condition__on_try_hit(battle, target = null, source = null, move = null):
	if ((((((JS.seq(target, source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable")))))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", JS.getp(battle.effectState, "pranksterBoosted"))
	battle.actions.useMove(newMove, target, {"target": source})
	return JS.NULL

func condition__on_ally_try_hit_side(battle, target = null, source = null, move = null):
	if ((((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable")))))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	JS.setp(move, "hasBounced", true)
	return JS.NULL

