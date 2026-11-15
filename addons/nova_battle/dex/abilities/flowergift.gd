extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (flowergift).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.singleEvent("WeatherChange", battle.effect, battle.effectState, pokemon)

func on_weather_change(battle, pokemon = null):
	if ((((not (pokemon.isActive)) or ((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Cherrim"))))) or (pokemon.transformed)):
		return null
	if not (JS.truthy(pokemon.hp)):
		return null
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		if (not JS.seq(JS.getp(pokemon.species, "id"), "cherrimsunshine")):
			pokemon.formeChange("Cherrim-Sunshine", battle.effect, false, "0", "[msg]")
	else:
		if JS.seq(JS.getp(pokemon.species, "id"), "cherrimsunshine"):
			pokemon.formeChange("Cherrim", battle.effect, false, "0", "[msg]")

func on_ally_modify_atk(battle, atk = null, pokemon = null):
	if (not JS.seq(JS.getp(JS.getp(JS.getp(battle.effectState, "target"), "baseSpecies"), "baseSpecies"), "Cherrim")):
		return null
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

func on_ally_modify_sp_d(battle, spd = null, pokemon = null):
	if (not JS.seq(JS.getp(JS.getp(JS.getp(battle.effectState, "target"), "baseSpecies"), "baseSpecies"), "Cherrim")):
		return null
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

