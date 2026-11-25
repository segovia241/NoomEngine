extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (windrider).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if JS.truthy(JS.getp(pokemon.side.sideConditions, "tailwind")):
		battle.boost({"atk": 1}, pokemon, pokemon)

func on_try_hit(battle, target = null, source = null, move = null):
	if (((not JS.seq(target, source))) and (JS.truthy(JS.getp(JS.getp(move, "flags"), "wind")))):
		if not (JS.truthy(battle.boost({"atk": 1}, target, target))):
			battle.add("-immune", target, "[from] ability: Wind Rider")
		return JS.NULL

func on_side_condition_start(battle, side = null, source = null, sideCondition = null):
	var pokemon = JS.getp(battle.effectState, "target")
	if JS.seq(JS.getp(sideCondition, "id"), "tailwind"):
		battle.boost({"atk": 1}, pokemon, pokemon)

