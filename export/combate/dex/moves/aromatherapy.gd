extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (aromatherapy).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_hit(battle, target = null, source = null, move = null):
	battle.add("-activate", source, "move: Aromatherapy")
	var success = false
	var allies = ([] + JS.iter(target.side.pokemon) + JS.iter(((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon) if JS.truthy((null if JS.nullish(target.side.allySide) else target.side.allySide.pokemon)) else [])))
	var _it1 = allies
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		if (((not JS.seq(ally, source))) and (not (battle.suppressingAbility(ally)))):
			if ally.hasAbility("sapsipper"):
				battle.add("-immune", ally, "[from] ability: Sap Sipper")
				continue
			if ally.hasAbility("goodasgold"):
				battle.add("-immune", ally, "[from] ability: Good as Gold")
				continue
			if ((JS.truthy(JS.getp(ally.volatiles, "substitute"))) and (not (JS.getp(move, "infiltrates")))):
				continue
		if ally.cureStatus():
			success = true
	return success

