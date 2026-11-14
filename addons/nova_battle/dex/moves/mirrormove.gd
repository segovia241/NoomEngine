extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mirrormove).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, pokemon = null):
	var move = target.lastMove
	if ((((not (JS.truthy((null if JS.nullish(move) else JS.getp(JS.getp(move, "flags"), "mirror"))))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	battle.actions.useMove(JS.getp(move, "id"), pokemon, {"target": target})
	return JS.NULL

