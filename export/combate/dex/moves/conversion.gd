extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (conversion).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null):
	var type = JS.getp(battle.dex.moves.get_(JS.getp(JS.getp(target.moveSlots, 0), "id")), "type")
	if ((target.hasType(type)) or (not (target.setType(type)))):
		return false
	battle.add("-start", target, "typechange", type)

