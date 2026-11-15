class_name PSModGen8dlc1Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen8dlc1/rulesets.ts.

static var Rulesets: Dictionary = {
	"teampreview": {"inherit": true, "onBattleStart": JSFunction.new(PSModGen8dlc1Rulesets._teampreview_onBattleStart_1, true)},
}

static func _teampreview_onBattleStart_1(battle):
	var formesToLeak = ["zaciancrowned", "zamazentacrowned", "xerneas"]
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if not (JS.includes(formesToLeak, JS.getp(pokemon.baseSpecies, "id"))):
			continue
		var newDetails = JS.replace(pokemon.details, ", shiny", "")
		battle.add("updatepoke", pokemon, newDetails)

