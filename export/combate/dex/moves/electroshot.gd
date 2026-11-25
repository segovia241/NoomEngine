extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (electroshot).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	battle.boost({"spa": 1}, attacker, attacker, move)
	if JS.includes(["raindance", "primordialsea"], attacker.effectiveWeather()):
		battle.attrLastMove("[still]")
		battle.addMove("-anim", attacker, JS.getp(move, "name"), defender)
		return null
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

