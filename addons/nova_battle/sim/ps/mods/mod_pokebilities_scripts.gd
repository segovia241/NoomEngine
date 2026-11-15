class_name PSModPokebilitiesScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/pokebilities/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"field": {"suppressingWeather": JSFunction.new(PSModPokebilitiesScripts._field_suppressingWeather_1, true)},
	"pokemon": {"ignoringAbility": JSFunction.new(PSModPokebilitiesScripts._pokemon_ignoringAbility_2, true), "hasAbility": JSFunction.new(PSModPokebilitiesScripts._pokemon_hasAbility_3, true), "transformInto": JSFunction.new(PSModPokebilitiesScripts._pokemon_transformInto_4, true), "formeChange": JSFunction.new(PSModPokebilitiesScripts._pokemon_formeChange_5, true)},
}

static func _field_suppressingWeather_1(this_):
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var _f3 = func(k = null):
			return JS.getp(this_.battle.dex.abilities.get_(k), "suppressWeather")
		if ((((((pokemon) and (not (pokemon.fainted)))) and (not (pokemon.ignoringAbility())))) and (((JS.getp(pokemon.getAbility(), "suppressWeather")) or (JS.truthy((null if JS.nullish(JS.getp(pokemon.m, "innates")) else JS.call_method(JS.getp(pokemon.m, "innates"), "some", [_f3]))))))):
			return true
	return false

static func _pokemon_ignoringAbility_2(this_):
	if (((JS.to_num(this_.battle.gen) >= 5)) and (not (this_.isActive))):
		return true
	if ((JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "notransform"))) and (this_.transformed)):
		return true
	if JS.truthy(JS.getp(JS.getp(this_.getAbility(), "flags"), "cantsuppress")):
		return false
	if JS.truthy(JS.getp(this_.volatiles, "gastroacid")):
		return true
	if ((((this_.hasItem("Ability Shield")) or (JS.truthy((null if JS.nullish(JS.getp(this_.m, "innates")) else JS.call_method(JS.getp(this_.m, "innates"), "includes", ["neutralizinggas"])))))) or (JS.seq(this_.ability, ("neutralizinggas")))):
		return false
	var _it1 = this_.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((((((((((JS.truthy((null if JS.nullish(JS.getp(pokemon.m, "innates")) else JS.call_method(JS.getp(pokemon.m, "innates"), "includes", ["neutralizinggas"])))) or (JS.seq(pokemon.ability, ("neutralizinggas"))))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "gastroacid")))))) and (not (pokemon.transformed)))) and (not (JS.truthy(JS.getp(pokemon.abilityState, "ending")))))) and (not (JS.truthy(JS.getp(this_.volatiles, "commanding"))))):
			return true
	return false

static func _pokemon_hasAbility_3(this_, ability = null):
	if this_.ignoringAbility():
		return false
	if (ability is Array):
		var _f1 = func(abil = null):
			return this_.hasAbility(abil)
		return JS.some(ability, _f1)
	ability = JS.call_fn(this_.battle.toID, this_.battle, [ability])
	return ((JS.seq(this_.ability, ability)) or (not (not (JS.truthy(JS.getp(this_.volatiles, ("ability:" + ability)))))))

