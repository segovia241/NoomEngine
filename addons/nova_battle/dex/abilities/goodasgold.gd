extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (goodasgold).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Status")) and ((not JS.seq(target, source)))):
		battle.add("-immune", target, "[from] ability: Good as Gold")
		return JS.NULL

