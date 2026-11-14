extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (attract).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if ((not ((((pokemon.gender == "M")) and ((source.gender == "F"))))) and (not ((((pokemon.gender == "F")) and ((source.gender == "M")))))):
		battle.debug("incompatible gender")
		return false
	if not (JS.truthy(battle.runEvent("Attract", pokemon, source))):
		battle.debug("Attract event failed")
		return false
	if (JS.getp(effect, "name") == "Cute Charm"):
		battle.add("-start", pokemon, "Attract", "[from] ability: Cute Charm", ("[of] " + JS.string(source)))
	elif (JS.getp(effect, "name") == "Destiny Knot"):
		battle.add("-start", pokemon, "Attract", "[from] item: Destiny Knot", ("[of] " + JS.string(source)))
	else:
		battle.add("-start", pokemon, "Attract")

func condition__on_update(battle, pokemon = null):
	if ((((JS.truthy(JS.getp(battle.effectState, "source"))) and (not (JS.truthy(JS.getp(JS.getp(battle.effectState, "source"), "isActive")))))) and (JS.truthy(JS.getp(pokemon.volatiles, "attract")))):
		battle.debug(("Removing Attract volatile on " + JS.string(pokemon)))
		pokemon.removeVolatile("attract")

func condition__on_before_move(battle, pokemon = null, target = null, move = null):
	battle.add("-activate", pokemon, "move: Attract", ("[of] " + JS.string(JS.getp(battle.effectState, "source"))))
	if battle.randomChance(1, 2):
		battle.add("cant", pokemon, "Attract")
		return false

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Attract", "[silent]")

func on_try_immunity(battle, target = null, source = null):
	return (((((target.gender == "M")) and ((source.gender == "F")))) or ((((target.gender == "F")) and ((source.gender == "M")))))

