extends BattleItem
## GENERADO por ts2gd.js desde pokemon-showdown/data/items.ts (safetygoggles).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_immunity(battle, type = null, pokemon = null):
	if (((((type == "sandstorm")) or ((type == "hail")))) or ((type == "powder"))):
		return false

func on_try_hit(battle, pokemon = null, source = null, move = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "powder"))) and ((not JS.seq(pokemon, source))))) and (battle.dex.getImmunity("powder", pokemon))):
		battle.add("-activate", pokemon, "item: Safety Goggles", JS.getp(move, "name"))
		return JS.NULL

