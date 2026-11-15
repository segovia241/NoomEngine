extends BattleMove
## GENERADO por ts2gd.js desde pokemon-showdown/data/moves.ts (autotomize).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_try_hit(battle, pokemon = null):
	var hasContrary = pokemon.hasAbility("contrary")
	if ((((not (hasContrary)) and (JS.seq(JS.getp(pokemon.boosts, "spe"), 6)))) or (((hasContrary) and (JS.seq(JS.getp(pokemon.boosts, "spe"), -6))))):
		return false

func on_hit(battle, pokemon = null):
	if (JS.to_num(pokemon.weighthg) > 1):
		pokemon.weighthg = JS.max_(1, (pokemon.weighthg - 1000))
		battle.add("-start", pokemon, "Autotomize")

