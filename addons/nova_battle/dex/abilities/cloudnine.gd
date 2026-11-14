extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (cloudnine).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_switch_in(battle, pokemon = null):
	battle.add("-ability", pokemon, "Cloud Nine")
	JS.call_fn((JS.getp((battle.effect), "onStart")), battle, [pokemon])

func on_start(battle, pokemon = null):
	JS.setp(pokemon.abilityState, "ending", false)
	battle.eachEvent("WeatherChange", battle.effect)

func on_end(battle, pokemon = null):
	JS.setp(JS.getp(pokemon, "abilityState"), "ending", true)
	battle.eachEvent("WeatherChange", battle.effect)

