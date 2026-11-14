class_name PSModGen4Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen4/rulesets.ts.

static var Rulesets: Dictionary = {
	"standardag": {"inherit": true, "ruleset": ["Obtainable", "HP Percentage Mod", "Cancel Mod", "Beat Up Nicknames Mod", "Endless Battle Clause"]},
	"standard": {"inherit": true, "ruleset": ["Standard AG", "Sleep Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"]},
	"flatrules": {"inherit": true, "ruleset": ["Obtainable", "Species Clause", "Nickname Clause", "Item Clause = 1", "Adjust Level Down = 50", "Picked Team Size = Auto", "Cancel Mod"]},
	"teampreview": {"inherit": true, "onTeamPreview": JSFunction.new(PSModGen4Rulesets._teampreview_onTeamPreview_1, true)},
}

static func _teampreview_onTeamPreview_1(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(JS.replace(JS.replace(JS.replace(pokemon.details, ", shiny", ""), JS.regex("(Arceus|Genesect|Gourgeist|Pumpkaboo|Xerneas|Silvally|Urshifu|Dudunsparce)(-[a-zA-Z?-]+)?", "g"), "$1-*"), JS.regex("(Zacian|Zamazenta)(?!-Crowned)", "g"), "$1-*"), JS.regex("(Greninja)(?!-Ash)", "g"), "$1-*")
		battle.add("poke", pokemon.side.id, details, ("item" if JS.truthy(pokemon.item) else ""))
	battle.makeRequest("teampreview")

