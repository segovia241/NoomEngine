class_name PSRequireRegistry
extends RefCounted
## GENERADO por ts2gd.js: módulos de Showdown disponibles para JS.require().

## Carga perezosa por nombre de clase: nombrar la clase aquí haría que Godot compilase
## todos los módulos al cargar este registro (segundos); así solo se compila el que se pide.
static var _paths: Dictionary = {}

static func _cls(name: String) -> Script:
	if _paths.is_empty():
		for c in ProjectSettings.get_global_class_list():
			_paths[String(c["class"])] = c["path"]
	return load(_paths[name])

static func module(path: String) -> Variant:
	match path:
		"data/random-battles/gen9/teams": return {"default": _cls("PSRandomTeams"), "MoveCounter": _cls("PSMoveCounter"), "RandomTeams": _cls("PSRandomTeams")}
		"data/random-battles/gen8/teams": return {"default": _cls("PSRandomGen8Teams"), "RandomGen8Teams": _cls("PSRandomGen8Teams")}
		"data/random-battles/gen7/teams": return {"default": _cls("PSRandomGen7Teams"), "RandomGen7Teams": _cls("PSRandomGen7Teams")}
		"data/random-battles/gen6/teams": return {"default": _cls("PSRandomGen6Teams"), "RandomGen6Teams": _cls("PSRandomGen6Teams")}
		"data/random-battles/gen5/teams": return {"default": _cls("PSRandomGen5Teams"), "RandomGen5Teams": _cls("PSRandomGen5Teams")}
		"data/random-battles/gen4/teams": return {"default": _cls("PSRandomGen4Teams"), "RandomGen4Teams": _cls("PSRandomGen4Teams")}
		"data/random-battles/gen3/teams": return {"default": _cls("PSRandomGen3Teams"), "RandomGen3Teams": _cls("PSRandomGen3Teams")}
		"data/random-battles/gen2/teams": return {"default": _cls("PSRandomGen2Teams"), "RandomGen2Teams": _cls("PSRandomGen2Teams")}
		"data/random-battles/gen1/teams": return {"default": _cls("PSRandomGen1Teams"), "RandomGen1Teams": _cls("PSRandomGen1Teams")}
		"data/mods/gen9ssb/random-teams": return {"default": _cls("PSRandomStaffBrosTeams"), "RandomStaffBrosTeams": _cls("PSRandomStaffBrosTeams")}
		"data/mods/afd/random-teams": return {"default": _cls("PSRandomAFDTeams"), "MoveCounter": _cls("PSMoveCounterAfd"), "RandomAFDTeams": _cls("PSRandomAFDTeams")}
		"data/random-battles/champions/teams": return {"default": _cls("PSRandomChampionsTeams"), "RandomChampionsTeams": _cls("PSRandomChampionsTeams")}
		"data/random-battles/chatbats/teams": return {"default": _cls("PSRandomChatBatsTeams"), "RandomChatBatsTeams": _cls("PSRandomChatBatsTeams")}
		"data/random-battles/gen7letsgo/teams": return {"default": _cls("PSRandomLetsGoTeams"), "RandomLetsGoTeams": _cls("PSRandomLetsGoTeams")}
		"data/random-battles/gen8bdsp/teams": return {"default": _cls("PSRandomBDSPTeams"), "MoveCounter": _cls("PSMoveCounterGen8bdsp"), "RandomBDSPTeams": _cls("PSRandomBDSPTeams")}
		"data/random-battles/gen9baby/teams": return {"default": _cls("PSRandomBabyTeams"), "RandomBabyTeams": _cls("PSRandomBabyTeams")}
		"data/random-battles/gen9cap/teams": return {"default": _cls("PSRandomCAPTeams"), "RandomCAPTeams": _cls("PSRandomCAPTeams")}
		"data/random-battles/gen9ffa/teams": return {"default": _cls("PSRandomFFATeams"), "RandomFFATeams": _cls("PSRandomFFATeams")}
		"data/random-battles/gen9mnmlimitedsupply/teams": return {"default": _cls("PSRandomMNMLS"), "RandomMNMLS": _cls("PSRandomMNMLS")}
		"data/random-battles/gen9resetmons/teams": return {"default": _cls("PSRandomReset"), "RandomReset": _cls("PSRandomReset")}
		"data/random-battles/partnersincrime/teams": return {"default": _cls("PSRandomPartnersInCrimeTeams"), "RandomPartnersInCrimeTeams": _cls("PSRandomPartnersInCrimeTeams")}
		"data/random-battles/randomroulette/teams": return {"default": _cls("PSRandomRandomRouletteTeams"), "RandomRandomRouletteTeams": _cls("PSRandomRandomRouletteTeams")}
		"data/random-battles/sharedpower/teams": return {"default": _cls("PSRandomSharedPowerTeams"), "RandomSharedPowerTeams": _cls("PSRandomSharedPowerTeams")}
	return null
