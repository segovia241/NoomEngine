extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (arenatrap).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_foe_trap_pokemon(battle, pokemon = null):
	if not (pokemon.isAdjacent(JS.getp(battle.effectState, "target"))):
		return null
	if pokemon.isGrounded():
		pokemon.tryTrap(true)

func on_foe_maybe_trap_pokemon(battle, pokemon = null, source = null):
	if not (source):
		source = JS.getp(battle.effectState, "target")
	if ((not (source)) or (not (pokemon.isAdjacent(source)))):
		return null
	if pokemon.isGrounded((not pokemon.knownType)):
		pokemon.maybeTrapped = true

