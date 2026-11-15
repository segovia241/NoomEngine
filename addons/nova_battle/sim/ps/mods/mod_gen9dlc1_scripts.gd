class_name PSModGen9dlc1Scripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9dlc1/scripts.ts.

static var Scripts: Dictionary = {
	"gen": 9,
	"inherit": "gen9",
	"actions": {"inherit": true, "terastallize": JSFunction.new(PSModGen9dlc1Scripts._actions_terastallize_1, true)},
	"pokemon": {"inherit": true, "transformInto": JSFunction.new(PSModGen9dlc1Scripts._pokemon_transformInto_2, true)},
}

static func _actions_terastallize_1(this_, pokemon = null):
	if ((pokemon.transformed) and (JS.includes(["Ogerpon", "Terapagos"], JS.getp(pokemon.species, "baseSpecies")))):
		this_.battle.hint("A Pokémon terastallized into Ogerpon or Terapagos cannot terastallize.")
		return null
	if (((((JS.getp(pokemon.species, "baseSpecies") == "Ogerpon")) and (not (JS.includes(["Fire", "Grass", "Rock", "Water"], pokemon.teraType))))) and (((not (pokemon.illusion)) or ((JS.getp(pokemon.illusion.species, "baseSpecies") == "Ogerpon"))))):
		this_.battle.hint("If Ogerpon Terastallizes into a type other than Fire, Grass, Rock, or Water, the game crashes.", false, pokemon.side)
		return null
	if ((pokemon.illusion) and (JS.includes(["Ogerpon", "Terapagos"], JS.getp(pokemon.illusion.species, "baseSpecies")))):
		this_.battle.singleEvent("End", this_.dex.abilities.get_("Illusion"), pokemon.abilityState, pokemon)
	var type = pokemon.teraType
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
		var ogerponSpecies = PSDexDataMod.toID((JS.getp(pokemon.species, "battleOnly") if JS.truthy(JS.getp(pokemon.species, "battleOnly")) else JS.getp(pokemon.species, "id")))
		ogerponSpecies = JS.string(ogerponSpecies) + ("tealtera" if JS.seq(ogerponSpecies, "ogerpon") else "tera")
		pokemon.formeChange(ogerponSpecies, JS.NULL, true)
	if (JS.getp(pokemon.species, "name") == "Terapagos-Terastal"):
		pokemon.formeChange("Terapagos-Stellar", JS.NULL, true)
	if (((((JS.getp(pokemon.species, "baseSpecies") == "Morpeko")) and (not (pokemon.transformed)))) and ((not JS.seq(JS.getp(pokemon.baseSpecies, "id"), JS.getp(pokemon.species, "id"))))):
		pokemon.formeRegression = true
		pokemon.baseSpecies = pokemon.species
		pokemon.details = pokemon.getUpdatedDetails()
	this_.battle.runEvent("AfterTerastallization", pokemon)

static func _pokemon_transformInto_2(this_, pokemon = null, effect = null):
	var species = pokemon.species
	if ((((((((((((((((pokemon.fainted) or (this_.illusion))) or (pokemon.illusion))) or (((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) and ((JS.to_num(this_.battle.gen) >= 5)))))) or (((pokemon.transformed) and ((JS.to_num(this_.battle.gen) >= 2)))))) or (((this_.transformed) and ((JS.to_num(this_.battle.gen) >= 5)))))) or ((JS.getp(species, "name") == "Eternatus-Eternamax")))) or (((JS.includes(["Ogerpon", "Terapagos"], JS.getp(species, "baseSpecies"))) and (((this_.terastallized) or (pokemon.terastallized))))))) or (JS.seq(this_.terastallized, "Stellar"))):
		return false
	if (((this_.battle.dex.currentMod == "gen1stadium")) and ((((JS.getp(species, "name") == "Ditto")) or ((((JS.getp(this_.species, "name") == "Ditto")) and (JS.includes(pokemon.moves, "transform"))))))):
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
	if this_.terastallized:
		this_.knownType = true
		this_.apparentType = this_.terastallized
	if (JS.to_num(this_.battle.gen) > 2):
		this_.setAbility(pokemon.ability, this_, JS.NULL, true, true)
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

