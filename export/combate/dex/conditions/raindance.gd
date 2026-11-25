extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (raindance).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func duration_callback(battle, source = null, effect = null):
	if (null if JS.nullish(source) else source.hasItem("damprock")):
		return 8
	return 5

func on_weather_modify_damage(battle, damage = null, attacker = null, defender = null, move = null):
	if (not JS.seq(defender.effectiveWeather(), "raindance")):
		return null
	if (JS.getp(move, "type") == "Water"):
		battle.debug("rain water boost")
		return battle.chainModify(1.5)
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("rain fire suppress")
		return battle.chainModify(0.5)

func on_field_start(battle, field = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Ability"):
		if (JS.to_num(battle.gen) <= 5):
			JS.setp(battle.effectState, "duration", 0)
		battle.add("-weather", "RainDance", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))
	else:
		battle.add("-weather", "RainDance")

func on_field_residual(battle):
	battle.add("-weather", "RainDance", "[upkeep]")
	battle.eachEvent("Weather")

func on_field_end(battle):
	battle.add("-weather", "none")

