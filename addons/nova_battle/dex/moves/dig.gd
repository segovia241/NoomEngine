extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (dig).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

func condition__on_immunity(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "hail"))):
		return false

func condition__on_invulnerability(battle, target = null, source = null, move = null):
	if JS.includes(["earthquake", "magnitude"], JS.getp(move, "id")):
		return null
	return false

func condition__on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "earthquake")) or (JS.seq(JS.getp(move, "id"), "magnitude"))):
		return battle.chainModify(2)

