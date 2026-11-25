extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (solarblade).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	if JS.includes(["sunnyday", "desolateland"], attacker.effectiveWeather(null, true)):
		battle.attrLastMove("[still]")
		battle.addMove("-anim", attacker, JS.getp(move, "name"), defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

func on_base_power(battle, basePower = null, pokemon = null, target = null):
	var weakWeathers = ["raindance", "primordialsea", "sandstorm", "hail", "snowscape"]
	if JS.includes(weakWeathers, pokemon.effectiveWeather()):
		battle.debug("weakened by weather")
		return battle.chainModify(0.5)

