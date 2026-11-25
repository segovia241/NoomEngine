extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (copycat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, pokemon = null):
	var move = battle.lastMove
	if not (JS.truthy(move)):
		return null
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "failcopycat"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	battle.actions.useMove(JS.getp(move, "id"), pokemon)

