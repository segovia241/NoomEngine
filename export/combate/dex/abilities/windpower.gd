extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (windpower).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "wind")):
		target.addVolatile("charge")

func on_side_condition_start(battle, side = null, source = null, sideCondition = null):
	var pokemon = JS.getp(battle.effectState, "target")
	if JS.seq(JS.getp(sideCondition, "id"), "tailwind"):
		JS.call_method(pokemon, "addVolatile", ["charge"])

