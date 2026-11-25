extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (sparklyswirl).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func self__on_hit(battle, pokemon = null, source = null, move = null):
	battle.add("-activate", source, "move: Aromatherapy")
	var _it1 = source.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(ally, source))) and (((JS.truthy(JS.getp(ally.volatiles, "substitute"))) and (not (JS.getp(move, "infiltrates")))))):
			continue
		ally.cureStatus()

