extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (uproar).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	var activeTeam = target.side.activeTeam()
	var foeActiveTeam = target.side.foe.activeTeam()
	var _it1 = JS.iter(JS.entries_of(activeTeam))
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var i = JS.getp(_t3, 0)
		var allyActive = JS.getp(_t3, 1)
		_i2 += 1
		if JS.seq((null if JS.nullish(allyActive) else allyActive.status), "slp"):
			allyActive.cureStatus()
		var foeActive = JS.getp(foeActiveTeam, i)
		if JS.seq((null if JS.nullish(foeActive) else foeActive.status), "slp"):
			foeActive.cureStatus()

func condition__on_start(battle, target = null):
	battle.add("-start", target, "Uproar")

func condition__on_residual(battle, target = null):
	if JS.truthy(JS.getp(target.volatiles, "throatchop")):
		target.removeVolatile("uproar")
		return null
	if JS.seq((null if JS.nullish(target.lastMove) else JS.getp(target.lastMove, "id")), "struggle"):
		JS.del(target.volatiles, "uproar")
	battle.add("-start", target, "Uproar", "[upkeep]")

func condition__on_end(battle, target = null):
	battle.add("-end", target, "Uproar")

func condition__on_any_set_status(battle, status = null, pokemon = null):
	if JS.seq(JS.getp(status, "id"), "slp"):
		if JS.seq(pokemon, JS.getp(battle.effectState, "target")):
			battle.add("-fail", pokemon, "slp", "[from] Uproar", "[msg]")
		else:
			battle.add("-fail", pokemon, "slp", "[from] Uproar")
		return JS.NULL

