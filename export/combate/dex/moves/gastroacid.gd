extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (gastroacid).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, target = null):
	if JS.truthy(JS.getp(JS.getp(target.getAbility(), "flags"), "cantsuppress")):
		return false
	if target.hasItem("Ability Shield"):
		battle.add("-block", target, "item: Ability Shield")
		return JS.NULL

func condition__on_start(battle, pokemon = null):
	if pokemon.hasItem("Ability Shield"):
		return false
	battle.add("-endability", pokemon)
	battle.singleEvent("End", pokemon.getAbility(), pokemon.abilityState, pokemon, pokemon, "gastroacid")

func condition__on_copy(battle, pokemon = null):
	if JS.truthy(JS.getp(JS.getp(pokemon.getAbility(), "flags"), "cantsuppress")):
		pokemon.removeVolatile("gastroacid")

