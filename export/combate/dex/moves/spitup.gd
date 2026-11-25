extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (spitup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null):
	if not (JS.truthy((null if JS.nullish(JS.getp(pokemon.volatiles, "stockpile")) else JS.getp(JS.getp(pokemon.volatiles, "stockpile"), "layers")))):
		return false
	return (JS.to_num(JS.getp(JS.getp(pokemon.volatiles, "stockpile"), "layers")) * 100)

func on_try(battle, source = null):
	return (not not (JS.truthy(JS.getp(source.volatiles, "stockpile"))))

func on_after_move(battle, pokemon = null):
	pokemon.removeVolatile("stockpile")

