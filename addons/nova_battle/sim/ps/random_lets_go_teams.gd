class_name PSRandomLetsGoTeams
extends PSRandomBDSPTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen7letsgo/teams.ts (RandomLetsGoTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomLetsGoTeams = {"moveEnforcementCheckers": true, "randomData": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomData = JS.require("data/random-battles/gen7letsgo/data.json")
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		return (not JS.truthy(JS.call_method(counter, "get", ["Dark"])))
	var _t10 = _f1
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dragon"])))
	var _t11 = _f2
	var _f3 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Electric"])))
	var _t12 = _f3
	var _f4 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_4, "get", ["Fighting"])))) and (((not (not (counter_4.setupType))) or (not (JS.truthy(JS.call_method(counter_4, "get", ["Status"]))))))))
	var _t13 = _f4
	var _f5 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fire"])))
	var _t14 = _f5
	var _f6 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return ((not (types_6.has("Dark"))) and (not (JS.truthy(JS.call_method(counter_6, "get", ["Ghost"])))))
	var _t15 = _f6
	var _f7 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Ground"])))
	var _t16 = _f7
	var _f8 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Ice"])))
	var _t17 = _f8
	var _f9 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return ((not (JS.truthy(JS.call_method(counter_9, "get", ["Water"])))) or (not (JS.truthy(JS.call_method(counter_9, "get", ["stab"])))))
	self.moveEnforcementCheckers = {"Dark": _t10, "Dragon": _t11, "Electric": _t12, "Fighting": _t13, "Fire": _t14, "Ghost": _t15, "Ground": _t16, "Ice": _t17, "Water": _f9}

