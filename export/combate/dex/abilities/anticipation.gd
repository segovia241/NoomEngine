extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (anticipation).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	var _it1 = pokemon.foes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		var _it3 = target.moveSlots
		var _i4 = 0
		while _i4 < _it3.size():
			var moveSlot = _it3[_i4]
			_i4 += 1
			var move = battle.dex.moves.get_(JS.getp(moveSlot, "move"))
			if (JS.getp(move, "category") == "Status"):
				continue
			var moveType = (target.hpType if JS.seq(JS.getp(move, "id"), "hiddenpower") else JS.getp(move, "type"))
			if ((((battle.dex.getImmunity(moveType, pokemon)) and ((battle.dex.getEffectiveness(moveType, pokemon) > 0)))) or (JS.getp(move, "ohko"))):
				battle.add("-ability", pokemon, "Anticipation")
				return null

