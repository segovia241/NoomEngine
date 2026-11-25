extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (rebound).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(battle.effectState, "target"), "activeTurns")):
		return null
	if ((((((JS.seq(target, source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable")))))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, target, {"target": source})
	return JS.NULL

func on_ally_try_hit_side(battle, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(battle.effectState, "target"), "activeTurns")):
		return null
	if ((((((target.isAlly(source)) or (JS.getp(move, "hasBounced")))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "reflectable")))))) or (JS.truthy(target.isSemiInvulnerable()))):
		return null
	var newMove = battle.dex.getActiveMove(JS.getp(move, "id"))
	JS.setp(newMove, "hasBounced", true)
	JS.setp(newMove, "pranksterBoosted", false)
	battle.actions.useMove(newMove, JS.getp(battle.effectState, "target"), {"target": source})
	JS.setp(move, "hasBounced", true)
	return JS.NULL

