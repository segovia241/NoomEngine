extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (sunnyday).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("heatrock")):
		return 8
	return 5

func on_weather_modify_damage(battle, damage = null, attacker = null, defender = null, move = null):
	if ((JS.seq(JS.getp(move, "id"), "hydrosteam")) and (JS.seq(attacker.effectiveWeather(), "sunnyday"))):
		battle.debug("Sunny Day Hydro Steam boost")
		return battle.chainModify(1.5)
	if (not JS.seq(defender.effectiveWeather(), "sunnyday")):
		return null
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Sunny Day fire boost")
		return battle.chainModify(1.5)
	if (JS.getp(move, "type") == "Water"):
		battle.debug("Sunny Day water suppress")
		return battle.chainModify(0.5)

func on_field_start(this_battle, battle = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		if (JS.to_num(this_battle.gen) <= 5):
			JS.setp(this_battle.effectState, "duration", 0)
		this_battle.add("-weather", "SunnyDay", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		this_battle.add("-weather", "SunnyDay")

func on_immunity(battle, type = null, pokemon = null):
	if (not JS.seq(pokemon.effectiveWeather(), "sunnyday")):
		return null
	if (type == "frz"):
		return false

func on_field_residual(battle):
	battle.add("-weather", "SunnyDay", "[upkeep]")
	battle.eachEvent("Weather")

func on_field_end(battle):
	battle.add("-weather", "none")

