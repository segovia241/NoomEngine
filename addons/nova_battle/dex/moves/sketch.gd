extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (sketch).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var move = target.lastMove
	if ((((source.transformed) or (not (JS.truthy(move))))) or (JS.includes(source.moves, JS.getp(move, "id")))):
		return false
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "nosketch"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	var sketchIndex = JS.index_of(source.moves, "sketch")
	if (sketchIndex < 0):
		return false
	var sketchedMove = {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false}
	JS.setp(source.moveSlots, sketchIndex, sketchedMove)
	JS.setp(source.baseMoveSlots, sketchIndex, sketchedMove)
	battle.add("-activate", source, "move: Sketch", JS.getp(move, "name"))

