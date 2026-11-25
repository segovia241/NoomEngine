extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (primordialsea).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, source = null):
	battle.field.setWeather("primordialsea")

func on_any_set_weather(battle, target = null, source = null, weather = null):
	var strongWeathers = ["desolateland", "primordialsea", "deltastream"]
	if ((JS.seq(JS.getp(battle.field.getWeather(), "id"), "primordialsea")) and (not (JS.includes(strongWeathers, JS.getp(weather, "id"))))):
		return false

func on_end(battle, pokemon = null):
	if (not JS.seq(JS.getp(battle.field.weatherState, "source"), pokemon)):
		return null
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, pokemon):
			continue
		if target.hasAbility("primordialsea"):
			JS.setp(battle.field.weatherState, "source", target)
			return null
	battle.field.clearWeather()

