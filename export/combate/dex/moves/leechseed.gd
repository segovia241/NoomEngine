extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (leechseed).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func condition__on_start(battle, target = null):
	battle.add("-start", target, "move: Leech Seed")

func condition__on_residual(battle, pokemon = null):
	var target = battle.getAtSlot(JS.getp(JS.getp(pokemon.volatiles, "leechseed"), "sourceSlot"))
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.debug("Nothing to leech into")
		return null
	var damage = battle.damage(JS.div(pokemon.baseMaxhp, 8), pokemon, target)
	if JS.truthy(damage):
		battle.heal(damage, target, pokemon)

func on_try_immunity(battle, target = null):
	return (not target.hasType("Grass"))