static func _pokemon_transformInto_4(this_, pokemon = null, effect = null):
	var species = pokemon.species
	if ((((((((((((pokemon.fainted) or (this_.illusion))) or (pokemon.illusion))) or (((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) and ((JS.to_num(this_.battle.gen) >= 5)))))) or (((pokemon.transformed) and ((JS.to_num(this_.battle.gen) >= 2)))))) or (((this_.transformed) and ((JS.to_num(this_.battle.gen) >= 5)))))) or ((JS.getp(species, "name") == "Eternatus-Eternamax"))):
		return false
	if not (JS.truthy(this_.setSpecies(species, effect, true))):
		return false
	this_.transformed = true
	this_.weighthg = pokemon.weighthg
	var types = pokemon.getTypes(true, true)
	this_.setType((JS.getp(JS.getp(pokemon.volatiles, "roost"), "typeWas") if JS.truthy(JS.getp(pokemon.volatiles, "roost")) else types), true)
	this_.addedType = pokemon.addedType
	this_.knownType = ((this_.isAlly(pokemon)) and (pokemon.knownType))
	this_.apparentType = pokemon.apparentType
	var statName = null
	for _k1 in JS.keys(this_.storedStats):
		statName = _k1
		JS.setp(this_.storedStats, statName, JS.getp(pokemon.storedStats, statName))
		if JS.truthy(this_.modifiedStats):
			JS.setp(this_.modifiedStats, statName, JS.getp(pokemon.modifiedStats, statName))
	this_.moveSlots = []
	JS.setp(this_.set_, "ivs", ((JS.getp(this_.set_, "ivs") if (JS.to_num(this_.battle.gen) >= 5) else JS.getp(pokemon.set_, "ivs"))))
	this_.hpType = ((this_.hpType if (JS.to_num(this_.battle.gen) >= 5) else pokemon.hpType))
	this_.hpPower = ((this_.hpPower if (JS.to_num(this_.battle.gen) >= 5) else pokemon.hpPower))
	this_.timesAttacked = pokemon.timesAttacked
	var _it2 = JS.iter(JS.entries_of(pokemon.moveSlots))
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var i = JS.getp(_t4, 0)
		var moveSlot = JS.getp(_t4, 1)
		_i3 += 1
		var moveName = JS.getp(moveSlot, "move")
		if JS.seq(JS.getp(moveSlot, "id"), "hiddenpower"):
			moveName = ("Hidden Power " + this_.hpType)
		var move = this_.battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		var pp = JS.min_(5, JS.getp(move, "pp"))
		this_.moveSlots.append({"move": moveName, "id": JS.getp(moveSlot, "id"), "pp": pp, "maxpp": (pp if (JS.to_num(this_.battle.gen) >= 5) else this_.battle.calculatePP(move, (JS.getp(this_.ppUps, i) if JS.truthy(JS.getp(this_.ppUps, i)) else 0))), "target": JS.getp(moveSlot, "target"), "disabled": false, "used": false, "virtual": true})
	var boostName = null
	for _k5 in JS.keys(pokemon.boosts):
		boostName = _k5
		JS.setp(this_.boosts, boostName, JS.getp(pokemon.boosts, boostName))
	if (JS.to_num(this_.battle.gen) >= 6):
		var volatilesToCopy = ["dragoncheer", "focusenergy", "gmaxchistrike", "laserfocus"]
		var _it6 = volatilesToCopy
		var _i7 = 0
		while _i7 < _it6.size():
			var volatile = _it6[_i7]
			_i7 += 1
			this_.removeVolatile(volatile)
		var _it8 = volatilesToCopy
		var _i9 = 0
		while _i9 < _it8.size():
			var volatile_2 = _it8[_i9]
			_i9 += 1
			if JS.truthy(JS.getp(pokemon.volatiles, volatile_2)):
				this_.addVolatile(volatile_2)
				if (volatile_2 == "gmaxchistrike"):
					JS.setp(JS.getp(this_.volatiles, volatile_2), "layers", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "layers"))
				if (volatile_2 == "dragoncheer"):
					JS.setp(JS.getp(this_.volatiles, volatile_2), "hasDragonType", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "hasDragonType"))
	if JS.truthy(effect):
		this_.battle.add("-transform", this_, pokemon, ("[from] " + JS.getp(effect, "fullname")))
	else:
		this_.battle.add("-transform", this_, pokemon)
	if ((this_.terastallized) and ((not JS.seq(this_.terastallized, this_.apparentType)))):
		this_.battle.add("-start", this_, "typechange", this_.terastallized, "[silent]")
		this_.apparentType = this_.terastallized
	if (JS.to_num(this_.battle.gen) > 2):
		this_.setAbility(pokemon.ability, this_, JS.NULL, true)
		if JS.truthy(JS.getp(this_.m, "innates")):
			var _it10 = JS.iter(JS.getp(this_.m, "innates"))
			var _i11 = 0
			while _i11 < _it10.size():
				var innate = _it10[_i11]
				_i11 += 1
				this_.removeVolatile(("ability:" + JS.string(innate)))
		if JS.truthy(JS.getp(pokemon.m, "innates")):
			var _it12 = JS.iter(JS.getp(pokemon.m, "innates"))
			var _i13 = 0
			while _i13 < _it12.size():
				var innate_2 = _it12[_i13]
				_i13 += 1
				this_.addVolatile(("ability:" + JS.string(innate_2)), this_)
	if JS.seq(this_.battle.gen, 4):
		if JS.seq(JS.getp(this_.species, "num"), 487):
			if (((JS.getp(this_.species, "name") == "Giratina")) and (JS.seq(this_.item, "griseousorb"))):
				this_.formeChange("Giratina-Origin")
			elif (((JS.getp(this_.species, "name") == "Giratina-Origin")) and ((not JS.seq(this_.item, "griseousorb")))):
				this_.formeChange("Giratina")
		if JS.seq(JS.getp(this_.species, "num"), 493):
			var item = this_.getItem()
			var targetForme = ((("Arceus-" + JS.getp(item, "onPlate")) if (null if JS.nullish(item) else JS.getp(item, "onPlate")) else "Arceus"))
			if (not JS.seq(JS.getp(this_.species, "name"), targetForme)):
				this_.formeChange(targetForme)
	return true

