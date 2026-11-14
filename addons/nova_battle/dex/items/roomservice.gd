extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (roomservice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if ((not (pokemon.ignoringItem())) and (battle.field.getPseudoWeather("trickroom"))):
		pokemon.useItem()

func on_any_pseudo_weather_change(battle):
	var pokemon = JS.getp(battle.effectState, "target")
	if battle.field.getPseudoWeather("trickroom"):
		JS.call_method(pokemon, "useItem", [pokemon])

