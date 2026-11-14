extends BattleAbility
## GENERADO por ts2gd.js desde pokemon-showdown/data/abilities.ts (shieldsdown).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_start(battle, pokemon = null):
	if (((not (pokemon.baseSpecies.baseSpecies == "Minior"))) or (pokemon.transformed)):
		return null
	if (pokemon.hp > JS.div(pokemon.maxhp, 2)):
		if (not (pokemon.species.forme == "Meteor")):
			pokemon.formeChange("Minior-Meteor")
	else:
		if (pokemon.species.forme == "Meteor"):
			pokemon.formeChange(JS.getp(pokemon.set_, "species"))

func on_residual(battle, pokemon = null):
	if (((((not (pokemon.baseSpecies.baseSpecies == "Minior"))) or (pokemon.transformed))) or (not (JS.truthy(pokemon.hp)))):
		return null
	if (pokemon.hp > JS.div(pokemon.maxhp, 2)):
		if (not (pokemon.species.forme == "Meteor")):
			pokemon.formeChange("Minior-Meteor")
	else:
		if (pokemon.species.forme == "Meteor"):
			pokemon.formeChange(JS.getp(pokemon.set_, "species"))

func on_set_status(battle, status = null, target = null, source = null, effect = null):
	if (((not JS.seq(target.species.id, "miniormeteor"))) or (target.transformed)):
		return null
	if (null if JS.nullish((effect)) else JS.getp((effect), "status")):
		battle.add("-immune", target, "[from] ability: Shields Down")
	return false

func on_try_add_volatile(battle, status = null, target = null):
	if (((not JS.seq(target.species.id, "miniormeteor"))) or (target.transformed)):
		return null
	if (not JS.seq(status.id, "yawn")):
		return null
	battle.add("-immune", target, "[from] ability: Shields Down")
	return JS.NULL

