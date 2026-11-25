extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (voltabsorb).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and ((JS.getp(move, "type") == "Electric"))):
		if not (JS.truthy(battle.heal(JS.div(target.baseMaxhp, 4)))):
			battle.add("-immune", target, "[from] ability: Volt Absorb")
		return JS.NULL

