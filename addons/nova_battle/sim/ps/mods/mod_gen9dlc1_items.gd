class_name PSModGen9dlc1Items
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9dlc1/items.ts.

static var Items: Dictionary = {
	"berrysweet": {"inherit": true, "isNonstandard": "Past"},
	"cloversweet": {"inherit": true, "isNonstandard": "Past"},
	"dragonscale": {"inherit": true, "isNonstandard": "Past"},
	"dubiousdisc": {"inherit": true, "isNonstandard": "Past"},
	"electirizer": {"inherit": true, "isNonstandard": "Past"},
	"eviolite": {"inherit": true, "onModifyDef": JSFunction.new(PSModGen9dlc1Items._eviolite_onModifyDef_1, true), "onModifySpD": JSFunction.new(PSModGen9dlc1Items._eviolite_onModifySpD_2, true)},
	"flowersweet": {"inherit": true, "isNonstandard": "Past"},
	"lovesweet": {"inherit": true, "isNonstandard": "Past"},
	"magmarizer": {"inherit": true, "isNonstandard": "Past"},
	"metalalloy": {"inherit": true, "isNonstandard": "Future"},
	"protector": {"inherit": true, "isNonstandard": "Past"},
	"ribbonsweet": {"inherit": true, "isNonstandard": "Past"},
	"souldew": {"inherit": true, "isNonstandard": "Past"},
	"starsweet": {"inherit": true, "isNonstandard": "Past"},
	"strawberrysweet": {"inherit": true, "isNonstandard": "Past"},
	"upgrade": {"inherit": true, "isNonstandard": "Past"},
}

static func _eviolite_onModifyDef_1(battle, def = null, pokemon = null):
	if ((JS.getp(pokemon.baseSpecies, "nfe")) or (JS.seq(JS.getp(pokemon.baseSpecies, "id"), "dipplin"))):
		return battle.chainModify(1.5)

static func _eviolite_onModifySpD_2(battle, spd = null, pokemon = null):
	if ((JS.getp(pokemon.baseSpecies, "nfe")) or (JS.seq(JS.getp(pokemon.baseSpecies, "id"), "dipplin"))):
		return battle.chainModify(1.5)

