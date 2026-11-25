extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (magnetrise).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if ((JS.truthy(JS.getp(target.volatiles, "smackdown"))) or (JS.truthy(JS.getp(target.volatiles, "ingrain")))):
		return false
	if battle.field.getPseudoWeather("Gravity"):
		battle.add("cant", source, "move: Gravity", move)
		return JS.NULL

func condition__on_start(battle, target = null):
	battle.add("-start", target, "Magnet Rise")

func condition__on_immunity(battle, type = null):
	if (type == "Ground"):
		return false

func condition__on_end(battle, target = null):
	battle.add("-end", target, "Magnet Rise")

