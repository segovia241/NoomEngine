extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (snowscape).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("icyrock")):
		return 8
	return 5

func on_modify_def(battle, def = null, pokemon = null):
	if ((pokemon.hasType("Ice")) and (JS.seq(pokemon.effectiveWeather(), "snowscape"))):
		return battle.modify(def, 1.5)

func on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		if (JS.to_num(battle.gen) <= 5):
			JS.setp(battle.effectState, "duration", 0)
		battle.add("-weather", "Snowscape", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-weather", "Snowscape")

func on_field_residual(battle):
	battle.add("-weather", "Snowscape", "[upkeep]")
	if battle.field.isWeather("snowscape"):
		battle.eachEvent("Weather")

func on_field_end(battle):
	battle.add("-weather", "none")

