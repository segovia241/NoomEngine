class_name PSModGen9randomtandemScripts
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9randomtandem/scripts.ts.

static var tandems = null
static var Scripts: Dictionary = {
	"gen": 9,
	"start": JSFunction.new(PSModGen9randomtandemScripts._Scripts_start_1, true),
}

static func _static_init() -> void:
	tandems = JS.require("data/mods/gen9randomtandem/tandems.json")

static func buildTandemSet(this_, tandem = null):
	var move1 = this_.sample(JS.getp(tandem, "moves"))
	var _f1 = func(move = null):
		return (not JS.seq(move, move1))
	var move2 = this_.sample(JS.filter(JS.getp(tandem, "moves"), _f1))
	var moves = ([] + JS.iter(JS.getp(tandem, "forcedMoves")) + [move1] + [move2])
	var tandomDexSpecies = this_.dex.species.get_(JS.getp(tandem, "species"))
	if JS.truthy(JS.getp(tandomDexSpecies, "battleOnly")):
		tandomDexSpecies = (this_.dex.species.get_(JS.getp(tandomDexSpecies, "battleOnly")) if (JS.type_of(JS.getp(tandomDexSpecies, "battleOnly")) == "string") else this_.dex.species.get_(JS.getp(tandomDexSpecies, "baseSpecies")))
	return {"name": JS.getp(tandomDexSpecies, "baseSpecies"), "species": JS.getp(tandomDexSpecies, "name"), "item": this_.sample(JS.getp(tandem, "items")), "ability": this_.sample(JS.getp(tandem, "abilities")), "gender": (JS.getp(tandem, "gender") if (JS.getp(tandem, "gender")) else this_.sample(["M", "F"])), "nature": (JS.getp(tandem, "nature") if (JS.getp(tandem, "nature")) else "Serious"), "moves": moves, "evs": {"hp": 84, "atk": 84, "def": 84, "spa": 84, "spd": 84, "spe": 84}, "ivs": {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, "level": 100, "shiny": true, "teraType": this_.sample(JS.getp(tandem, "teraTypes")), "happiness": 255, "hpType": "", "pokeball": "", "gigantamax": false, "dynamaxLevel": 10}

static func getBaseSpeciesId(this_, speciesName = null):
	var dex = this_.dex.species.get_(speciesName)
	return (JS.call_fn(this_.toID, this_, [JS.getp(dex, "baseSpecies")]) if JS.getp(dex, "baseSpecies") else JS.getp(dex, "id"))

static func _Scripts_start_1(this_):
	var _it1 = this_.sides
	var _i2 = 0
	while _i2 < _it1.size():
		var side = _it1[_i2]
		_i2 += 1
		var _it3 = side.pokemon
		var _i4 = 0
		while _i4 < _it3.size():
			var pokemon = _it3[_i4]
			_i4 += 1
			var baseSpecies = JS.call_fn(this_.toID, this_, [JS.getp(pokemon.species, "name")])
			if JS.seq(baseSpecies, "keldeoresolute"):
				baseSpecies = "keldeo"
			if JS.seq(baseSpecies, "dudunsparcethreesegment"):
				baseSpecies = "dudunsparce"
			if ((not (JS.truthy(JS.getp(PSModGen9randomtandemScripts.tandems, baseSpecies)))) or (JS.truthy(JS.getp(pokemon.m, "tandem")))):
				continue
			var _f5 = func(p = null):
				return JS.getp(p.baseSpecies, "id")
			var noTandem = JSSet.new(JS.map(side.pokemon, _f5))
			var _f6 = func(t = null):
				return (not noTandem.has(PSModGen9randomtandemScripts.getBaseSpeciesId(this_, JS.getp(t, "species"))))
			var availableTands = JS.filter(JS.getp(PSModGen9randomtandemScripts.tandems, baseSpecies), _f6)
			if not (JS.truthy(availableTands.size())):
				continue
			var unbuiltTandem1 = this_.sample(availableTands)
			noTandem.add(PSModGen9randomtandemScripts.getBaseSpeciesId(this_, JS.getp(unbuiltTandem1, "species")))
			var _f7 = func(t_2 = null):
				return (not JS.seq(t_2, unbuiltTandem1))
			var remainingTands = JS.filter(availableTands, _f7)
			var tandem1 = side.addPokemon(PSModGen9randomtandemScripts.buildTandemSet(this_, unbuiltTandem1))
			if tandem1:
				JS.setp(tandem1.m, "tandem", true)
			if JS.truthy(remainingTands.size()):
				var _f8 = func(t_3 = null):
					return (not noTandem.has(PSModGen9randomtandemScripts.getBaseSpeciesId(this_, JS.getp(t_3, "species"))))
				var tandem2Possible = JS.filter(remainingTands, _f8)
				var unbuiltTandem2 = this_.sample((tandem2Possible if JS.truthy(tandem2Possible.size()) else remainingTands))
				var tandem2 = side.addPokemon(PSModGen9randomtandemScripts.buildTandemSet(this_, unbuiltTandem2))
				if tandem2:
					JS.setp(tandem2.m, "tandem", true)
	if this_.deserialized:
		return null
	var _f9 = func(side_2 = null):
		return (not not (side_2))
	if not (JS.every(this_.sides, _f9)):
		JS.throw_error(JS.error(("Missing sides: " + JS.join(this_.sides, ",")), "Error"))
		return null
	if this_.started:
		JS.throw_error(JS.error("Battle already started", "Error"))
		return null
	var format = this_.format
	this_.started = true
	JS.getp(this_.sides, 1).foe = JS.getp(this_.sides, 0)
	JS.getp(this_.sides, 0).foe = JS.getp(this_.sides, 1)
	this_.add("gen", this_.gen)
	this_.add("tier", JS.getp(format, "name"))
	if this_.rated:
		if JS.seq(this_.rated, "Rated battle"):
			this_.rated = true
		this_.add("rated", (this_.rated if (JS.type_of(this_.rated) == "string") else ""))
	(null if JS.nullish(JS.getp(format, "onBegin")) else JS.call_fn(JS.getp(format, "onBegin"), this_, []))
	var _it10 = JS.iter(JS.call_method(this_.ruleTable, "keys", []))
	var _i11 = 0
	while _i11 < _it10.size():
		var rule = _it10[_i11]
		_i11 += 1
		if "+*-!".contains(JS.char_at(rule, 0)):
			continue
		var subFormat = this_.dex.formats.get_(rule)
		(null if JS.nullish(JS.getp(subFormat, "onBegin")) else JS.call_fn(JS.getp(subFormat, "onBegin"), this_, []))
	var _f12 = func(side_3 = null):
		return (not JS.getp(side_3.pokemon, 0))
	if JS.some(this_.sides, _f12):
		JS.throw_error(JS.error("Battle not started: A player has an empty team.", "Error"))
		return null
	if this_.debugMode:
		this_.checkEVBalance()
	if JS.truthy(JS.getp(format, "customRules")):
		var plural = ("" if JS.seq(JS.getp(format, "customRules").size(), 1) else "s")
		var open = (" open" if (JS.getp(format, "customRules").size() <= 5) else "")
		this_.add(("raw|<div class=\"infobox\"><details class=\"readmore\"" + open + "><summary><strong>" + JS.string(JS.getp(format, "customRules").size()) + " custom rule" + plural + ":</strong></summary> " + JS.join(JS.getp(format, "customRules"), ", ") + "</details></div>"))
	this_.runPickTeam()
	this_.queue.addChoice({"choice": "start"})
	this_.midTurn = true
	if not (this_.requestState):
		this_.turnLoop()

