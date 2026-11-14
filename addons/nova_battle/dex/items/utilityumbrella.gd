extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (utilityumbrella).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if not (pokemon.ignoringItem()):
		return null
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)

func on_update(battle, pokemon = null):
	if not (JS.truthy(JS.getp(battle.effectState, "inactive"))):
		return null
	JS.setp(battle.effectState, "inactive", false)
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)

func on_end(battle, pokemon = null):
	if JS.includes(["sunnyday", "raindance", "desolateland", "primordialsea"], battle.field.effectiveWeather()):
		battle.runEvent("WeatherChange", pokemon, pokemon, battle.effect)
	JS.setp(battle.effectState, "inactive", true)

