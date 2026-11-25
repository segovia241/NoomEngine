extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (protosynthesis).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	battle.singleEvent("WeatherChange", battle.effect, battle.effectState, pokemon)

func on_weather_change(battle, pokemon = null):
	if battle.field.isWeather("sunnyday"):
		pokemon.addVolatile("protosynthesis")
	elif ((not (JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "protosynthesis")) else JS.getp(JS.getp(pokemon.volatiles, "protosynthesis"), "fromBooster"))))) and (not (battle.field.isWeather("sunnyday")))):
		pokemon.removeVolatile("protosynthesis")

func on_end(battle, pokemon = null):
	JS.del(JS.getp(pokemon, "volatiles"), "protosynthesis")
	battle.add("-end", pokemon, "Protosynthesis", "[silent]")

func condition__on_start(battle, pokemon = null, source = null, effect = null):
	if ((null if JS.nullish(effect) else JS.getp(effect, "name")) == "Booster Energy"):
		JS.setp(battle.effectState, "fromBooster", true)
		battle.add("-activate", pokemon, "ability: Protosynthesis", "[fromitem]")
	else:
		battle.add("-activate", pokemon, "ability: Protosynthesis")
	JS.setp(battle.effectState, "bestStat", pokemon.getBestStat(false, true))
	battle.add("-start", pokemon, ("protosynthesis" + JS.string(JS.getp(battle.effectState, "bestStat"))))

func condition__on_modify_atk(battle, atk = null, pokemon = null):
	if (((not JS.seq(JS.getp(battle.effectState, "bestStat"), "atk"))) or (pokemon.ignoringAbility())):
		return null
	battle.debug("Protosynthesis atk boost")
	return battle.chainModify([5325, 4096])

func condition__on_modify_def(battle, def = null, pokemon = null):
	if (((not JS.seq(JS.getp(battle.effectState, "bestStat"), "def"))) or (pokemon.ignoringAbility())):
		return null
	battle.debug("Protosynthesis def boost")
	return battle.chainModify([5325, 4096])

func condition__on_modify_sp_a(battle, spa = null, pokemon = null):
	if (((not JS.seq(JS.getp(battle.effectState, "bestStat"), "spa"))) or (pokemon.ignoringAbility())):
		return null
	battle.debug("Protosynthesis spa boost")
	return battle.chainModify([5325, 4096])

func condition__on_modify_sp_d(battle, spd = null, pokemon = null):
	if (((not JS.seq(JS.getp(battle.effectState, "bestStat"), "spd"))) or (pokemon.ignoringAbility())):
		return null
	battle.debug("Protosynthesis spd boost")
	return battle.chainModify([5325, 4096])

func condition__on_modify_spe(battle, spe = null, pokemon = null):
	if (((not JS.seq(JS.getp(battle.effectState, "bestStat"), "spe"))) or (pokemon.ignoringAbility())):
		return null
	battle.debug("Protosynthesis spe boost")
	return battle.chainModify(1.5)

func condition__on_end(battle, pokemon = null):
	battle.add("-end", pokemon, "Protosynthesis")

