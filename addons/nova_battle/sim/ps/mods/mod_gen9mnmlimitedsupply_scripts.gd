class_name PSModGen9mnmlimitedsupplyScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9mnmlimitedsupply/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "mixandmega",
	"actions": {"canMegaEvo": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_canMegaEvo_1, true), "runMegaEvo": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_runMegaEvo_2, true), "terastallize": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_terastallize_3, true), "getMixedSpecies": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_getMixedSpecies_4, true), "getFormeChangeDeltas": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_getFormeChangeDeltas_5, true), "mutateOriginalSpecies": JSFunction.new(PSModGen9mnmlimitedsupplyScripts._actions_mutateOriginalSpecies_6, true)},
}

static func _actions_canMegaEvo_1(this_, pokemon = null):
	if JS.getp(pokemon.species, "isMega"):
		return JS.NULL
	var item = pokemon.getItem()
	if not (JS.truthy(JS.getp(item, "megaStone"))):
		return JS.NULL
	return JS.getp(JS.values(JS.getp(item, "megaStone")), 0)

static func _actions_runMegaEvo_2(this_, pokemon = null):
	if JS.getp(pokemon.species, "isMega"):
		return false
	var species = JS.call_method((this_), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), pokemon.canMegaEvo, pokemon])
	var oSpecies = this_.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
	var oMegaSpecies = this_.dex.species.get_(JS.getp((species), "originalSpecies"))
	pokemon.formeChange(species, pokemon.getItem(), true)
	this_.battle.add("-start", pokemon, JS.getp(oMegaSpecies, "requiredItem"), "[silent]")
	if (not JS.seq(JS.join(JS.getp(oSpecies, "types"), "/"), JS.join(JS.getp(pokemon.species, "types"), "/"))):
		this_.battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]", "[from] format: Mix and Mega")
	pokemon.canMegaEvo = false
	return true

static func _actions_terastallize_3(this_, pokemon = null):
	if JS.seq((null if JS.nullish(pokemon.illusion) else JS.getp(pokemon.illusion.species, "baseSpecies")), "Ogerpon"):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	if JS.seq((null if JS.nullish(pokemon.illusion) else JS.getp(pokemon.illusion.species, "baseSpecies")), "Terapagos"):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	var type = pokemon.teraType
	if (((not (JS.getp(pokemon.species, "baseSpecies") == "Ogerpon"))) and (JS.getp(pokemon.getItem(), "name").ends_with("Mask"))):
		type = JS.getp(this_.dex.species.get_(JS.getp(pokemon.getItem(), "forcedForme")), "requiredTeraType")
	this_.battle.add("-terastallize", pokemon, type)
	pokemon.terastallized = type
	var _it1 = pokemon.side.pokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var ally = _it1[_i2]
		_i2 += 1
		ally.canTerastallize = JS.NULL
	pokemon.addedType = ""
	pokemon.knownType = true
	pokemon.apparentType = type
	if (JS.getp(pokemon.species, "baseSpecies") == "Ogerpon"):
		var tera = ("tealtera" if JS.seq(JS.getp(pokemon.species, "id"), "ogerpon") else "tera")
		pokemon.formeChange((JS.string(JS.getp(pokemon.species, "id")) + tera), pokemon.getItem(), true)
	else:
		if JS.getp(pokemon.getItem(), "name").ends_with("Mask"):
			var species = JS.call_method((this_), "getMixedSpecies", [JS.getp(pokemon.m, "originalSpecies"), (JS.getp(pokemon.getItem(), "forcedForme") + "-Tera"), pokemon])
			var oSpecies = this_.dex.species.get_(JS.getp(pokemon.m, "originalSpecies"))
			var originalTeraSpecies = this_.dex.species.get_(JS.getp((species), "originalSpecies"))
			pokemon.formeChange(species, pokemon.getItem(), true)
			this_.battle.add("-start", pokemon, JS.getp(originalTeraSpecies, "requiredItem"), "[silent]")
			if (((not JS.seq(JS.getp(oSpecies, "types").size(), JS.getp(pokemon.species, "types").size()))) or ((not JS.seq(JS.getp(JS.getp(oSpecies, "types"), 1), JS.getp(JS.getp(pokemon.species, "types"), 1))))):
				this_.battle.add("-start", pokemon, "typechange", JS.join(JS.getp(pokemon.species, "types"), "/"), "[silent]")
	if (((JS.getp(pokemon.species, "name") == "Terapagos-Terastal")) and ((type == "Stellar"))):
		pokemon.formeChange("Terapagos-Stellar", JS.NULL, true)
	this_.battle.runEvent("AfterTerastallization", pokemon)

