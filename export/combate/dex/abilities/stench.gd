extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (stench).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null):
	if (not (JS.getp(move, "category") == "Status")):
		battle.debug("Adding Stench flinch")
		if not (JS.truthy(JS.getp(move, "secondaries"))):
			JS.setp(move, "secondaries", [])
		var _it1 = JS.getp(move, "secondaries")
		var _i2 = 0
		while _i2 < _it1.size():
			var secondary = _it1[_i2]
			_i2 += 1
			if JS.seq(JS.getp(secondary, "volatileStatus"), "flinch"):
				return null
		JS.getp(move, "secondaries").append({"chance": 10, "volatileStatus": "flinch"})