static func _pokemon_formeChange_5(this_, speciesId = null, source = null, isPermanent = null, message = null):
	if not (JS.truthy(source)):
		source = this_.battle.effect
	var rawSpecies = this_.battle.dex.species.get_(speciesId)
	var species = this_.setSpecies(rawSpecies, source)
	if not (JS.truthy(species)):
		return false
	if (JS.to_num(this_.battle.gen) <= 2):
		return true
	var apparentSpecies = (JS.getp(this_.illusion.species, "name") if this_.illusion else JS.getp(species, "baseSpecies"))
	if isPermanent:
		this_.baseSpecies = rawSpecies
		this_.details = this_.getUpdatedDetails()
		this_.battle.add("detailschange", this_, ((this_.illusion if (this_.illusion) else this_)).details)
		if (JS.getp(source, "effectType") == "Item"):
			this_.canTerastallize = JS.NULL
			if JS.getp(source, "zMove"):
				this_.battle.add("-burst", this_, apparentSpecies, JS.getp(species, "requiredItem"))
				this_.moveThisTurnResult = true
			elif JS.getp(source, "isPrimalOrb"):
				if this_.illusion:
					this_.ability = ""
					this_.battle.add("-primal", this_.illusion)
				else:
					this_.battle.add("-primal", this_)
			else:
				this_.battle.add("-mega", this_, apparentSpecies, JS.getp(species, "requiredItem"))
				this_.moveThisTurnResult = true
		elif (JS.getp(source, "effectType") == "Status"):
			this_.battle.add("-formechange", this_, JS.getp(species, "name"), message)
	else:
		if (JS.getp(source, "effectType") == "Ability"):
			this_.battle.add("-formechange", this_, JS.getp(species, "name"), message, ("[from] ability: " + JS.getp(source, "name")))
		else:
			this_.battle.add("-formechange", this_, (JS.getp(this_.illusion.species, "name") if this_.illusion else JS.getp(species, "name")), message)
	if ((isPermanent) and (not (JS.includes(["disguise", "iceface", "ability:disguise", "ability:iceface"], JS.getp(source, "id"))))):
		if this_.illusion:
			this_.ability = ""
		this_.setAbility(JS.getp(JS.getp(species, "abilities"), "0"), JS.NULL, JS.NULL, true)
		this_.baseAbility = this_.ability
	if ((this_.terastallized) and ((not JS.seq(this_.terastallized, this_.apparentType)))):
		this_.battle.add("-start", this_, "typechange", this_.terastallized, "[silent]")
		this_.apparentType = this_.terastallized
	return true

