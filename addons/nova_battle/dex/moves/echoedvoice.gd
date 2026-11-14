extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (echoedvoice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var bp = JS.getp(move, "basePower")
	if JS.truthy(JS.getp(battle.field.pseudoWeather, "echoedvoice")):
		bp = (JS.getp(move, "basePower") * JS.to_num(JS.getp(JS.getp(battle.field.pseudoWeather, "echoedvoice"), "multiplier")))
	battle.debug(("BP: " + JS.string(JS.getp(move, "basePower"))))
	return bp

func on_try_move(battle):
	battle.field.addPseudoWeather("echoedvoice")

func condition__on_field_start(battle):
	JS.setp(battle.effectState, "multiplier", 1)

func condition__on_field_restart(battle):
	if (not JS.seq(JS.getp(battle.effectState, "duration"), 2)):
		JS.setp(battle.effectState, "duration", 2)
		if (JS.to_num(JS.getp(battle.effectState, "multiplier")) < 5):
			JS.setp(battle.effectState, "multiplier", JS.to_num(JS.getp(battle.effectState, "multiplier")) + 1)

