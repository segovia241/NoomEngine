extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (magnetpull).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_foe_trap_pokemon(battle, pokemon = null):
	if ((pokemon.hasType("Steel")) and (pokemon.isAdjacent(JS.getp(battle.effectState, "target")))):
		pokemon.tryTrap(true)

func on_foe_maybe_trap_pokemon(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if ((not (pokemon.knownType)) or (pokemon.hasType("Steel"))):
		pokemon.maybeTrapped = true

