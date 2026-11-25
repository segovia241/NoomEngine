extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (beatup).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func base_power_callback(battle, pokemon = null, target = null, move = null):
	var setSpecies = battle.dex.species.get_(JS.getp(JS.getp(move, "allies").pop_front().set_, "species"))
	var bp = (5 + JS.floor_(JS.div(JS.getp(JS.getp(setSpecies, "baseStats"), "atk"), 10)))
	battle.debug(("BP for " + JS.getp(setSpecies, "name") + " hit: " + JS.string(bp)))
	return bp

func on_modify_move(battle, move = null, pokemon = null):
	var _f1 = func(ally = null):
		return ((JS.seq(ally, pokemon)) or (((not (ally.fainted)) and (not (JS.truthy(ally.status))))))
	JS.setp(move, "allies", JS.filter(pokemon.side.pokemon, _f1))
	JS.setp(move, "multihit", JS.getp(move, "allies").size())

