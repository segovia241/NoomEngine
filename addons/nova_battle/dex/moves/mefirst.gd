extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (mefirst).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, pokemon = null):
	var action = battle.queue.willMove(target)
	if not (JS.truthy(action)):
		return false
	var move = battle.dex.getActiveMove(JS.getp(JS.getp(action, "move"), "id"))
	if ((((JS.getp(action, "zmove")) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
		return false
	if JS.truthy(JS.getp(target.volatiles, "mustrecharge")):
		return false
	if (((JS.getp(move, "category") == "Status")) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failmefirst")))):
		return false
	pokemon.addVolatile("mefirst")
	battle.actions.useMove(move, pokemon, {"target": target})
	return JS.NULL

func condition__on_base_power(battle, basePower = null):
	return battle.chainModify(1.5)

