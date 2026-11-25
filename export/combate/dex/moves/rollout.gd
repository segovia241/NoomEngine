extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (rollout).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var bp = JS.getp(move, "basePower")
	var rolloutData = JS.getp(pokemon.volatiles, "rollout")
	if JS.truthy((null if JS.nullish(rolloutData) else JS.getp(rolloutData, "hitCount"))):
		bp = bp * JS.num(pow(2, JS.getp(rolloutData, "contactHitCount")))
	if ((JS.truthy(rolloutData)) and ((not JS.seq(pokemon.status, "slp")))):
		JS.setp(rolloutData, "hitCount", JS.to_num(JS.getp(rolloutData, "hitCount")) + 1)
		JS.setp(rolloutData, "contactHitCount", JS.to_num(JS.getp(rolloutData, "contactHitCount")) + 1)
		if (JS.to_num(JS.getp(rolloutData, "hitCount")) < 5):
			JS.setp(rolloutData, "duration", 2)
	if JS.truthy(JS.getp(pokemon.volatiles, "defensecurl")):
		bp = bp * 2
	battle.debug(("BP: " + JS.string(bp)))
	return bp

func on_modify_move(battle, move = null, pokemon = null, target = null):
	if ((((JS.truthy(JS.getp(pokemon.volatiles, "rollout"))) or (JS.seq(pokemon.status, "slp")))) or (not (target))):
		return null
	pokemon.addVolatile("rollout")
	if JS.getp(move, "sourceEffect"):
		pokemon.lastMoveTargetLoc = pokemon.getLocOf(target)

func on_after_move(battle, source = null, target = null, move = null):
	var rolloutData = JS.getp(source.volatiles, "rollout")
	if ((JS.seq((null if JS.nullish(rolloutData) else JS.getp(rolloutData, "hitCount")), 5)) and ((JS.to_num(JS.getp(rolloutData, "contactHitCount")) < 5))):
		source.addVolatile("rolloutstorage")
		JS.setp(JS.getp(source.volatiles, "rolloutstorage"), "contactHitCount", JS.getp(rolloutData, "contactHitCount"))

func condition__on_start(battle):
	JS.setp(battle.effectState, "hitCount", 0)
	JS.setp(battle.effectState, "contactHitCount", 0)

func condition__on_residual(battle, target = null):
	if JS.seq((null if JS.nullish(target.lastMove) else JS.getp(target.lastMove, "id")), "struggle"):
		JS.del(target.volatiles, "rollout")

