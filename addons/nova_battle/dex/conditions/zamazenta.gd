extends BattleCondition
## GENERADO por ts2gd.js desde pokemon-showdown/data/conditions.ts (zamazenta).
## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).

func on_battle_start(battle, pokemon = null):
	if (not JS.seq(pokemon.item, "rustedshield")):
		return null
	var rawSpecies = battle.dex.species.get_("Zamazenta-Crowned")
	var species = pokemon.setSpecies(rawSpecies)
	if not (JS.truthy(species)):
		return null
	pokemon.baseSpecies = rawSpecies
	pokemon.details = pokemon.getUpdatedDetails()
	pokemon.setAbility(JS.getp(JS.getp(species, "abilities"), "0"), JS.NULL, JS.NULL, true)
	pokemon.baseAbility = pokemon.ability
	var ironHeadIndex = JS.index_of(pokemon.baseMoves, "ironhead")
	if (ironHeadIndex >= 0):
		var move = battle.dex.moves.get_("behemothbash")
		var pp = battle.calculatePP(move, JS.getp(pokemon.ppUps, ironHeadIndex))
		JS.setp(pokemon.baseMoveSlots, ironHeadIndex, {"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": pp, "maxpp": pp, "target": JS.getp(move, "target"), "disabled": false, "disabledSource": "", "used": false})
		pokemon.moveSlots = JS.arr_slice(pokemon.baseMoveSlots)

