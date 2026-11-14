extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (counter).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func damage_callback(battle, pokemon = null):
	if not (JS.truthy(JS.getp(pokemon.volatiles, "counter"))):
		return 0
	return (JS.getp(JS.getp(pokemon.volatiles, "counter"), "damage") if JS.truthy(JS.getp(JS.getp(pokemon.volatiles, "counter"), "damage")) else 1)

func before_turn_callback(battle, pokemon = null):
	pokemon.addVolatile("counter")

func on_try(battle, source = null):
	if not (JS.truthy(JS.getp(source.volatiles, "counter"))):
		return false
	if JS.is_null(JS.getp(JS.getp(source.volatiles, "counter"), "slot")):
		return false

func condition__on_start(battle, target = null, source = null, move = null):
	JS.setp(battle.effectState, "slot", JS.NULL)
	JS.setp(battle.effectState, "damage", 0)

func condition__on_redirect_target(battle, target = null, source = null, source2 = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), "counter")):
		return null
	if (((not JS.seq(source, JS.getp(battle.effectState, "target")))) or (not (JS.truthy(JS.getp(battle.effectState, "slot"))))):
		return null
	return battle.getAtSlot(JS.getp(battle.effectState, "slot"))

func condition__on_damaging_hit(battle, damage = null, target = null, source = null, move = null):
	if ((not (source.isAlly(target))) and ((battle.getCategory(move) == "Physical"))):
		JS.setp(battle.effectState, "slot", source.getSlot())
		JS.setp(battle.effectState, "damage", (2 * damage))

