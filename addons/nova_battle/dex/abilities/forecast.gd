extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (forecast).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.singleEvent("WeatherChange", battle.effect, battle.effectState, pokemon)

func on_weather_change(battle, pokemon = null):
	if (((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Castform"))) or (pokemon.transformed)):
		return null
	var forme = JS.NULL
	var _sw1 = pokemon.effectiveWeather()
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "desolateland"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformsunny")):
			forme = "Castform-Sunny"
	elif JS.seq(_sw1, "raindance") or JS.seq(_sw1, "primordialsea"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformrainy")):
			forme = "Castform-Rainy"
	elif JS.seq(_sw1, "hail") or JS.seq(_sw1, "snowscape"):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castformsnowy")):
			forme = "Castform-Snowy"
	else:
		if (not JS.seq(JS.getp(pokemon.species, "id"), "castform")):
			forme = "Castform"
	if ((pokemon.isActive) and (forme)):
		pokemon.formeChange(forme, battle.effect, false, "0", "[msg]")

