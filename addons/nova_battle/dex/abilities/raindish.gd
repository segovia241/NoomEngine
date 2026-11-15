extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (raindish).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_weather(battle, target = null, source = null, effect = null):
	if (not JS.seq(target.effectiveWeather(), JS.getp(effect, "id"))):
		return null
	if ((JS.seq(JS.getp(effect, "id"), "raindance")) or (JS.seq(JS.getp(effect, "id"), "primordialsea"))):
		battle.heal(JS.div(target.baseMaxhp, 16))

