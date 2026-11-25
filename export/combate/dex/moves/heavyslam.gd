extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (heavyslam).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null):
	var targetWeight = target.getWeight()
	var pokemonWeight = pokemon.getWeight()
	var bp = null
	if (pokemonWeight >= (targetWeight * 5)):
		bp = 120
	elif (pokemonWeight >= (targetWeight * 4)):
		bp = 100
	elif (pokemonWeight >= (targetWeight * 3)):
		bp = 80
	elif (pokemonWeight >= (targetWeight * 2)):
		bp = 60
	else:
		bp = 40
	battle.debug(("BP: " + JS.string(bp)))
	return bp

func on_try_hit(battle, target = null, pokemon = null, move = null):
	if JS.truthy(JS.getp(target.volatiles, "dynamax")):
		battle.add("-fail", pokemon, "Dynamax")
		battle.attrLastMove("[still]")
		return JS.NULL

