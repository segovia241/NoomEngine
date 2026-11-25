extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (solarpower).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_sp_a(battle, spa = null, pokemon = null):
	if JS.includes(["sunnyday", "desolateland"], pokemon.effectiveWeather()):
		return battle.chainModify(1.5)

func on_weather(battle, target = null, source = null, effect = null):
	if (not JS.seq(target.effectiveWeather(), JS.getp(effect, "id"))):
		return null
	if ((JS.seq(JS.getp(effect, "id"), "sunnyday")) or (JS.seq(JS.getp(effect, "id"), "desolateland"))):
		battle.damage(JS.div(target.baseMaxhp, 8), target, target)

