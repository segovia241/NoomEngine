class_name PSModMixandmegaItems
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/mixandmega/items.ts.

static var Items: Dictionary = {
	"abomasite": {"inherit": true, "isNonstandard": JS.NULL},
	"absolite": {"inherit": true, "isNonstandard": JS.NULL},
	"adamantcrystal": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._adamantcrystal_onBasePower_1, true), "onTakeItem": false},
	"aerodactylite": {"inherit": true, "isNonstandard": JS.NULL},
	"aggronite": {"inherit": true, "isNonstandard": JS.NULL},
	"alakazite": {"inherit": true, "isNonstandard": JS.NULL},
	"altarianite": {"inherit": true, "isNonstandard": JS.NULL},
	"ampharosite": {"inherit": true, "isNonstandard": JS.NULL},
	"audinite": {"inherit": true, "isNonstandard": JS.NULL},
	"banettite": {"inherit": true, "isNonstandard": JS.NULL},
	"beedrillite": {"inherit": true, "isNonstandard": JS.NULL},
	"blastoisinite": {"inherit": true, "isNonstandard": JS.NULL},
	"blazikenite": {"inherit": true, "isNonstandard": JS.NULL},
	"blueorb": {"inherit": true, "onSwitchIn": JSFunction.new(PSModMixandmegaItems._blueorb_onSwitchIn_2, true), "onTakeItem": false, "isNonstandard": JS.NULL},
	"cameruptite": {"inherit": true, "isNonstandard": JS.NULL},
	"charizarditex": {"inherit": true, "isNonstandard": JS.NULL},
	"charizarditey": {"inherit": true, "isNonstandard": JS.NULL},
	"cornerstonemask": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._cornerstonemask_onBasePower_3, true), "onTakeItem": false},
	"diancite": {"inherit": true, "isNonstandard": JS.NULL},
	"galladite": {"inherit": true, "isNonstandard": JS.NULL},
	"garchompite": {"inherit": true, "isNonstandard": JS.NULL},
	"gardevoirite": {"inherit": true, "isNonstandard": JS.NULL},
	"gengarite": {"inherit": true, "isNonstandard": JS.NULL},
	"glalitite": {"inherit": true, "isNonstandard": JS.NULL},
	"griseouscore": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._griseouscore_onBasePower_4, true), "onTakeItem": false},
	"gyaradosite": {"inherit": true, "isNonstandard": JS.NULL},
	"hearthflamemask": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._hearthflamemask_onBasePower_5, true), "onTakeItem": false},
	"heracronite": {"inherit": true, "isNonstandard": JS.NULL},
	"houndoominite": {"inherit": true, "isNonstandard": JS.NULL},
	"kangaskhanite": {"inherit": true, "isNonstandard": JS.NULL},
	"latiasite": {"inherit": true, "isNonstandard": JS.NULL},
	"latiosite": {"inherit": true, "isNonstandard": JS.NULL},
	"lopunnite": {"inherit": true, "isNonstandard": JS.NULL},
	"lucarionite": {"inherit": true, "isNonstandard": JS.NULL},
	"lustrousglobe": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._lustrousglobe_onBasePower_6, true), "onTakeItem": false},
	"manectite": {"inherit": true, "isNonstandard": JS.NULL},
	"mawilite": {"inherit": true, "isNonstandard": JS.NULL},
	"medichamite": {"inherit": true, "isNonstandard": JS.NULL},
	"metagrossite": {"inherit": true, "isNonstandard": JS.NULL},
	"mewtwonitex": {"inherit": true, "isNonstandard": JS.NULL},
	"mewtwonitey": {"inherit": true, "isNonstandard": JS.NULL},
	"pidgeotite": {"inherit": true, "isNonstandard": JS.NULL},
	"pinsirite": {"inherit": true, "isNonstandard": JS.NULL},
	"redorb": {"inherit": true, "onSwitchIn": JSFunction.new(PSModMixandmegaItems._redorb_onSwitchIn_7, true), "onTakeItem": false, "isNonstandard": JS.NULL},
	"rustedshield": {"inherit": true, "onTakeItem": false},
	"rustedsword": {"inherit": true, "onTakeItem": false},
	"sablenite": {"inherit": true, "isNonstandard": JS.NULL},
	"salamencite": {"inherit": true, "isNonstandard": JS.NULL},
	"sceptilite": {"inherit": true, "isNonstandard": JS.NULL},
	"scizorite": {"inherit": true, "isNonstandard": JS.NULL},
	"sharpedonite": {"inherit": true, "isNonstandard": JS.NULL},
	"slowbronite": {"inherit": true, "isNonstandard": JS.NULL},
	"steelixite": {"inherit": true, "isNonstandard": JS.NULL},
	"swampertite": {"inherit": true, "isNonstandard": JS.NULL},
	"tyranitarite": {"inherit": true, "isNonstandard": JS.NULL},
	"venusaurite": {"inherit": true, "isNonstandard": JS.NULL},
	"vilevial": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._vilevial_onBasePower_8, true), "onTakeItem": false},
	"wellspringmask": {"inherit": true, "onBasePower": JSFunction.new(PSModMixandmegaItems._wellspringmask_onBasePower_9, true), "onTakeItem": false},
}

