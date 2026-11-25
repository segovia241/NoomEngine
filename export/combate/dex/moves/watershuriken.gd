extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (watershuriken).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	if (((((JS.getp(pokemon.species, "name") == "Greninja-Ash")) and (pokemon.hasAbility("battlebond")))) and (not (pokemon.transformed))):
		return (JS.getp(move, "basePower") + 5)
	return JS.getp(move, "basePower")