static func _actions_getMixedSpecies_4(this_, originalForme = null, formeChange = null, pokemon = null):
	var originalSpecies = this_.dex.species.get_(originalForme)
	var formeChangeSpecies = this_.dex.species.get_(formeChange)
	if ((((JS.seq(JS.getp(originalSpecies, "baseSpecies"), JS.getp(formeChangeSpecies, "baseSpecies"))) and (not (JS.getp(formeChangeSpecies, "isMega"))))) and (not (JS.getp(formeChangeSpecies, "isPrimal")))):
		return formeChangeSpecies
	var deltas = JS.call_method((this_), "getFormeChangeDeltas", [formeChangeSpecies, pokemon])
	var species = JS.call_method((this_), "mutateOriginalSpecies", [originalSpecies, deltas])
	return species

static func _actions_getFormeChangeDeltas_5(this_, formeChangeSpecies = null, pokemon = null):
	var baseSpecies = this_.dex.species.get_((JS.getp(formeChangeSpecies, "battleOnly") if JS.getp(formeChangeSpecies, "isMega") else JS.getp(formeChangeSpecies, "baseSpecies")))
	if (JS.getp(formeChangeSpecies, "name") == "Zygarde-Mega"):
		baseSpecies = this_.dex.species.get_("Zygarde-Complete")
	var deltas = {"ability": (pokemon.ability if (((JS.getp(baseSpecies, "name") == "Silvally")) and (pokemon)) else JS.getp(JS.getp(formeChangeSpecies, "abilities"), "0")), "baseStats": {}, "weighthg": (JS.getp(formeChangeSpecies, "weighthg") - JS.getp(baseSpecies, "weighthg")), "heightm": JS.div(((((JS.getp(formeChangeSpecies, "heightm") * 10)) - ((JS.getp(baseSpecies, "heightm") * 10)))), 10), "originalSpecies": JS.getp(formeChangeSpecies, "name"), "requiredItem": JS.getp(formeChangeSpecies, "requiredItem")}
	var statId = null
	for _k1 in JS.keys(JS.getp(formeChangeSpecies, "baseStats")):
		statId = _k1
		JS.setp(JS.getp(deltas, "baseStats"), statId, (JS.to_num(JS.getp(JS.getp(formeChangeSpecies, "baseStats"), statId)) - JS.to_num(JS.getp(JS.getp(baseSpecies, "baseStats"), statId))))
	var formeType = JS.NULL
	if (JS.getp(baseSpecies, "name") == "Arceus"):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 0))
		formeType = "Primary"
	elif (JS.getp(baseSpecies, "name") == "Silvally"):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 0))
		formeType = "Tertiary"
	elif (JS.getp(formeChangeSpecies, "types").size() > JS.getp(baseSpecies, "types").size()):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 1))
	elif (JS.getp(formeChangeSpecies, "types").size() < JS.getp(baseSpecies, "types").size()):
		JS.setp(deltas, "type", ("mono" if JS.call_method(this_.battle.ruleTable, "has", ["mixandmegaoldaggronite"]) else JS.getp(JS.getp(baseSpecies, "types"), 0)))
	elif (not JS.seq(JS.getp(JS.getp(formeChangeSpecies, "types"), 1), JS.getp(JS.getp(baseSpecies, "types"), 1))):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 1))
	elif (not JS.seq(JS.getp(JS.getp(formeChangeSpecies, "types"), 0), JS.getp(JS.getp(baseSpecies, "types"), 0))):
		JS.setp(deltas, "type", JS.getp(JS.getp(formeChangeSpecies, "types"), 0))
		formeType = "Primary"
		JS.setp(deltas, "isMega", true)
	if ((JS.getp(formeChangeSpecies, "isMega")) and (not (formeType))):
		formeType = "Mega"
	if JS.getp(formeChangeSpecies, "isPrimal"):
		formeType = "Primal"
	if JS.getp(formeChangeSpecies, "name").ends_with("Crowned"):
		formeType = "Crowned"
	if formeType:
		JS.setp(deltas, "formeType", formeType)
	if ((((((not (JS.getp(deltas, "formeType"))) and (JS.getp(JS.getp(formeChangeSpecies, "abilities"), "H")))) and (pokemon))) and (JS.seq(JS.getp(JS.getp(pokemon.baseSpecies, "abilities"), "H"), JS.getp(pokemon.getAbility(), "name")))):
		JS.setp(deltas, "ability", JS.getp(JS.getp(formeChangeSpecies, "abilities"), "H"))
	return deltas

