class_name PSRandomGen2Teams
extends PSRandomGen3Teams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen2/teams.ts (RandomGen2Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomGen2Teams = {"moveEnforcementCheckers": true, "noStab": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen2/sets.json")
	self.noStab = PSRandomBattlesGen2TeamsMod.NO_STAB
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		return (not JS.truthy(JS.call_method(counter, "get", ["Electric"])))
	var _t11 = _f1
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Fire"])))
	var _t12 = _f2
	var _f3 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null, species = null):
		return (((not (JS.truthy(JS.call_method(counter_3, "get", ["Flying"])))) and (JS.includes(["gligar", "murkrow", "xatu"], JS.getp(species, "id")))))
	var _t13 = _f3
	var _f4 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Ground"])))
	var _t14 = _f4
	var _f5 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Ice"])))
	var _t15 = _f5
	var _f6 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Normal"])))
	var _t16 = _f6
	var _f7 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Poison"])))
	var _t17 = _f7
	var _f8 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null, species_2 = null):
		return ((not (JS.truthy(JS.call_method(counter_8, "get", ["Psychic"])))) and ((not JS.seq(JS.getp(species_2, "id"), "starmie"))))
	var _t18 = _f8
	var _f9 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null, species_3 = null):
		return ((not (JS.truthy(JS.call_method(counter_9, "get", ["Rock"])))) and ((not JS.seq(JS.getp(species_3, "id"), "magcargo"))))
	var _t19 = _f9
	var _f10 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null):
		return (not JS.truthy(JS.call_method(counter_10, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Electric": _t11, "Fire": _t12, "Flying": _t13, "Ground": _t14, "Ice": _t15, "Normal": _t16, "Poison": _t17, "Psychic": _t18, "Rock": _t19, "Water": _f10}

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, _unused1 = null):
	if abilities == null:
		abilities = {}
	var hasHiddenPower = false
	var _it1 = JS.iter(moves)
	var _i2 = 0
	while _i2 < _it1.size():
		var move = _it1[_i2]
		_i2 += 1
		if move.begins_with("hiddenpower"):
			hasHiddenPower = true
	if hasHiddenPower:
		var movePoolHasHiddenPower = true
		while movePoolHasHiddenPower:
			movePoolHasHiddenPower = false
			var _it3 = movePool
			var _i4 = 0
			while _i4 < _it3.size():
				var moveid = _it3[_i4]
				_i4 += 1
				if moveid.begins_with("hiddenpower"):
					self.fastPop(movePool, JS.index_of(movePool, moveid))
					movePoolHasHiddenPower = true
					break
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it5 = PSRandomBattlesGen2TeamsMod.MOVE_PAIRS
		var _i6 = 0
		while _i6 < _it5.size():
			var pair = _it5[_i6]
			_i6 += 1
			if ((JS.includes(movePool, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				self.fastPop(unpairedMoves, JS.index_of(unpairedMoves, JS.getp(pair, 0)))
				self.fastPop(unpairedMoves, JS.index_of(unpairedMoves, JS.getp(pair, 1)))
		if JS.seq(unpairedMoves.size(), 1):
			self.fastPop(movePool, JS.index_of(movePool, JS.getp(unpairedMoves, 0)))
	if JS.seq(moves.size, (self.maxMoveCount - 1)):
		var _it7 = PSRandomBattlesGen2TeamsMod.MOVE_PAIRS
		var _i8 = 0
		while _i8 < _it7.size():
			var pair_2 = _it7[_i8]
			_i8 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	if JS.truthy(JS.getp(teamDetails, "spikes")):
		if JS.includes(movePool, "spikes"):
			self.fastPop(movePool, JS.index_of(movePool, "spikes"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "rapidSpin")):
		if JS.includes(movePool, "rapidspin"):
			self.fastPop(movePool, JS.index_of(movePool, "rapidspin"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "statusCure")):
		if JS.includes(movePool, "healbell"):
			self.fastPop(movePool, JS.index_of(movePool, "healbell"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	var incompatiblePairs = [[PSRandomBattlesGen2TeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen2TeamsMod.PHYSICAL_SETUP], [PSRandomBattlesGen2TeamsMod.SETUP, "haze"], ["bodyslam", "thunderwave"], [["stunspore", "thunderwave"], "toxic"], ["surf", "hydropump"], [["bodyslam", "return"], ["bodyslam", "doubleedge"]], ["fireblast", "flamethrower"], ["thunder", "thunderbolt"]]
	var _it9 = incompatiblePairs
	var _i10 = 0
	while _i10 < _it9.size():
		var pair_3 = _it9[_i10]
		_i10 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	if not (role.contains("Bulky")):
		self.incompatibleMoves(moves, movePool, ["rest", "sleeptalk"], "roar")

func randomMoveset(types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, preferredType = null, role = null, _unused1 = null):
	var preferredTypes = (JS.split(preferredType, ",") if preferredType else [])
	var moves = JSSet.new()
	var counter = [self.queryMoves(moves, species, preferredType, abilities)]
	self.cullMovePool(types, moves, abilities, counter[0], movePool, teamDetails, species, isLead, preferredType, role)
	if (movePool.size() <= JS.to_num(self.maxMoveCount)):
		while JS.truthy(movePool.size()):
			var moveid = self.sample(movePool)
			counter[0] = self.addMove(moveid, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		return moves
	var _f1 = func(checkerName = null):
		if not (JS.truthy(JS.getp(self.moveEnforcementCheckers, checkerName))):
			return false
		return JS.call_method(self.moveEnforcementCheckers, JS.key(checkerName), [movePool, moves, abilities, types, counter[0], species, teamDetails, isLead, false, preferredType, role])
	var runEnforcementChecker = _f1
	if JS.getp(species, "requiredMove"):
		var move = JS.getp(self.dex.moves.get_(JS.getp(species, "requiredMove")), "id")
		counter[0] = self.addMove(move, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it2 = ["destinybond", "explosion", "present", "spikes", "spore"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(movePool, "batonpass")) and (JS.seq(JS.getp(species, "id"), "smeargle"))):
		counter[0] = self.addMove("batonpass", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it4 = preferredTypes
	var _i5 = 0
	while _i5 < _it4.size():
		var type = _it4[_i5]
		_i5 += 1
		if not (JS.truthy(JS.call_method(counter[0], "get", [type]))):
			var stabMoves = []
			var _it6 = movePool
			var _i7 = 0
			while _i7 < _it6.size():
				var moveid_3 = _it6[_i7]
				_i7 += 1
				var move_2 = self.dex.moves.get_(moveid_3)
				var moveType = self.getMoveType(move_2, species, abilities, preferredType)
				if ((((not (JS.includes(self.noStab, moveid_3))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback"))))))) and (JS.seq(type, moveType))):
					stabMoves.append(moveid_3)
			if JS.truthy(stabMoves.size()):
				var moveid_4 = self.sample(stabMoves)
				counter[0] = self.addMove(moveid_4, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it8 = JS.iter(types)
	var _i9 = 0
	while _i9 < _it8.size():
		var type_2 = _it8[_i9]
		_i9 += 1
		var stabMoves_2 = []
		var _it10 = movePool
		var _i11 = 0
		while _i11 < _it10.size():
			var moveid_5 = _it10[_i11]
			_i11 += 1
			var move_3 = self.dex.moves.get_(moveid_5)
			var moveType_2 = self.getMoveType(move_3, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_5))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type_2, moveType_2))):
				stabMoves_2.append(moveid_5)
		while JS.invoke(runEnforcementChecker, [type_2]):
			if not (JS.truthy(stabMoves_2.size())):
				break
			var moveid_6 = self.sampleNoReplace(stabMoves_2)
			counter[0] = self.addMove(moveid_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it12 = movePool
		var _i13 = 0
		while _i13 < _it12.size():
			var moveid_7 = _it12[_i13]
			_i13 += 1
			var move_4 = self.dex.moves.get_(moveid_7)
			var moveType_3 = self.getMoveType(move_4, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_7))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (types.has(moveType_3))):
				stabMoves_3.append(moveid_7)
		if JS.truthy(stabMoves_3.size()):
			var moveid_8 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_8, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup"], role):
		var _f14 = func(moveid_9 = null):
			return JS.includes(PSRandomBattlesGen2TeamsMod.RECOVERY_MOVES, moveid_9)
		var recoveryMoves = JS.filter(movePool, _f14)
		if JS.truthy(recoveryMoves.size()):
			var moveid_10 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_10, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		if JS.includes(movePool, "rest"):
			counter[0] = self.addMove("rest", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		if JS.includes(movePool, "sleeptalk"):
			counter[0] = self.addMove("sleeptalk", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if role.contains("Setup"):
		var _f15 = func(moveid_11 = null):
			return ((JS.includes(PSRandomBattlesGen2TeamsMod.SETUP, moveid_11)) and ((not (moveid_11 == "agility"))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f15)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_12 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		else:
			if JS.includes(movePool, "agility"):
				counter[0] = self.addMove("agility", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Thief user"):
		if JS.includes(movePool, "thief"):
			counter[0] = self.addMove("thief", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((not (JS.truthy(counter[0].damagingMoves.size))) and (not (moves.has("present")))):
		var attackingMoves = []
		var _it16 = movePool
		var _i17 = 0
		while _i17 < _it16.size():
			var moveid_13 = _it16[_i17]
			_i17 += 1
			var move_5 = self.dex.moves.get_(moveid_13)
			if ((not (JS.includes(self.noStab, moveid_13))) and ((not (JS.getp(move_5, "category") == "Status")))):
				attackingMoves.append(moveid_13)
		if JS.truthy(attackingMoves.size()):
			var moveid_14 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Fast Attacker", "Setup Sweeper", "Bulky Attacker"], role):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it18 = movePool
			var _i19 = 0
			while _i19 < _it18.size():
				var moveid_15 = _it18[_i19]
				_i19 += 1
				var move_6 = self.dex.moves.get_(moveid_15)
				var moveType_4 = self.getMoveType(move_6, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_15))) and (((JS.truthy(JS.getp(move_6, "basePower"))) or (JS.truthy(JS.getp(move_6, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_4)):
						coverageMoves.append(moveid_15)
			if JS.truthy(coverageMoves.size()):
				var moveid_16 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_17 = self.sample(movePool)
		counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var _it20 = PSRandomBattlesGen2TeamsMod.MOVE_PAIRS
		var _i21 = 0
		while _i21 < _it20.size():
			var pair = _it20[_i21]
			_i21 += 1
			if ((JS.seq(moveid_17, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
			if ((JS.seq(moveid_17, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	return moves

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	if JS.seq(JS.getp(species, "id"), "ditto"):
		return "Metal Powder"
	if JS.seq(JS.getp(species, "id"), "marowak"):
		return "Thick Club"
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if moves.has("thief"):
		return ""
	if moves.has("flail"):
		return "Pink Bow"
	if moves.has("reversal"):
		return "Black Belt"
	if ((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and (not (role.contains("Bulky")))):
		return "Mint Berry"
	if ((((moves.has("bellydrum")) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (self.randomChance(1, 2))):
		return "Miracle Berry"
	return "Leftovers"

func randomSet(species = null, teamDetails = null, isLead = null, _unused1 = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	species = self.dex.species.get_(species)
	var forme = self.getForme(species)
	var sets = JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets")
	var set_ = self.sampleIfArray(sets)
	var role = JS.getp(set_, "role")
	var movePool = JS.array_from(JS.getp(set_, "movepool"))
	var preferredTypes = JS.getp(set_, "preferredTypes")
	var preferredType = (JS.join(preferredTypes) if JS.truthy(preferredTypes) else "")
	var ability = ""
	var item = null
	var evs = {"hp": 255, "atk": 255, "def": 255, "spa": 255, "spd": 255, "spe": 255}
	var ivs = {"hp": 30, "atk": 30, "def": 30, "spa": 30, "spd": 30, "spe": 30}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities = []
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	var level = self.getLevel(species)
	var hasHiddenPower = false
	var _it1 = JS.iter(moves)
	var _i2 = 0
	while _i2 < _it1.size():
		var move = _it1[_i2]
		_i2 += 1
		if move.begins_with("hiddenpower"):
			hasHiddenPower = true
	if hasHiddenPower:
		var hpType = null
		var _it3 = JS.iter(moves)
		var _i4 = 0
		while _i4 < _it3.size():
			var move_2 = _it3[_i4]
			_i4 += 1
			if move_2.begins_with("hiddenpower"):
				hpType = JS.substr(move_2, 11)
		if not (hpType):
			JS.throw_error(JS.error("hasHiddenPower is true, but no Hidden Power move was found.", "Error"))
			return null
		var hpIVs = {"dragon": {"def": 28}, "ice": {"def": 26}, "psychic": {"def": 24}, "electric": {"atk": 28}, "grass": {"atk": 28, "def": 28}, "water": {"atk": 28, "def": 26}, "fire": {"atk": 28, "def": 24}, "steel": {"atk": 26}, "ghost": {"atk": 26, "def": 28}, "bug": {"atk": 26, "def": 26}, "rock": {"atk": 26, "def": 24}, "ground": {"atk": 24}, "poison": {"atk": 24, "def": 28}, "flying": {"atk": 24, "def": 26}, "fighting": {"atk": 24, "def": 24}}
		var iv = null
		for _k5 in JS.keys(JS.getp(hpIVs, hpType)):
			iv = _k5
			JS.setp(ivs, iv, JS.getp(JS.getp(hpIVs, hpType), iv))
		if ((JS.seq(JS.getp(ivs, "atk"), 28)) or (JS.seq(JS.getp(ivs, "atk"), 24))):
			JS.setp(ivs, "hp", 14)
		if ((JS.seq(JS.getp(ivs, "def"), 28)) or (JS.seq(JS.getp(ivs, "def"), 24))):
			JS.setp(ivs, "hp", JS.getp(ivs, "hp") - 8)
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((moves.has("substitute")) and ((not (item == "Leftovers")))):
			if (JS.mod(hp, 4) > 0):
				break
		elif ((moves.has("bellydrum")) and ((not (item == "Leftovers")))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		else:
			break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "level": level, "moves": shuffledMoves, "ability": "No Ability", "evs": evs, "ivs": ivs, "item": item, "role": role, "shiny": false, "gender": (JS.getp(species, "gender") if JS.getp(species, "gender") else "M")}

func getPokemonCompatibility(species = null, pokemon = null, _unused1 = null):
	var spikesSetters = ["cloyster", "delibird", "qwilfish", "forretress", "smeargle"]
	var incompatibilityList = [[spikesSetters, spikesSetters]]
	var _it1 = incompatibilityList
	var _i2 = 0
	while _i2 < _it1.size():
		var pair = _it1[_i2]
		_i2 += 1
		var monsArrayA = (JS.getp(pair, 0) if (JS.getp(pair, 0) is Array) else [JS.getp(pair, 0)])
		var monsArrayB = (JS.getp(pair, 1) if (JS.getp(pair, 1) is Array) else [JS.getp(pair, 1)])
		if JS.includes(monsArrayB, JS.getp(species, "id")):
			var _f3 = func(m = null):
				return JS.includes(monsArrayA, JS.getp(m, "speciesId"))
			if JS.some(pokemon, _f3):
				return false
		if JS.includes(monsArrayA, JS.getp(species, "id")):
			var _f4 = func(m_2 = null):
				return JS.includes(monsArrayB, JS.getp(m_2, "speciesId"))
			if JS.some(pokemon, _f4):
				return false
	return true

