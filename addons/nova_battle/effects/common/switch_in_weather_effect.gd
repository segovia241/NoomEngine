class_name SwitchInWeatherEffect
extends BattleEffect
## Al entrar en combate pone un clima o terreno (onStart).
##   Drought:        weather "sunnyday"
##   Electric Surge: terrain "electricterrain"

@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "sunnyday,raindance,sandstorm,snowscape,hail") var weather: String = ""
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "electricterrain,grassyterrain,mistyterrain,psychicterrain") var terrain: String = ""


func on_start(battle, _source) -> Variant:
	if not weather.is_empty():
		battle.field.set_weather(weather)
	if not terrain.is_empty():
		battle.field.set_terrain(terrain)
	return null
