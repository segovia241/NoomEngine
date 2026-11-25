extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (skydrop).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_move(battle, move = null, source = null):
	if not (JS.truthy(JS.getp(source.volatiles, "skydrop"))):
		JS.setp(move, "accuracy", true)
		JS.del(JS.getp(move, "flags"), "contact")

func on_move_fail(battle, target = null, source = null):
	if JS.seq((null if JS.nullish(JS.getp(source.volatiles, "twoturnmove")) else JS.getp(JS.getp(source.volatiles, "twoturnmove"), "duration")), 1):
		source.removeVolatile("skydrop")
		source.removeVolatile("twoturnmove")
		if JS.seq(target, JS.getp(battle.effectState, "target")):
			battle.add("-end", target, "Sky Drop", "[interrupt]")

func on_try(battle, source = null, target = null):
	return (not target.fainted)

func on_try_hit(battle, target = null, source = null, move = null):
	if source.removeVolatile(JS.getp(move, "id")):
		if (not JS.seq(target, JS.getp(JS.getp(source.volatiles, "twoturnmove"), "source"))):
			return false
		if target.hasType("Flying"):
			battle.add("-immune", target)
			return JS.NULL
	else:
		if ((JS.truthy(JS.getp(target.volatiles, "substitute"))) or (target.isAlly(source))):
			return false
		if (target.getWeight() >= 2000):
			battle.add("-fail", target, "move: Sky Drop", "[heavy]")
			return JS.NULL
		battle.add("-prepare", source, JS.getp(move, "name"), target)
		source.addVolatile("twoturnmove", target)
		return JS.NULL

func on_hit(battle, target = null, source = null):
	if JS.truthy(target.hp):
		battle.add("-end", target, "Sky Drop")

func condition__on_any_drag_out(battle, pokemon = null):
	if ((JS.seq(pokemon, JS.getp(battle.effectState, "target"))) or (JS.seq(pokemon, JS.getp(battle.effectState, "source")))):
		return false

func condition__on_foe_trap_pokemon(battle, defender = null):
	if (not JS.seq(defender, JS.getp(battle.effectState, "source"))):
		return null
	defender.trapped = true

func condition__on_foe_before_move(battle, attacker = null, defender = null, move = null):
	if JS.seq(attacker, JS.getp(battle.effectState, "source")):
		attacker.activeMoveActions = JS.to_num(attacker.activeMoveActions) - 1
		battle.debug("Sky drop nullifying.")
		return JS.NULL

func condition__on_redirect_target(battle, target = null, source = null, source2 = null):
	if (not JS.seq(source, JS.getp(battle.effectState, "target"))):
		return null
	if JS.truthy(JS.getp(JS.getp(battle.effectState, "source"), "fainted")):
		return null
	return JS.getp(battle.effectState, "source")

func condition__on_any_invulnerability(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, JS.getp(battle.effectState, "target")))) and ((not JS.seq(target, JS.getp(battle.effectState, "source"))))):
		return null
	if ((JS.seq(source, JS.getp(battle.effectState, "target"))) and (JS.seq(target, JS.getp(battle.effectState, "source")))):
		return null
	if JS.includes(["gust", "twister", "skyuppercut", "thunder", "hurricane", "smackdown", "thousandarrows"], JS.getp(move, "id")):
		return null
	return false

func condition__on_any_base_power(battle, basePower = null, target = null, source = null, move = null):
	if (((not JS.seq(target, JS.getp(battle.effectState, "target")))) and ((not JS.seq(target, JS.getp(battle.effectState, "source"))))):
		return null
	if ((JS.seq(source, JS.getp(battle.effectState, "target"))) and (JS.seq(target, JS.getp(battle.effectState, "source")))):
		return null
	if ((JS.seq(JS.getp(move, "id"), "gust")) or (JS.seq(JS.getp(move, "id"), "twister"))):
		battle.debug("BP doubled on midair target")
		return battle.chainModify(2)

func condition__on_faint(battle, target = null):
	if ((JS.truthy(JS.getp(target.volatiles, "skydrop"))) and (JS.truthy(JS.getp(JS.getp(target.volatiles, "twoturnmove"), "source")))):
		battle.add("-end", JS.getp(JS.getp(target.volatiles, "twoturnmove"), "source"), "Sky Drop", "[interrupt]")

