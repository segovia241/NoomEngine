extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (icebody).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_weather(battle, target = null, source = null, effect = null):
	if ((JS.seq(JS.getp(effect, "id"), "hail")) or (JS.seq(JS.getp(effect, "id"), "snowscape"))):
		battle.heal(JS.div(target.baseMaxhp, 16))

func on_immunity(battle, type = null, pokemon = null):
	if (type == "hail"):
		return false

