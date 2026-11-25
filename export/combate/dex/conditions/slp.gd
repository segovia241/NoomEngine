extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (slp).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, target = null, source = null, sourceEffect = null):
	if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Ability"):
		battle.add("-status", target, "slp", ("[from] ability: " + JS.getp(sourceEffect, "name")), ("[of] " + JS.string(source)))
	elif ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")) == "Move"):
		battle.add("-status", target, "slp", ("[from] move: " + JS.getp(sourceEffect, "name")))
	else:
		battle.add("-status", target, "slp")
	JS.setp(battle.effectState, "startTime", battle.random(2, 5))
	JS.setp(battle.effectState, "time", JS.getp(battle.effectState, "startTime"))
	if target.removeVolatile("nightmare"):
		battle.add("-end", target, "Nightmare", "[silent]")

func on_before_move(battle, pokemon = null, target = null, move = null):
	if pokemon.hasAbility("earlybird"):
		JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	JS.setp(pokemon.statusState, "time", JS.to_num(JS.getp(pokemon.statusState, "time")) - 1)
	if (JS.to_num(JS.getp(pokemon.statusState, "time")) <= 0):
		pokemon.cureStatus()
		return null
	battle.add("cant", pokemon, "slp")
	if JS.getp(move, "sleepUsable"):
		return null
	return false

