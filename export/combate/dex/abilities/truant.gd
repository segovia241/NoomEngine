extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (truant).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	pokemon.removeVolatile("truant")
	if ((JS.truthy(pokemon.activeTurns)) and ((((not (pokemon.moveThisTurnResult == null))) or (not (JS.truthy(battle.queue.willMove(pokemon))))))):
		pokemon.addVolatile("truant")

func on_before_move(battle, pokemon = null):
	if pokemon.removeVolatile("truant"):
		battle.add("cant", pokemon, "ability: Truant")
		return false
	pokemon.addVolatile("truant")

