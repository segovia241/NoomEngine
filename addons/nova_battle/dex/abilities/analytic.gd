extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (analytic).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_base_power(battle, basePower = null, pokemon = null):
	var boosted = true
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.seq(target, pokemon):
			continue
		if JS.truthy(battle.queue.willMove(target)):
			boosted = false
			break
	if boosted:
		battle.debug("Analytic boost")
		return battle.chainModify([5325, 4096])

