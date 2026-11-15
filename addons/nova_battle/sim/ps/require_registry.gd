class_name PSRequireRegistry
extends RefCounted
## GENERADO por ts2gd.js: módulos de Showdown disponibles para JS.require().

static func module(path: String) -> Variant:
	match path:
		"data/random-battles/gen9/teams": return {"default": PSRandomTeams, "MoveCounter": PSMoveCounter, "RandomTeams": PSRandomTeams}
		"data/random-battles/gen8/teams": return {"default": PSRandomGen8Teams, "RandomGen8Teams": PSRandomGen8Teams}
		"data/random-battles/gen7/teams": return {"default": PSRandomGen7Teams, "RandomGen7Teams": PSRandomGen7Teams}
		"data/random-battles/gen6/teams": return {"default": PSRandomGen6Teams, "RandomGen6Teams": PSRandomGen6Teams}
		"data/random-battles/gen5/teams": return {"default": PSRandomGen5Teams, "RandomGen5Teams": PSRandomGen5Teams}
		"data/random-battles/gen4/teams": return {"default": PSRandomGen4Teams, "RandomGen4Teams": PSRandomGen4Teams}
		"data/random-battles/gen3/teams": return {"default": PSRandomGen3Teams, "RandomGen3Teams": PSRandomGen3Teams}
		"data/random-battles/gen2/teams": return {"default": PSRandomGen2Teams, "RandomGen2Teams": PSRandomGen2Teams}
		"data/random-battles/gen1/teams": return {"default": PSRandomGen1Teams, "RandomGen1Teams": PSRandomGen1Teams}
	return null