func shouldCullMove(move = null, types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, _unused1 = null, _unused2 = null):
	var _sw1 = JS.getp(move, "id")
	if JS.seq(_sw1, "bulkup") or JS.seq(_sw1, "swordsdance"):
		return {"cull": ((((((not (counter.setupType == "Physical"))) or ((JS.call_method(counter, "get", ["physicalsetup"]) > 1)))) or (((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["physicalpool"])) < 2)))), "isSetup": true}
	elif JS.seq(_sw1, "calmmind") or JS.seq(_sw1, "nastyplot") or JS.seq(_sw1, "quiverdance"):
		return {"cull": ((((((not (counter.setupType == "Special"))) or ((JS.call_method(counter, "get", ["specialsetup"]) > 1)))) or (((JS.call_method(counter, "get", ["Special"]) + JS.call_method(counter, "get", ["specialpool"])) < 2)))), "isSetup": true}
	elif JS.seq(_sw1, "growth") or JS.seq(_sw1, "shellsmash"):
		return {"cull": ((((not (counter.setupType == "Mixed"))) or (((((counter.damagingMoves.size + JS.call_method(counter, "get", ["physicalpool"])) + JS.call_method(counter, "get", ["specialpool"]))) < 2)))), "isSetup": true}
	elif JS.seq(_sw1, "agility"):
		return {"cull": (((JS.to_num(counter.damagingMoves.size) < 2)) and (not (counter.setupType))), "isSetup": (not counter.setupType)}
	elif JS.seq(_sw1, "dragontail"):
		var _f2 = func(m = null):
			return moves.has(m)
		return {"cull": (((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (JS.some(["encore", "roar", "whirlwind"], _f2))))}
	elif JS.seq(_sw1, "fakeout") or JS.seq(_sw1, "uturn") or JS.seq(_sw1, "teleport"):
		return {"cull": ((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (moves.has("substitute")))}
	elif JS.seq(_sw1, "haze") or JS.seq(_sw1, "leechseed") or JS.seq(_sw1, "roar") or JS.seq(_sw1, "whirlwind"):
		return {"cull": ((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (moves.has("dragontail")))}
	elif JS.seq(_sw1, "protect"):
		var _f3 = func(m_2 = null):
			return moves.has(m_2)
		return {"cull": ((not (not (counter.setupType))) or (JS.some(["rest", "lightscreen", "reflect"], _f3)))}
	elif JS.seq(_sw1, "seismictoss"):
		return {"cull": (((JS.to_num(counter.damagingMoves.size) > 1)) or (not (not (counter.setupType))))}
	elif JS.seq(_sw1, "stealthrock"):
		return {"cull": ((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (not (not (JS.truthy(JS.getp(teamDetails, "stealthRock"))))))}
	elif JS.seq(_sw1, "leechlife") or JS.seq(_sw1, "substitute"):
		return {"cull": moves.has("uturn")}
	elif JS.seq(_sw1, "dragonpulse"):
		return {"cull": ((moves.has("dragontail")) or (moves.has("outrage")))}
	elif JS.seq(_sw1, "thunderbolt"):
		return {"cull": moves.has("thunder")}
	elif JS.seq(_sw1, "flareblitz") or JS.seq(_sw1, "flamethrower"):
		return {"cull": ((moves.has("fireblast")) or (moves.has("firepunch")))}
	elif JS.seq(_sw1, "megadrain"):
		return {"cull": ((moves.has("petaldance")) or (moves.has("powerwhip")))}
	elif JS.seq(_sw1, "bonemerang"):
		return {"cull": moves.has("earthquake")}
	elif JS.seq(_sw1, "icebeam"):
		return {"cull": moves.has("blizzard")}
	elif JS.seq(_sw1, "rockslide"):
		return {"cull": moves.has("stoneedge")}
	elif JS.seq(_sw1, "hydropump") or JS.seq(_sw1, "willowisp"):
		return {"cull": moves.has("scald")}
	elif JS.seq(_sw1, "surf"):
		return {"cull": ((moves.has("hydropump")) or (moves.has("scald")))}
	if (((not JS.seq(JS.getp(move, "priority"), 0))) and (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"])))))):
		return {"cull": true}
	if (((((JS.getp(move, "category") == "Physical")) and ((counter.setupType == "Special")))) or ((((JS.getp(move, "category") == "Special")) and ((counter.setupType == "Physical"))))):
		if ((((not (types.has(JS.getp(move, "type")))) or ((JS.call_method(counter, "get", ["stab"]) > 1)))) or ((JS.call_method(counter, "get", [JS.getp(move, "category")]) < 2))):
			return {"cull": true}
	return {"cull": false}

func randomSet(species = null, teamDetails = null, _unused1 = null):
	if teamDetails == null:
		teamDetails = {}
	species = self.dex.species.get_(species)
	var forme = JS.getp(species, "name")
	if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
		forme = JS.getp(species, "battleOnly")
	var data = JS.getp(self.randomData, JS.getp(species, "id"))
	var movePool = ([] + JS.iter(((JS.getp(data, "moves") if JS.truthy(JS.getp(data, "moves")) else self.dex.species.getMovePool(JS.getp(species, "id"))))))
	var types = JSSet.new(JS.getp(species, "types"))
	var moves = JSSet.new()
	var counter = null
	while true:
		while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
			var moveid = self.sampleNoReplace(movePool)
			moves.add(moveid)
		counter = self.queryMoves(moves, JS.getp(species, "types"), [], movePool)
		var _it1 = JS.iter(moves)
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid_2 = _it1[_i2]
			_i2 += 1
			var move = self.dex.moves.get_(moveid_2)
			var _t3 = self.shouldCullMove(move, types, moves, [], counter, movePool, teamDetails)
			var cull = JS.getp(_t3, "cull")
			var isSetup = JS.getp(_t3, "isSetup")
			if ((((((((((not (isSetup)) and (counter.setupType))) and ((not (counter.setupType == "Mixed"))))) and ((not JS.seq(JS.getp(move, "category"), counter.setupType))))) and ((JS.call_method(counter, "get", [counter.setupType]) < 2)))) and ((((not (JS.getp(move, "category") == "Status"))) or (((((JS.call_method(counter, "get", [counter.setupType]) + JS.call_method(counter, "get", ["Status"])) > 3)) and (((JS.call_method(counter, "get", ["physicalsetup"]) + JS.call_method(counter, "get", ["specialsetup"])) < 2))))))):
				cull = true
			var _t4 = ((not (JS.truthy(JS.getp(move, "damage")))) and ((((not (JS.getp(move, "category") == "Status"))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "heal")))))))
			var _t9 = _t4
			if (_t9):
				var _t5 = (((JS.getp(move, "category") == "Status")) or (not (types.has(JS.getp(move, "type")))))
				var _t6 = (_t5 if (_t5) else JS.getp(move, "selfSwitch"))
				var _t8 = _t6
				if not (_t8):
					var _t7 = ((JS.to_num(JS.getp(move, "basePower")) < 40) if JS.truthy(JS.getp(move, "basePower")) else JS.getp(move, "basePower"))
					_t8 = ((not JS.truthy(JS.getp(move, "multihit"))) if JS.truthy(_t7) else _t7)
				_t9 = (_t8)
			var moveIsRejectable = _t9
			if ((((((((JS.truthy(moveIsRejectable)) and (not (cull)))) and (not (isSetup)))) and (((JS.call_method(counter, "get", ["physicalsetup"]) + JS.call_method(counter, "get", ["specialsetup"])) < 2)))) and (((((((not (counter.setupType)) or ((counter.setupType == "Mixed")))) or ((((not JS.seq(JS.getp(move, "category"), counter.setupType))) and ((not (JS.getp(move, "category") == "Status"))))))) or (((JS.call_method(counter, "get", [counter.setupType]) + JS.call_method(counter, "get", ["Status"])) > 3))))):
				if ((((JS.seq(counter.damagingMoves.size, 0)) or (not (JS.truthy(JS.call_method(counter, "get", ["stab"])))))) and (((JS.truthy(JS.call_method(counter, "get", ["physicalpool"]))) or (JS.truthy(JS.call_method(counter, "get", ["specialpool"])))))):
					cull = true
				else:
					var _it10 = JS.iter(types)
					var _i11 = 0
					while _i11 < _it10.size():
						var type = _it10[_i11]
						_i11 += 1
						if (null if JS.nullish(JS.getp(self.moveEnforcementCheckers, type)) else JS.call_method(self.moveEnforcementCheckers, JS.key(type), [movePool, moves, [], types, counter, species, teamDetails])):
							cull = true
			if ((cull) and (JS.truthy(movePool.size()))):
				moves.delete(moveid_2)
				break
		if not ((((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size())))):
			break
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	if ((not (JS.truthy(JS.call_method(counter, "get", ["Physical"])))) and (not (moves.has("transform")))):
		JS.setp(ivs, "atk", 0)
	var requiredItem = (JS.getp(species, "requiredItem") if (JS.getp(species, "requiredItem")) else ((self.sample(JS.getp(species, "requiredItems")) if JS.truthy(JS.getp(species, "requiredItems")) else JS.NULL)))
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "level": (self.adjustLevel if JS.truthy(self.adjustLevel) else 100), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "happiness": 70, "shiny": self.randomChance(1, 1024), "item": ((requiredItem if (requiredItem) else "")), "ability": "No Ability", "evs": {"hp": 20, "atk": 20, "def": 20, "spa": 20, "spd": 20, "spe": 20}, "moves": JS.array_from(moves), "ivs": ivs}

func randomTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var pokemon = []
	var pokemonPool = []
	for _k1 in JS.keys(JS.getp(self.dex.data, "FormatsData")):
		var id = _k1
		var species = self.dex.species.get_(id)
		if (((((((((((JS.to_num(JS.getp(species, "num")) < 1)) or ((((JS.to_num(JS.getp(species, "num")) > 151)) and (not (JS.includes([808, 809], JS.getp(species, "num")))))))) or ((JS.to_num(JS.getp(species, "gen")) > 7)))) or (JS.getp(species, "nfe")))) or (not (JS.truthy((null if JS.nullish(JS.getp(self.randomData, JS.getp(species, "id"))) else JS.getp(JS.getp(self.randomData, JS.getp(species, "id")), "moves"))))))) or (((self.forceMonotype) and (not (JS.includes(JS.getp(species, "types"), self.forceMonotype)))))):
			continue
		pokemonPool.append(id)
	var typeCount = {}
	var typeComboCount = {}
	var baseFormes = {}
	var teamDetails = {}
	while ((JS.truthy(pokemonPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species_2 = self.dex.species.get_(self.sampleNoReplace(pokemonPool))
		if not (JS.getp(species_2, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species_2, "baseSpecies"))):
			continue
		var types = JS.getp(species_2, "types")
		var skip = false
		var _it2 = JS.getp(species_2, "types")
		var _i3 = 0
		while _i3 < _it2.size():
			var type = _it2[_i3]
			_i3 += 1
			if (((JS.to_num(JS.getp(typeCount, type)) > 1)) and (self.randomChance(4, 5))):
				skip = true
				break
		if skip:
			continue
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		if ((not (self.forceMonotype)) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= 1))):
			continue
		var set_ = self.randomSet(species_2, teamDetails)
		pokemon.append(set_)
		JS.setp(baseFormes, JS.getp(species_2, "baseSpecies"), 1)
		var _it4 = types
		var _i5 = 0
		while _i5 < _it4.size():
			var type_2 = _it4[_i5]
			_i5 += 1
			if JS.has_key(typeCount, type_2):
				JS.setp(typeCount, type_2, JS.to_num(JS.getp(typeCount, type_2)) + 1)
			else:
				JS.setp(typeCount, type_2, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		if JS.includes(JS.getp(set_, "moves"), "stealthrock"):
			JS.setp(teamDetails, "stealthRock", 1)
		if JS.includes(JS.getp(set_, "moves"), "rapidspin"):
			JS.setp(teamDetails, "rapidSpin", 1)
	return pokemon

