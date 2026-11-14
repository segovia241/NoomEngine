extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (raindish).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_weather(battle, target = null, source = null, effect = null):
	if (not JS.seq(target.effectiveWeather(), effect.id)):
		return null
	if ((JS.seq(effect.id, "raindance")) or (JS.seq(effect.id, "primordialsea"))):
		battle.heal(JS.div(target.baseMaxhp, 16))

