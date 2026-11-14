extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (orichalcumpulse).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if battle.field.setWeather("sunnyday"):
		battle.add("-activate", pokemon, "Orichalcum Pulse", "[source]")
	elif battle.field.isWeather("sunnyday"):
		battle.add("-activate", pokemon, "ability: Orichalcum Pulse")

func on_modify_atk(battle, atk = null, pokemon = null):
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		battle.debug("Orichalcum boost")
		return battle.chainModify([5461, 4096])

