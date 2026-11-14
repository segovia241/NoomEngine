extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (firepledge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, target = null, source = null, move = null):
	if JS.includes(["grasspledge", "waterpledge"], JS.getp(move, "sourceEffect")):
		battle.add("-combine")
		return 150
	return JS.getp(move, "basePower")

func on_prepare_hit(battle, target = null, source = null, move = null):
	var _it1 = battle.queue.list
	var _i2 = 0
	while _i2 < _it1.size():
		var action = _it1[_i2]
		_i2 += 1
		if ((((((((not (JS.truthy(JS.getp(action, "move")))) or (not ((null if JS.nullish(JS.getp(action, "pokemon")) else JS.getp(action, "pokemon").isActive))))) or (JS.getp(action, "pokemon").fainted))) or (JS.getp(action, "maxMove")))) or (JS.getp(action, "zmove"))):
			continue
		if ((JS.getp(action, "pokemon").isAlly(source)) and (JS.includes(["grasspledge", "waterpledge"], JS.getp(JS.getp(action, "move"), "id")))):
			battle.queue.prioritizeAction(action, move)
			battle.add("-waiting", source, JS.getp(action, "pokemon"))
			return JS.NULL

func on_modify_move(battle, move = null):
	if (JS.getp(move, "sourceEffect") == "waterpledge"):
		JS.setp(move, "type", "Water")
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "self", {"sideCondition": "waterpledge"})
	if (JS.getp(move, "sourceEffect") == "grasspledge"):
		JS.setp(move, "type", "Fire")
		JS.setp(move, "forceSTAB", true)
		JS.setp(move, "sideCondition", "firepledge")

func condition__on_side_start(battle, targetSide = null):
	battle.add("-sidestart", targetSide, "Fire Pledge")

func condition__on_residual(battle, pokemon = null):
	if not (pokemon.hasType("Fire")):
		battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon)

func condition__on_side_end(battle, targetSide = null):
	battle.add("-sideend", targetSide, "Fire Pledge")

