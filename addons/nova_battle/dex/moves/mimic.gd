extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mimic).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null):
	var move = target.lastMove
	if ((((((source.transformed) or (not (JS.truthy(move))))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failmimic"))))) or (JS.includes(source.moves, JS.getp(move, "id")))):
		return false
	if ((JS.getp(move, "isZ")) or (JS.getp(move, "isMax"))):
		return false
	var mimicIndex = JS.index_of(source.moves, "mimic")
	if (mimicIndex < 0):
		return false
	JS.setp(source.moveSlots, mimicIndex, {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": JS.getp(move, "pp"), "maxpp": JS.getp(move, "pp"), "target": JS.getp(move, "target"), "disabled": false, "used": false, "virtual": true})
	battle.add("-start", source, "Mimic", JS.getp(move, "name"))

