extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (powerconstruct).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_residual(battle, pokemon = null):
	if (((((not (JS.getp(pokemon.baseSpecies, "baseSpecies") == "Zygarde"))) or (pokemon.transformed))) or (not (JS.truthy(pokemon.hp)))):
		return null
	if ((JS.seq(JS.getp(pokemon.species, "id"), "zygardecomplete")) or ((JS.to_num(pokemon.hp) > JS.div(pokemon.maxhp, 2)))):
		return null
	battle.add("-activate", pokemon, "ability: Power Construct")
	pokemon.formeChange("Zygarde-Complete", battle.effect, true)
	pokemon.canMegaEvo = (false if JS.seq(pokemon.canMegaEvo, false) else battle.actions.canMegaEvo(pokemon))
	pokemon.formeRegression = true

