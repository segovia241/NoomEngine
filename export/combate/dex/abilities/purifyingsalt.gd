extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (purifyingsalt).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Purifying Salt")
	return false

func on_try_add_volatile(battle, status = null, target = null):
	if JS.seq(JS.getp(status, "id"), "yawn"):
		battle.add("-immune", target, "[from] ability: Purifying Salt")
		return JS.NULL

func on_source_modify_atk(battle, atk = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Ghost"):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

func on_source_modify_sp_a(battle, spa = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Ghost"):
		battle.debug("Purifying Salt weaken")
		return battle.chainModify(0.5)

