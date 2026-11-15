extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (telekinesis).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try(battle, source = null, target = null, move = null):
	if battle.field.getPseudoWeather("Gravity"):
		battle.attrLastMove("[still]")
		battle.add("cant", source, "move: Gravity", move)
		return JS.NULL

func condition__on_start(battle, target = null):
	if ((JS.includes(["Diglett", "Dugtrio", "Palossand", "Sandygast"], JS.getp(target.baseSpecies, "baseSpecies"))) or ((JS.getp(target.baseSpecies, "name") == "Gengar-Mega"))):
		battle.add("-immune", target)
		return JS.NULL
	if ((JS.truthy(JS.getp(target.volatiles, "smackdown"))) or (JS.truthy(JS.getp(target.volatiles, "ingrain")))):
		return false
	battle.add("-start", target, "Telekinesis")

func condition__on_accuracy(battle, accuracy = null, target = null, source = null, move = null):
	if ((JS.truthy(move)) and (not (JS.getp(move, "ohko")))):
		return true

func condition__on_immunity(battle, type = null):
	if (type == "Ground"):
		return false

func condition__on_update(battle, pokemon = null):
	if (JS.getp(pokemon.baseSpecies, "name") == "Gengar-Mega"):
		JS.del(pokemon.volatiles, "telekinesis")
		battle.add("-end", pokemon, "Telekinesis", "[silent]")

func condition__on_end(battle, target = null):
	battle.add("-end", target, "Telekinesis")