static func _adamantcrystal_onBasePower_1(battle, basePower = null, user = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Steel")) or ((JS.getp(move, "type") == "Dragon"))):
		return battle.chainModify([4915, 4096])

static func _blueorb_onSwitchIn_2(battle, pokemon = null):
	if ((((pokemon.isActive) and (not (JS.getp(pokemon.species, "isPrimal"))))) and (not (pokemon.transformed))):
		var species = JS.call_method(battle.actions, "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), "Kyogre-Primal", pokemon])
		if JS.seq(JS.getp(pokemon.m, "originalSpecies"), "Kyogre"):
			pokemon.formeChange(species, battle.effect, true)
			battle.add(pokemon)
			battle.add("-start", pokemon, "Blue Orb", "[silent]")
		else:
			pokemon.formeChange(species, battle.effect, true)
			pokemon.baseSpecies = species
			battle.add("-start", pokemon, "Blue Orb", "[silent]")
		pokemon.canTerastallize = JS.NULL

static func _cornerstonemask_onBasePower_3(battle, basePower = null, user = null, target = null, move = null):
	return battle.chainModify([4915, 4096])

static func _griseouscore_onBasePower_4(battle, basePower = null, user = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Ghost")) or ((JS.getp(move, "type") == "Dragon"))):
		return battle.chainModify([4915, 4096])

static func _hearthflamemask_onBasePower_5(battle, basePower = null, user = null, target = null, move = null):
	return battle.chainModify([4915, 4096])

static func _lustrousglobe_onBasePower_6(battle, basePower = null, user = null, target = null, move = null):
	if (((JS.getp(move, "type") == "Water")) or ((JS.getp(move, "type") == "Dragon"))):
		return battle.chainModify([4915, 4096])

static func _redorb_onSwitchIn_7(battle, pokemon = null):
	if ((((pokemon.isActive) and (not (JS.getp(pokemon.species, "isPrimal"))))) and (not (pokemon.transformed))):
		var species = JS.call_method(battle.actions, "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), "Groudon-Primal", pokemon])
		if JS.seq(JS.getp(pokemon.m, "originalSpecies"), "Groudon"):
			pokemon.formeChange(species, battle.effect, true)
			battle.add(pokemon)
			battle.add("-start", pokemon, "Red Orb", "[silent]")
			battle.add("-start", pokemon, "typechange", JS.join(JS.getp(species, "types"), "/"), "[silent]")
		else:
			pokemon.formeChange(species, battle.effect, true)
			pokemon.baseSpecies = species
			battle.add("-start", pokemon, "Red Orb", "[silent]")
			var apparentSpecies = (JS.getp(pokemon.illusion.species, "name") if pokemon.illusion else JS.getp(pokemon.m, "originalSpecies"))
			var oSpecies = battle.dex.species.get_(apparentSpecies)
			if pokemon.illusion:
				var types = JS.getp(oSpecies, "types")
				if (((types.size() > 1)) or ((not (JS.getp(types, (types.size() - 1)) == "Fire")))):
					battle.add("-start", pokemon, "typechange", ((((JS.getp(types, 0) + "/") if (not (JS.getp(types, 0) == "Fire")) else "")) + "Fire"), "[silent]")
			elif (((not JS.seq(JS.getp(oSpecies, "types").size(), JS.getp(pokemon.species, "types").size()))) or ((not JS.seq(JS.getp(JS.getp(oSpecies, "types"), 1), JS.getp(JS.getp(pokemon.species, "types"), 1))))):
				battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]")
		pokemon.canTerastallize = JS.NULL

static func _vilevial_onBasePower_8(battle, basePower = null, user = null, target = null, move = null):
	if JS.includes(["Poison", "Flying"], JS.getp(move, "type")):
		return battle.chainModify([4915, 4096])

static func _wellspringmask_onBasePower_9(battle, basePower = null, user = null, target = null, move = null):
	return battle.chainModify([4915, 4096])

