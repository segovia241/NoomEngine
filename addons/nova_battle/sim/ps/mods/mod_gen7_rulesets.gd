class_name PSModGen7Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen7/rulesets.ts.

static var Rulesets: Dictionary = {
	"standard": {"inherit": true, "ruleset": ["Standard AG", "Sleep Clause Mod", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Items Clause", "Evasion Moves Clause"], "banlist": ["Moody"]},
	"standarddoubles": {"inherit": true, "ruleset": ["Standard AG", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Abilities Clause", "Evasion Moves Clause", "Gravity Sleep Clause"], "banlist": ["Moody"]},
	"obtainablemoves": {"inherit": true, "banlist": ["Shiftry + Leaf Blade + Sucker Punch", "Zygarde-10% + Aura Break + Rock Smash", "Zygarde-10% + Aura Break + Secret Power", "Zygarde-10% + Aura Break + Strength"]},
	"gravitysleepclause": {"effectType": "ValidatorRule", "name": "Gravity Sleep Clause", "desc": "Bans teams with any sleep move below 100% accuracy along with Gravity", "banlist": ["Gravity ++ Grass Whistle", "Gravity ++ Hypnosis", "Gravity ++ Lovely Kiss", "Gravity ++ Sing", "Gravity ++ Sleep Powder"], "onBegin": JSFunction.new(PSModGen7Rulesets._gravitysleepclause_onBegin_1, true)},
	"teampreview": {"inherit": true, "onTeamPreview": JSFunction.new(PSModGen7Rulesets._teampreview_onTeamPreview_2, true)},
}

static func _gravitysleepclause_onBegin_1(battle):
	battle.add("rule", "Gravity Sleep Clause: The combination of Gravity and sleep-inducing moves with imperfect accuracy are banned")

static func _teampreview_onTeamPreview_2(battle):
	battle.add("clearpoke")
	var _it1 = battle.getAllPokemon()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var details = JS.replace(JS.replace(JS.replace(JS.replace(pokemon.details, ", shiny", ""), JS.regex("(Arceus|Genesect|Gourgeist|Pumpkaboo|Xerneas|Silvally|Urshifu|Dudunsparce)(-[a-zA-Z?-]+)?", "g"), "$1-*"), JS.regex("(Zacian|Zamazenta)(?!-Crowned)", "g"), "$1-*"), JS.regex("(Greninja)(?!-Ash)", "g"), "$1-*")
		battle.add("poke", pokemon.side.id, details, ("item" if JS.truthy(pokemon.item) else ""))
	battle.makeRequest("teampreview")

