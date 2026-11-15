class_name PSModChampionsRulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/champions/rulesets.ts.

static var Rulesets: Dictionary = {
	"standardag": {"inherit": true, "ruleset": ["Obtainable", "Team Preview", "Cancel Mod", "Endless Battle Clause", "Adjust Level = 50", "Species Clause", "Item Clause = 1", "Min Team Size = 6"]},
	"standard": {"inherit": true, "ruleset": ["Standard AG", "Sleep Moves Clause", "Nickname Clause", "OHKO Clause", "Evasion Clause"]},
	"standarddoubles": {"inherit": true, "ruleset": ["Standard AG", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Gravity Sleep Clause"]},
	"standarddraft": {"inherit": true, "ruleset": ["Standard AG", "Nickname Clause", "Sleep Clause Mod", "OHKO Clause", "Evasion Clause", "!Item Clause"], "onBegin": JSFunction.new(PSModChampionsRulesets._standarddraft_onBegin_1, true)},
	"flatrules": {"inherit": true, "desc": "The in-game Flat Rules: Adjust Level 50, Species Clause, Item Clause = 1, -Mythical, -Restricted Legendary, Bring 6 Pick 3-6 depending on game type.", "ruleset": ["Obtainable", "Team Preview", "Species Clause", "Nickname Clause", "Item Clause = 1", "Adjust Level = 50", "Picked Team Size = Auto", "Min Team Size = 6", "Cancel Mod"], "banlist": ["Mythical", "Restricted Legendary"]},
	"teampreview": {"inherit": true, "onTeamPreview": JSFunction.new(PSModChampionsRulesets._teampreview_onTeamPreview_2, true)},
	"levelclausemod": {"effectType": "Rule", "name": "Level Clause Mod", "desc": "Changes stat calculation to depend on the Pok&eacute;mon's level, which need not be 50.", "onBegin": JSFunction.new(PSModChampionsRulesets._levelclausemod_onBegin_3, true)},
	"natdexmod": {"effectType": "ValidatorRule", "name": "NatDex Mod", "desc": "Mechanics for National Dex formats", "ruleset": ["+Unobtainable", "+Past", "Sketch Post-Gen 7 Moves"]},
}

static func _standarddraft_onBegin_1(battle):
	battle.reportPercentages = true

static func _teampreview_onTeamPreview_2(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(pokemon.details, JS.regex("(Xerneas|Zacian|Zamazenta)(-[a-zA-Z?-]+)?", "g"), "$1-*")
		battle.add("poke", pokemon.side.id, details, "")
	if JS.call_method(battle.ruleTable, "has", ["teratypepreview"]):
		var _it3 = battle.sides
		var _i4 = 0
		while _i4 < _it3.size():
			var side = _it3[_i4]
			_i4 += 1
			var buf = ""
			var _it5 = side.pokemon
			var _i6 = 0
			while _i6 < _it5.size():
				var pokemon_2 = _it5[_i6]
				_i6 += 1
				buf = buf + (" / " if buf else ("raw|" + side.name + "'s Tera Types:<br />"))
				buf = buf + ("<psicon pokemon=\"" + JS.string(JS.getp(pokemon_2.species, "id")) + "\" /><psicon type=\"" + pokemon_2.teraType + "\" />")
			battle.add((buf))
	battle.makeRequest("teampreview")

static func _levelclausemod_onBegin_3(battle):
	battle.add("rule", "Level Clause Mod: Pokémon levels are not fixed at 50, with stats calculated accordingly.")

