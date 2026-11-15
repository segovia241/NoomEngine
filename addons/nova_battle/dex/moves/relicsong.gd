extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (relicsong).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_after_move_secondary_self(battle, pokemon = null):
	if (((JS.getp(pokemon.baseSpecies, "baseSpecies") == "Meloetta")) and (not (pokemon.transformed))):
		var meloettaForme = ("" if JS.seq(JS.getp(pokemon.species, "id"), "meloettapirouette") else "-Pirouette")
		pokemon.formeChange(("Meloetta" + meloettaForme), battle.effect, false, "0", "[msg]")

