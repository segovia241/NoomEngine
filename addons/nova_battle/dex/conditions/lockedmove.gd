extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (lockedmove).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, target = null):
	if JS.seq(target.status, "slp"):
		JS.del(target.volatiles, "lockedmove")
	JS.setp(battle.effectState, "trueDuration", JS.to_num(JS.getp(battle.effectState, "trueDuration")) - 1)

func on_start(battle, target = null, source = null, effect = null):
	JS.setp(battle.effectState, "trueDuration", battle.random(2, 4))
	JS.setp(battle.effectState, "move", JS.getp(effect, "id"))

func on_restart(battle):
	if (JS.to_num(JS.getp(battle.effectState, "trueDuration")) >= 2):
		JS.setp(battle.effectState, "duration", 2)

func on_after_move(battle, pokemon = null):
	if JS.seq(JS.getp(battle.effectState, "duration"), 1):
		pokemon.removeVolatile("lockedmove")

func on_end(battle, target = null):
	if (JS.to_num(JS.getp(battle.effectState, "trueDuration")) > 1):
		return null
	target.addVolatile("confusion")

func on_lock_move(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.volatiles, "dynamax")):
		return null
	return JS.getp(battle.effectState, "move")

