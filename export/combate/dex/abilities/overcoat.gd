extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (overcoat).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_immunity(battle, type = null, pokemon = null):
	if (((((type == "sandstorm")) or ((type == "hail")))) or ((type == "powder"))):
		return false

func on_try_hit(battle, target = null, source = null, move = null):
	if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "powder"))) and ((not JS.seq(target, source))))) and (battle.dex.getImmunity("powder", target))):
		battle.add("-immune", target, "[from] ability: Overcoat")
		return JS.NULL

