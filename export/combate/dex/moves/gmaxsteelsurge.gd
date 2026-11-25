extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gmaxsteelsurge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, source = null):
	var _it1 = source.side.foeSidesWithConditions()
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		side.addSideCondition("gmaxsteelsurge")

func condition__on_side_start(battle, side = null):
	battle.add("-sidestart", side, "move: G-Max Steelsurge")

func condition__on_switch_in(battle, pokemon = null):
	if pokemon.hasItem("heavydutyboots"):
		return null
	var steelHazard = battle.dex.getActiveMove("Stealth Rock")
	JS.setp(steelHazard, "type", "Steel")
	var typeMod = JS.call_fn(battle.clampIntRange, battle, [pokemon.runEffectiveness(steelHazard), -6, 6])
	battle.damage(JS.div((pokemon.maxhp * (JS.num(pow(2, typeMod)))), 8))

