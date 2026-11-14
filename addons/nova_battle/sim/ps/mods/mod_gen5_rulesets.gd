class_name PSModGen5Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen5/rulesets.ts.

static var Rulesets: Dictionary = {
	"standard": {"inherit": true, "ruleset": ["Standard AG", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"]},
	"obtainablemoves": {"inherit": true, "banlist": ["Huntail + Shell Smash + Sucker Punch"]},
	"teampreview": {"inherit": true, "onTeamPreview": JSFunction.new(PSModGen5Rulesets._teampreview_onTeamPreview_1, true)},
}

static func _teampreview_onTeamPreview_1(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(JS.replace(JS.replace(JS.replace(pokemon.details, ", shiny", ""), JS.regex("(Arceus|Genesect|Gourgeist|Pumpkaboo|Xerneas|Silvally|Urshifu|Dudunsparce)(-[a-zA-Z?-]+)?", "g"), "$1-*"), JS.regex("(Zacian|Zamazenta)(?!-Crowned)", "g"), "$1-*"), JS.regex("(Greninja)(?!-Ash)", "g"), "$1-*")
		var item = ("mail" if JS.call_method(pokemon.item, "includes", ["mail"]) else ("item" if JS.truthy(pokemon.item) else ""))
		battle.add("poke", pokemon.side.id, details, item)
	battle.makeRequest("teampreview")

