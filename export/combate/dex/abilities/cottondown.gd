extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (cottondown).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	var activated = false
	var _it1 = battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((JS.seq(pokemon, target)) or (pokemon.fainted)):
			continue
		if not (activated):
			battle.add("-ability", target, "Cotton Down")
			activated = true
		battle.boost({"spe": -1}, pokemon, target, JS.NULL, true)