static func _actions_mutateOriginalSpecies_6(this_, speciesOrForme = null, deltas = null):
	if not (JS.truthy(deltas)):
		JS.throw_error(JS.error("Must specify deltas!", "TypeError"))
		return null
	var species = JS.call_fn(this_.dex.deepClone, this_.dex, [this_.dex.species.get_(speciesOrForme)])
	JS.setp(species, "abilities", {"0": JS.getp(deltas, "ability")})
	if JS.seq(JS.getp(deltas, "formeType"), "Primary"):
		var secondType = JS.getp(JS.getp(species, "types"), 1)
		JS.setp(species, "types", [JS.getp(deltas, "type")])
		if ((JS.truthy(secondType)) and ((not JS.seq(secondType, JS.getp(deltas, "type"))))):
			JS.call_method(JS.getp(species, "types"), "push", [secondType])
	elif JS.seq(JS.getp(deltas, "formeType"), "Tertiary"):
		JS.call_method(JS.getp(species, "types"), "push", [JS.getp(deltas, "type")])
	elif JS.seq(JS.getp(JS.getp(species, "types"), 0), JS.getp(deltas, "type")):
		JS.setp(species, "types", [JS.getp(deltas, "type")])
	elif JS.seq(JS.getp(deltas, "type"), "mono"):
		JS.setp(species, "types", [JS.getp(JS.getp(species, "types"), 0)])
	elif JS.truthy(JS.getp(deltas, "type")):
		JS.setp(species, "types", [JS.getp(JS.getp(species, "types"), 0), JS.getp(deltas, "type")])
	var baseStats = JS.getp(species, "baseStats")
	for _k1 in JS.keys(baseStats):
		var statName = _k1
		JS.setp(baseStats, statName, JS.call_fn(this_.battle.clampIntRange, this_.battle, [JS.add(JS.getp(baseStats, statName), JS.getp(JS.getp(deltas, "baseStats"), statName)), 1, 255]))
	JS.setp(species, "weighthg", JS.max_(1, JS.add(JS.getp(species, "weighthg"), JS.getp(deltas, "weighthg"))))
	JS.setp(species, "heightm", JS.max_(0.1, JS.div(((((JS.to_num(JS.getp(species, "heightm")) * 10)) + ((JS.to_num(JS.getp(deltas, "heightm")) * 10)))), 10)))
	JS.setp(species, "originalSpecies", JS.getp(deltas, "originalSpecies"))
	JS.setp(species, "requiredItem", JS.getp(deltas, "requiredItem"))
	if ((JS.seq(JS.getp(deltas, "formeType"), "Mega")) or (JS.truthy(JS.getp(deltas, "isMega")))):
		JS.setp(species, "isMega", true)
	if JS.seq(JS.getp(deltas, "formeType"), "Primal"):
		JS.setp(species, "isPrimal", true)
	return species

