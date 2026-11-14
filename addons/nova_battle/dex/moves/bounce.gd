extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (bounce).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

func condition__on_invulnerability(battle, target = null, source = null, move = null):
	if JS.includes(["gust", "twister", "skyuppercut", "thunder", "hurricane", "smackdown", "thousandarrows"], JS.getp(move, "id")):
		return null
	return false

func condition__on_source_base_power(battle, basePower = null, target = null, source = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "gust")) or (JS.seq(JS.getp(move, "id"), "twister"))):
		return battle.chainModify(2)

