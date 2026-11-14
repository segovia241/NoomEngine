extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (telepathy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null, source = null, move = null):
	if (((((not JS.seq(target, source))) and (target.isAlly(source)))) and ((not (JS.getp(move, "category") == "Status")))):
		battle.add("-activate", target, "ability: Telepathy")
		return JS.NULL

