extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (liquidvoice).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_modify_type(battle, move = null, pokemon = null):
	if ((JS.truthy(JS.getp(JS.getp(move, "flags"), "sound"))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "dynamax"))))):
		JS.setp(move, "type", "Water")

