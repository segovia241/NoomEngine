extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (courtchange).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit_field(battle, target = null, source = null):
	var sideConditions = ["mist", "lightscreen", "reflect", "spikes", "safeguard", "tailwind", "toxicspikes", "stealthrock", "waterpledge", "firepledge", "grasspledge", "stickyweb", "auroraveil", "luckychant", "gmaxsteelsurge", "gmaxcannonade", "gmaxvinelash", "gmaxwildfire", "gmaxvolcalith"]
	var success = false
	if (battle.gameType == "freeforall"):
		var sides = [JS.getp(battle.sides, 0), JS.getp(battle.sides, 3), JS.getp(battle.sides, 1), JS.getp(battle.sides, 2)]
		var temp = {"0": {}, "1": {}, "2": {}, "3": {}}
		var _it1 = sides
		var _i2 = 0
		while _i2 < _it1.size():
			var side = _it1[_i2]
			_i2 += 1
			for _k3 in JS.keys(side.sideConditions):
				var id = _k3
				if not (JS.includes(sideConditions, id)):
					continue
				JS.setp(JS.getp(temp, side.n), id, JS.getp(side.sideConditions, id))
				JS.del(side.sideConditions, id)
				success = true
		var i = 0
		while (i < 4):
			var sourceSideConditions = JS.getp(temp, JS.getp(sides, i).n)
			var targetSide = JS.getp(sides, JS.mod(((i + 1)), 4))
			for _k4 in JS.keys(sourceSideConditions):
				var id_2 = _k4
				JS.setp(targetSide.sideConditions, id_2, JS.getp(sourceSideConditions, id_2))
				JS.setp(JS.getp(targetSide.sideConditions, id_2), "target", targetSide)
			i = i + 1
	else:
		var sourceSideConditions_2 = source.side.sideConditions
		var targetSideConditions = source.side.foe.sideConditions
		var sourceTemp = {}
		var targetTemp = {}
		for _k5 in JS.keys(sourceSideConditions_2):
			var id_3 = _k5
			if not (JS.includes(sideConditions, id_3)):
				continue
			JS.setp(sourceTemp, id_3, JS.getp(sourceSideConditions_2, id_3))
			JS.del(sourceSideConditions_2, id_3)
			success = true
		for _k6 in JS.keys(targetSideConditions):
			var id_4 = _k6
			if not (JS.includes(sideConditions, id_4)):
				continue
			JS.setp(targetTemp, id_4, JS.getp(targetSideConditions, id_4))
			JS.del(targetSideConditions, id_4)
			success = true
		for _k7 in JS.keys(sourceTemp):
			var id_5 = _k7
			JS.setp(targetSideConditions, id_5, JS.getp(sourceTemp, id_5))
			JS.setp(JS.getp(targetSideConditions, id_5), "target", source.side.foe)
		for _k8 in JS.keys(targetTemp):
			var id_6 = _k8
			JS.setp(sourceSideConditions_2, id_6, JS.getp(targetTemp, id_6))
			JS.setp(JS.getp(sourceSideConditions_2, id_6), "target", source.side)
	if not (success):
		return false
	battle.add("-swapsideconditions")
	battle.add("-activate", source, "move: Court Change")

