extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (polarflare).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, pokemon = null):
	if (((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Ramnarok")) and (not (pokemon.transformed))):
		var forme = ("" if JS.seq(JS.getp(pokemon.species, "id"), "ramnarokradiant") else "-Radiant")
		pokemon.formeChange(("Ramnarok" + forme), battle.effect, false, "0", "[msg]")

