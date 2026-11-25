extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (magician).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, source = null, target = null, move = null):
	if ((((((((((((not (JS.truthy(move))) or (JS.seq(source.switchFlag, true)))) or (not (JS.truthy(JS.getp(move, "hitTargets")))))) or (JS.truthy(source.item)))) or (JS.truthy(JS.getp(source.volatiles, "gem"))))) or (JS.seq(JS.getp(move, "id"), "fling")))) or ((JS.getp(move, "category") == "Status"))):
		return null
	var hitTargets = JS.getp(move, "hitTargets")
	battle.speedSort(hitTargets)
	var _it1 = hitTargets
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if (not JS.seq(pokemon, source)):
			var yourItem = pokemon.takeItem(source)
			if not (yourItem):
				continue
			if not (source.setItem(yourItem)):
				pokemon.item = JS.getp(yourItem, "id")
				continue
			battle.add("-item", source, yourItem, "[from] ability: Magician", ("[of] " + JS.string(pokemon)))
			return null

