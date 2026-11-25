extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxwindrage).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var success = false
	var removeAll = ["spikes", "toxicspikes", "stealthrock", "stickyweb", "gmaxsteelsurge"]
	var removeTarget = ([] + ["reflect"] + ["lightscreen"] + ["auroraveil"] + ["safeguard"] + ["mist"] + JS.iter(removeAll))
	var _it1 = removeTarget
	var _i2 = 0
	while _i2 < _it1.size():
		var targetCondition = _it1[_i2]
		_i2 += 1
		if source.side.foe.removeSideCondition(targetCondition):
			if not (JS.includes(removeAll, targetCondition)):
				continue
			battle.add("-sideend", source.side.foe, JS.getp(battle.dex.conditions.get_(targetCondition), "name"), "[from] move: G-Max Wind Rage", ("[of] " + JS.string(source)))
			success = true
	var _it3 = removeAll
	var _i4 = 0
	while _i4 < _it3.size():
		var sideCondition = _it3[_i4]
		_i4 += 1
		if source.side.removeSideCondition(sideCondition):
			battle.add("-sideend", source.side, JS.getp(battle.dex.conditions.get_(sideCondition), "name"), "[from] move: G-Max Wind Rage", ("[of] " + JS.string(source)))
			success = true
	battle.field.clearTerrain()
	return success

