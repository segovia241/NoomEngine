extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (smellingsalts).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if JS.seq(target.status, "par"):
		battle.debug("BP doubled on paralyzed target")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

func on_hit(battle, target = null):
	if JS.seq(target.status, "par"):
		target.cureStatus()

