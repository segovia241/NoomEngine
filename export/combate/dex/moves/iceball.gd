extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (iceball).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var bp = JS.getp(move, "basePower")
	var iceballData = JS.getp(pokemon.volatiles, "iceball")
	if JS.truthy((null if JS.nullish(iceballData) else JS.getp(iceballData, "hitCount"))):
		bp = bp * JS.num(pow(2, JS.getp(iceballData, "contactHitCount")))
	if ((JS.truthy(iceballData)) and ((not JS.seq(pokemon.status, "slp")))):
		JS.setp(iceballData, "hitCount", JS.to_num(JS.getp(iceballData, "hitCount")) + 1)
		JS.setp(iceballData, "contactHitCount", JS.to_num(JS.getp(iceballData, "contactHitCount")) + 1)
		if (JS.to_num(JS.getp(iceballData, "hitCount")) < 5):
			JS.setp(iceballData, "duration", 2)
	if JS.truthy(JS.getp(pokemon.volatiles, "defensecurl")):
		bp = bp * 2
	battle.debug(("BP: " + JS.string(bp)))
	return bp

func on_modify_move(battle, move = null, pokemon = null, target = null):
	if ((((JS.truthy(JS.getp(pokemon.volatiles, "iceball"))) or (JS.seq(pokemon.status, "slp")))) or (not (target))):
		return null
	pokemon.addVolatile("iceball")
	if JS.getp(move, "sourceEffect"):
		pokemon.lastMoveTargetLoc = pokemon.getLocOf(target)

func on_after_move(battle, source = null, target = null, move = null):
	var iceballData = JS.getp(source.volatiles, "iceball")
	if ((JS.seq((null if JS.nullish(iceballData) else JS.getp(iceballData, "hitCount")), 5)) and ((JS.to_num(JS.getp(iceballData, "contactHitCount")) < 5))):
		source.addVolatile("rolloutstorage")
		JS.setp(JS.getp(source.volatiles, "rolloutstorage"), "contactHitCount", JS.getp(iceballData, "contactHitCount"))

func condition__on_start(battle):
	JS.setp(battle.effectState, "hitCount", 0)
	JS.setp(battle.effectState, "contactHitCount", 0)

func condition__on_residual(battle, target = null):
	if JS.seq((null if JS.nullish(target.lastMove) else JS.getp(target.lastMove, "id")), "struggle"):
		JS.del(target.volatiles, "iceball")

