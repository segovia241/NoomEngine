extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (helpinghand).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if ((not (target.newlySwitched)) and (not (JS.truthy(battle.queue.willMove(target))))):
		return false

func condition__on_start(battle, target = null, source = null):
	JS.setp(battle.effectState, "multiplier", 1.5)
	battle.add("-singleturn", target, "Helping Hand", ("[of] " + JS.string(source)))

func condition__on_restart(battle, target = null, source = null):
	JS.setp(battle.effectState, "multiplier", JS.to_num(JS.getp(battle.effectState, "multiplier")) * 1.5)
	battle.add("-singleturn", target, "Helping Hand", ("[of] " + JS.string(source)))

func condition__on_base_power(battle, basePower = null):
	battle.debug(("Boosting from Helping Hand: " + JS.string(JS.getp(battle.effectState, "multiplier"))))
	return battle.chainModify(JS.getp(battle.effectState, "multiplier"))

