extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (sandstorm).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("smoothrock")):
		return 8
	return 5

func on_modify_sp_d(battle, spd = null, pokemon = null):
	if ((pokemon.hasType("Rock")) and (JS.seq(pokemon.effectiveWeather(), "sandstorm"))):
		return battle.modify(spd, 1.5)

func on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		if (JS.to_num(battle.gen) <= 5):
			JS.setp(battle.effectState, "duration", 0)
		battle.add("-weather", "Sandstorm", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-weather", "Sandstorm")

func on_field_residual(battle):
	battle.add("-weather", "Sandstorm", "[upkeep]")
	if battle.field.isWeather("sandstorm"):
		battle.eachEvent("Weather")

func on_weather(battle, target = null):
	battle.damage(JS.div(target.baseMaxhp, 16))

func on_field_end(battle):
	battle.add("-weather", "none")

