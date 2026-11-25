extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (maxguard).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

func on_hit(battle, pokemon = null):
	pokemon.addVolatile("stall")

func condition__on_start(battle, target = null):
	battle.add("-singleturn", target, "Max Guard")

func condition__on_try_hit(battle, target = null, source = null, move = null):
	var bypassesMaxGuard = ["acupressure", "afteryou", "allyswitch", "aromatherapy", "aromaticmist", "coaching", "confide", "copycat", "curse", "decorate", "doomdesire", "feint", "futuresight", "gmaxoneblow", "gmaxrapidflow", "healbell", "holdhands", "howl", "junglehealing", "lifedew", "meanlook", "perishsong", "playnice", "powertrick", "roar", "roleplay", "tearfullook"]
	if JS.includes(bypassesMaxGuard, JS.getp(move, "id")):
		return null
	if JS.getp(move, "smartTarget"):
		JS.setp(move, "smartTarget", false)
	else:
		battle.add("-activate", target, "move: Max Guard")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return battle.NOT_FAIL

