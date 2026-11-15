extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (iceface).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if ((battle.field.isWeather(["hail", "snowscape"])) and (JS.seq(JS.getp(pokemon.species, "id"), "eiscuenoice"))):
		battle.add("-activate", pokemon, "ability: Ice Face")
		JS.setp(battle.effectState, "busted", false)
		pokemon.formeChange("Eiscue", battle.effect, true)

func on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and ((JS.getp(effect, "category") == "Physical")))) and (JS.seq(JS.getp(target.species, "id"), "eiscue"))):
		battle.add("-activate", target, "ability: Ice Face")
		JS.setp(battle.effectState, "busted", true)
		return 0

func on_critical_hit(battle, target = null, type = null, move = null):
	if not (target):
		return null
	if (((not (JS.getp(move, "category") == "Physical"))) or ((not JS.seq(JS.getp(target.species, "id"), "eiscue")))):
		return null
	if ((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (((JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub"))) or (JS.getp(move, "infiltrates")))))):
		return null
	if not (target.runImmunity(move)):
		return null
	return false

func on_effectiveness(battle, typeMod = null, target = null, type = null, move = null):
	if not (target):
		return null
	if (((not (JS.getp(move, "category") == "Physical"))) or ((not JS.seq(JS.getp(target.species, "id"), "eiscue")))):
		return null
	var hitSub = ((((JS.truthy(JS.getp(target.volatiles, "substitute"))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "bypasssub")))))) and (not (((JS.getp(move, "infiltrates")) and ((JS.to_num(battle.gen) >= 6))))))
	if hitSub:
		return null
	if not (target.runImmunity(move)):
		return null
	return 0

func on_update(battle, pokemon = null):
	if ((JS.seq(JS.getp(pokemon.species, "id"), "eiscue")) and (JS.truthy(JS.getp(battle.effectState, "busted")))):
		pokemon.formeChange("Eiscue-Noice", battle.effect, true)

func on_weather_change(battle, pokemon = null, source = null, sourceEffect = null):
	if (null if JS.nullish((sourceEffect)) else JS.getp((sourceEffect), "suppressWeather")):
		return null
	if not (JS.truthy(pokemon.hp)):
		return null
	if ((battle.field.isWeather(["hail", "snowscape"])) and (JS.seq(JS.getp(pokemon.species, "id"), "eiscuenoice"))):
		battle.add("-activate", pokemon, "ability: Ice Face")
		JS.setp(battle.effectState, "busted", false)
		pokemon.formeChange("Eiscue", battle.effect, true)

