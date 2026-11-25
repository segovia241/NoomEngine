extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (desolateland).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_move(battle, attacker = null, defender = null, move = null):
	if (((JS.getp(move, "type") == "Water")) and ((not (JS.getp(move, "category") == "Status")))):
		battle.debug("Desolate Land water suppress")
		battle.add("-fail", attacker, move, "[from] Desolate Land")
		battle.attrLastMove("[still]")
		return JS.NULL

func on_weather_modify_damage(battle, damage = null, attacker = null, defender = null, move = null):
	if (not JS.seq(defender.effectiveWeather(), "desolateland")):
		return null
	if (JS.getp(move, "type") == "Fire"):
		battle.debug("Desolate Land fire boost")
		return battle.chainModify(1.5)

func on_field_start(battle, field = null, source = null, effect = null):
	battle.add("-weather", "DesolateLand", ("[from] ability: " + JS.getp(effect, "name")), ("[of] " + JS.string(source)))

func on_immunity(battle, type = null, pokemon = null):
	if (not JS.seq(pokemon.effectiveWeather(), "desolateland")):
		return null
	if (type == "frz"):
		return false

func on_field_residual(battle):
	battle.add("-weather", "DesolateLand", "[upkeep]")
	battle.eachEvent("Weather")

func on_field_end(battle):
	battle.add("-weather", "none")

