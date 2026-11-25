extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (orderup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, pokemon = null, target = null, move = null):
	if not (JS.truthy(JS.getp(pokemon.volatiles, "commanded"))):
		return null
	var tatsugiri = JS.getp(JS.getp(pokemon.volatiles, "commanded"), "source")
	if (not JS.seq(JS.getp(JS.getp(tatsugiri, "baseSpecies"), "baseSpecies"), "Tatsugiri")):
		return null
	var _sw1 = JS.getp(JS.getp(tatsugiri, "baseSpecies"), "forme")
	if JS.seq(_sw1, "Droopy"):
		battle.boost({"def": 1}, pokemon, pokemon)
	elif JS.seq(_sw1, "Stretchy"):
		battle.boost({"spe": 1}, pokemon, pokemon)
	else:
		battle.boost({"atk": 1}, pokemon, pokemon)

