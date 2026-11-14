extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (motordrive).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric"))):
		if not (JS.truthy(battle.boost({"spe": 1}))):
			battle.add("-immune", target, "[from] ability: Motor Drive")
		return JS.NULL

