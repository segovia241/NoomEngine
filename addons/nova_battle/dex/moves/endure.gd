extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (endure).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_prepare_hit(battle, pokemon = null):
	var _t1 = (not not (JS.truthy(battle.queue.willAct())))
	return (battle.runEvent("StallMove", pokemon) if (_t1) else _t1)

func on_hit(battle, pokemon = null):
	pokemon.addVolatile("stall")

func condition__on_start(battle, target = null):
	battle.add("-singleturn", target, "move: Endure")

func condition__on_damage(battle, damage = null, target = null, source = null, effect = null):
	if ((((null if JS.nullish(effect) else JS.getp(effect, "effectType")) == "Move")) and ((damage >= JS.to_num(target.hp)))):
		battle.add("-activate", target, "move: Endure")
		return (target.hp - 1)

