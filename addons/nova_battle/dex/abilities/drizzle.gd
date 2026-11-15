extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (drizzle).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, source = null):
	if ((JS.seq(JS.getp(source.species, "id"), "kyogre")) and (JS.seq(source.item, "blueorb"))):
		return null
	battle.field.setWeather("raindance")

