extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (charge).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["Electromorphosis", "Wind Power"], JS.getp(effect, "name")))):
		battle.add("-start", pokemon, "Charge", JS.getp(battle.activeMove, "name"), ("[from] ability: " + JS.getp(effect, "name")))
	else:
		battle.add("-start", pokemon, "Charge")

func condition__on_restart(battle, pokemon = null, source = null, effect = null):
	if ((JS.truthy(effect)) and (JS.includes(["Electromorphosis", "Wind Power"], JS.getp(effect, "name")))):
		battle.add("-start", pokemon, "Charge", JS.getp(battle.activeMove, "name"), ("[from] ability: " + JS.getp(effect, "name")))
	else:
		battle.add("-start", pokemon, "Charge")

func condition__on_base_power(battle, basePower = null, attacker = null, defender = null, move = null):
	if (JS.getp(move, "type") == "Electric"):
		battle.debug("charge boost")
		return battle.chainModify(2)

func condition__on_move_aborted(battle, pokemon = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Electric")) and ((not JS.seq(JS.getp(move, "id"), "charge")))):
		pokemon.removeVolatile("charge")

func condition__on_after_move(battle, pokemon = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Electric")) and ((not JS.seq(JS.getp(move, "id"), "charge")))):
		pokemon.removeVolatile("charge")

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Charge", "[silent]")

