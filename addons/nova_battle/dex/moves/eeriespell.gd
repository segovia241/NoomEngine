extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (eeriespell).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func secondary__on_hit(battle, target = null):
	if not (JS.truthy(target.hp)):
		return null
	var move = target.lastMove
	if ((not (JS.truthy(move))) or (JS.getp(move, "isZ"))):
		return null
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	var ppDeducted = target.deductPP(JS.getp(move, "id"), 3)
	if not (JS.truthy(ppDeducted)):
		return null
	battle.add("-activate", target, "move: Eerie Spell", JS.getp(move, "name"), ppDeducted)

