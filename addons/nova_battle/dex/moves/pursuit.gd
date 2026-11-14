extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (pursuit).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if ((target.beingCalledBack) or (JS.truthy(target.switchFlag))):
		battle.debug("Pursuit damage boost")
		return (JS.getp(move, "basePower") * 2)
	return JS.getp(move, "basePower")

func before_turn_callback(battle, pokemon = null, target = null):
	pokemon.addVolatile("pursuit", pokemon, battle.dex.getActiveMove("pursuit"))

func on_modify_move(battle, move = null, source = null, target = null):
	if (((null if JS.nullish(target) else target.beingCalledBack)) or (JS.truthy((null if JS.nullish(target) else target.switchFlag)))):
		JS.setp(move, "accuracy", true)
		JS.setp(move, "tracksTarget", true)

func condition__on_foe_before_switch_out(battle, pokemon = null):
	var source = JS.getp(battle.effectState, "source")
	battle.debug("Pursuit start")
	if ((((((not (source.isAdjacent(pokemon))) or (not (JS.truthy(source.hp))))) or (((JS.truthy(JS.getp(source.volatiles, "encore"))) and ((not JS.seq(JS.getp(JS.getp(source.volatiles, "encore"), "move"), "pursuit"))))))) or (not (battle.queue.cancelMove(source)))):
		return null
	if not (pokemon.pursuitActivated):
		battle.add("-activate", pokemon, "move: Pursuit")
		pokemon.pursuitActivated = true
	if ((((source.canMegaEvo) or (source.canUltraBurst))) or (source.canTerastallize)):
		var _it1 = JS.iter(battle.queue.entries())
		var _i2 = 0
		while _i2 < _it1.size():
			var _t3 = _it1[_i2]
			var actionIndex = JS.getp(_t3, 0)
			var action = JS.getp(_t3, 1)
			_i2 += 1
			if JS.seq(JS.getp(action, "pokemon"), source):
				if (JS.getp(action, "choice") == "megaEvo"):
					battle.actions.runMegaEvo(source)
				elif (JS.getp(action, "choice") == "terastallize"):
					battle.actions.terastallize(source)
				else:
					continue
				JS.splice(battle.queue.list, actionIndex, 1, [])
				break
	pokemon.removeVolatile("destinybond")
	battle.actions.runMove("pursuit", source, source.getLocOf(pokemon), {"sourceEffect": JS.getp(battle.effectState, "sourceEffect")})

