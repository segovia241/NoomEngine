extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (supersweetsyrup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if pokemon.syrupTriggered:
		return null
	pokemon.syrupTriggered = true
	battle.add("-ability", pokemon, "Supersweet Syrup")
	var _it1 = pokemon.adjacentFoes()
	var _i2 = 0
	while _i2 < _it1.size():
		var target = _it1[_i2]
		_i2 += 1
		if JS.truthy(JS.getp(target.volatiles, "substitute")):
			battle.add("-immune", target)
		else:
			battle.boost({"evasion": -1}, target, pokemon, JS.NULL, true)

