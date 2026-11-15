extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (dive).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	if ((((attacker.hasAbility("gulpmissile")) and ((JS.getp(attacker.species, "name") == "Cramorant")))) and (not (attacker.transformed))):
		var forme = ("cramorantgorging" if (JS.to_num(attacker.hp) <= JS.div(attacker.maxhp, 2)) else "cramorantgulping")
		attacker.formeChange(forme, move)
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

func condition__on_immunity(battle, type = null, pokemon = null):
	if (((type == "sandstorm")) or ((type == "hail"))):
		return false

func condition__on_invulnerability(battle, target = null, source = null, move = null):
	if JS.includes(["surf", "whirlpool"], JS.getp(move, "id")):
		return null
	return false

func condition__on_source_modify_damage(battle, damage = null, source = null, target = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "surf")) or (JS.seq(JS.getp(move, "id"), "whirlpool"))):
		return battle.chainModify(2)

