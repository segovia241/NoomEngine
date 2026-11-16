class_name PSRandomChampionsTeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/champions/teams.ts (RandomChampionsTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomChampionsTeams = {"cachedStatusMoves": true, "moveEnforcementCheckers": true, "noStab": true, "priorityPokemon": true, "randomDoublesSets": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/champions/sets.json")
	self.randomDoublesSets = JS.require("data/random-battles/champions/doubles-sets.json")
	self.noStab = PSRandomBattlesChampionsTeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesChampionsTeamsMod.PRIORITY_POKEMON
	var _f2 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		var _f1 = func(m = null):
			return types.has(m)
		if JS.some(["Fire", "Steel"], _f1):
			return false
		return (not JS.truthy(JS.call_method(counter, "get", ["Bug"])))
	var _t23 = _f2
	var _f3 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t24 = _f3
	var _f4 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Dragon"])))
	var _t25 = _f4
	var _f5 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Electric"])))
	var _t26 = _f5
	var _f6 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fairy"])))
	var _t27 = _f6
	var _f7 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Fighting"])))
	var _t28 = _f7
	var _f8 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Fire"])))
	var _t29 = _f8
	var _f9 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null, species = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Flying"])))
	var _t30 = _f9
	var _f10 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return (not JS.truthy(JS.call_method(counter_9, "get", ["Ghost"])))
	var _t31 = _f10
	var _f11 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_10, "get", ["Grass"])))) and ((((((((JS.to_num(JS.getp(JS.getp(species_2, "baseStats"), "atk")) >= 100)) or (JS.includes(movePool_10, "leafstorm")))) or (types_10.has("Ghost")))) or (JS.includes(abilities_10, "Seed Sower"))))))
	var _t32 = _f11
	var _f12 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Ground"])))
	var _t33 = _f12
	var _f13 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null):
		return (not JS.truthy(JS.call_method(counter_12, "get", ["Ice"])))
	var _t34 = _f13
	var _f15 = func(movePool_13 = null, moves_13 = null, abilities_13 = null, types_13 = null, counter_13 = null, species_3 = null):
		var _f14 = func(t = null):
			return types_13.has(t)
		return (((not (JS.truthy(JS.call_method(counter_13, "get", ["Normal"])))) and (((((JS.includes(movePool_13, "boomburst")) or (JS.some(["Electric", "Fire", "Ghost", "Grass", "Ground"], _f14)))) or ((JS.getp(species_3, "baseSpecies") == "Squawkabilly"))))))
	var _t35 = _f15
	var _f16 = func(movePool_14 = null, moves_14 = null, abilities_14 = null, types_14 = null, counter_14 = null):
		return (not JS.truthy(JS.call_method(counter_14, "get", ["Poison"])))
	var _t36 = _f16
	var _f19 = func(movePool_15 = null, moves_15 = null, abilities_15 = null, types_15 = null, counter_15 = null, species_4 = null, teamDetails = null, isLead = null, isDoubles = null):
		var _f17 = func(m_2 = null):
			return types_15.has(m_2)
		if JS.some(["Dark", "Ice"], _f17):
			return false
		var _f18 = func(m_3 = null):
			return types_15.has(m_3)
		if ((JS.some(["Water", "Steel"], _f18)) and (not (isDoubles))):
			return false
		return (not JS.truthy(JS.call_method(counter_15, "get", ["Psychic"])))
	var _t37 = _f19
	var _f20 = func(movePool_16 = null, moves_16 = null, abilities_16 = null, types_16 = null, counter_16 = null, species_5 = null):
		return (((not (JS.truthy(JS.call_method(counter_16, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_5, "baseStats"), "atk")) >= 80))))
	var _t38 = _f20
	var _f21 = func(movePool_17 = null, moves_17 = null, abilities_17 = null, types_17 = null, counter_17 = null, species_6 = null):
		return (((not (JS.truthy(JS.call_method(counter_17, "get", ["Steel"])))) and ((JS.to_num(JS.getp(JS.getp(species_6, "baseStats"), "atk")) >= 60))))
	var _t39 = _f21
	var _f22 = func(movePool_18 = null, moves_18 = null, abilities_18 = null, types_18 = null, counter_18 = null):
		return (not JS.truthy(JS.call_method(counter_18, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Bug": _t23, "Dark": _t24, "Dragon": _t25, "Electric": _t26, "Fairy": _t27, "Fighting": _t28, "Fire": _t29, "Flying": _t30, "Ghost": _t31, "Grass": _t32, "Ground": _t33, "Ice": _t34, "Normal": _t35, "Poison": _t36, "Psychic": _t37, "Rock": _t38, "Steel": _t39, "Water": _f22}
	var _f40 = func(move = null):
		return (JS.getp(move, "category") == "Status")
	var _f41 = func(move_2 = null):
		return JS.getp(move_2, "id")
	self.cachedStatusMoves = JS.map(JS.filter(self.dex.moves.all(), _f40), _f41)

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, isDoubles = null):
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it1 = PSRandomBattlesChampionsTeamsMod.MOVE_PAIRS
		var _i2 = 0
		while _i2 < _it1.size():
			var pair = _it1[_i2]
			_i2 += 1
			if ((JS.includes(movePool, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				self.fastPop(unpairedMoves, JS.index_of(unpairedMoves, JS.getp(pair, 0)))
				self.fastPop(unpairedMoves, JS.index_of(unpairedMoves, JS.getp(pair, 1)))
		if JS.seq(unpairedMoves.size(), 1):
			self.fastPop(movePool, JS.index_of(movePool, JS.getp(unpairedMoves, 0)))
	if JS.seq(moves.size, (self.maxMoveCount - 1)):
		var _it3 = PSRandomBattlesChampionsTeamsMod.MOVE_PAIRS
		var _i4 = 0
		while _i4 < _it3.size():
			var pair_2 = _it3[_i4]
			_i4 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	if JS.truthy(JS.getp(teamDetails, "stickyWeb")):
		if JS.includes(movePool, "stickyweb"):
			self.fastPop(movePool, JS.index_of(movePool, "stickyweb"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "stealthRock")):
		if JS.includes(movePool, "stealthrock"):
			self.fastPop(movePool, JS.index_of(movePool, "stealthrock"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if ((JS.truthy(JS.getp(teamDetails, "defog"))) or (JS.truthy(JS.getp(teamDetails, "rapidSpin")))):
		if JS.includes(movePool, "defog"):
			self.fastPop(movePool, JS.index_of(movePool, "defog"))
		if JS.includes(movePool, "rapidspin"):
			self.fastPop(movePool, JS.index_of(movePool, "rapidspin"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "toxicSpikes")):
		if JS.includes(movePool, "toxicspikes"):
			self.fastPop(movePool, JS.index_of(movePool, "toxicspikes"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if ((JS.truthy(JS.getp(teamDetails, "spikes"))) and ((JS.to_num(JS.getp(teamDetails, "spikes")) >= 2))):
		if JS.includes(movePool, "spikes"):
			self.fastPop(movePool, JS.index_of(movePool, "spikes"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "statusCure")):
		if JS.includes(movePool, "healbell"):
			self.fastPop(movePool, JS.index_of(movePool, "healbell"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	var statusMoves = self.cachedStatusMoves
	var statusInflictingMoves = ["nuzzle", "thunderwave", "toxic", "willowisp", "yawn"]
	if isDoubles:
		var doublesIncompatiblePairs = [[PSRandomBattlesChampionsTeamsMod.SPEED_CONTROL, PSRandomBattlesChampionsTeamsMod.SPEED_CONTROL], [PSRandomBattlesChampionsTeamsMod.SETUP, ["fakeout", "helpinghand"]], [PSRandomBattlesChampionsTeamsMod.RECOVERY_MOVES, ["healpulse", "lifedew"]], ["healpulse", "lifedew"], ["coaching", "helpinghand"]]
		var _it5 = doublesIncompatiblePairs
		var _i6 = 0
		while _i6 < _it5.size():
			var pair_3 = _it5[_i6]
			_i6 += 1
			self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
		if not (JS.includes(["Offensive Protect", "Doubles Fast Attacker"], role)):
			self.incompatibleMoves(moves, movePool, PSRandomBattlesChampionsTeamsMod.PROTECT_MOVES, "uturn")
	var incompatiblePairs = [[statusMoves, ["healingwish", "switcheroo", "trick"]], [PSRandomBattlesChampionsTeamsMod.SETUP, PSRandomBattlesChampionsTeamsMod.PIVOT_MOVES], [PSRandomBattlesChampionsTeamsMod.SETUP, PSRandomBattlesChampionsTeamsMod.HAZARDS], [PSRandomBattlesChampionsTeamsMod.SETUP, ["defog", "haze", "toxic"]], [PSRandomBattlesChampionsTeamsMod.PHYSICAL_SETUP, PSRandomBattlesChampionsTeamsMod.PHYSICAL_SETUP], [PSRandomBattlesChampionsTeamsMod.SPEED_SETUP, "quickattack"], ["curse", "rapidspin"], ["defog", PSRandomBattlesChampionsTeamsMod.HAZARDS], ["uturn", "trick"], ["substitute", PSRandomBattlesChampionsTeamsMod.PIVOT_MOVES], [["psychic", "psychicnoise"], ["psyshock", "psychicnoise"]], [["scald", "surf", "waterfall"], "hydropump"], ["muddywater", "weatherball"], [["gigadrain", "hornleech", "tropkick"], ["leafstorm", "powerwhip", "woodhammer"]], ["dazzlinggleam", ["alluringvoice", "moonblast", "playrough"]], [["fireblast", "flamethrower", "weatherball"], ["fierydance", "heatwave", "overheat"]], ["aurasphere", "focusblast"], ["closecombat", "drainpunch"], [["dragonpulse", "ficklebeam"], "dracometeor"], ["risingvoltage", "volttackle"], ["bodyslam", "doubleedge"], ["gunkshot", "sludgewave"], ["rockslide", "stoneedge"], ["foulplay", "knockoff"], [["taunt", "clearsmog"], "encore"], ["roar", "yawn"], [statusInflictingMoves, "toxicspikes"], [statusInflictingMoves, statusInflictingMoves]]
	var _it7 = incompatiblePairs
	var _i8 = 0
	while _i8 < _it7.size():
		var pair_4 = _it7[_i8]
		_i8 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_4, 0), JS.getp(pair_4, 1))
	if ((not (types.has("Dark"))) and ((not (preferredType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", "suckerpunch")
	if ((not (types.has("Ice"))) and ((not (preferredType == "Ice")))):
		self.incompatibleMoves(moves, movePool, "icebeam", "icywind")
	if not (isDoubles):
		if JS.seq(JS.getp(species, "id"), "cameruptmega"):
			self.incompatibleMoves(moves, movePool, "ancientpower", "willowisp")
		if JS.seq(JS.getp(species, "id"), "rillaboom"):
			self.incompatibleMoves(moves, movePool, "highhorsepower", "knockoff")

func randomMoveset(types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, preferredType = null, role = null, isDoubles = null):
	var moves = JSSet.new()
	var counter = [self.queryMoves(moves, species, preferredType, abilities)]
	self.cullMovePool(types, moves, abilities, counter[0], movePool, teamDetails, species, isLead, preferredType, role, isDoubles)
	if (movePool.size() <= JS.to_num(self.maxMoveCount)):
		while JS.truthy(movePool.size()):
			var moveid = self.sample(movePool)
			counter[0] = self.addMove(moveid, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		return moves
	var _f1 = func(checkerName = null):
		if not (JS.truthy(JS.getp(self.moveEnforcementCheckers, checkerName))):
			return false
		return JS.call_method(self.moveEnforcementCheckers, JS.key(checkerName), [movePool, moves, abilities, types, counter[0], species, teamDetails, isLead, isDoubles, preferredType, role])
	var runEnforcementChecker = _f1
	if JS.getp(species, "requiredMove"):
		var move = JS.getp(self.dex.moves.get_(JS.getp(species, "requiredMove")), "id")
		counter[0] = self.addMove(move, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	var _it2 = ["auroraveil", "blizzard", "courtchange", "revivalblessing", "stickyweb"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if ((JS.seq(types.size, 1)) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if ((JS.includes(movePool, "irondefense")) or (JS.includes(movePool, "shelter"))):
		if JS.includes(movePool, "bodypress"):
			counter[0] = self.addMove("bodypress", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	var _f4 = func(m = null):
		return JS.includes(movePool, m)
	if JS.some(["dragontail", "roar", "whirlwind"], _f4):
		if ((JS.includes(movePool, "stealthrock")) and (not (JS.truthy(JS.getp(teamDetails, "stealthRock"))))):
			counter[0] = self.addMove("stealthrock", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if (JS.getp(species, "baseSpecies") == "Sharpedo"):
		if JS.includes(movePool, "protect"):
			counter[0] = self.addMove("protect", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if ((JS.seq(JS.getp(species, "id"), "aegislash")) and ((role == "Bulky Attacker"))):
		if JS.includes(movePool, "kingsshield"):
			counter[0] = self.addMove("kingsshield", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if JS.seq(JS.getp(species, "id"), "qwilfish"):
		if JS.includes(movePool, "flipturn"):
			counter[0] = self.addMove("flipturn", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if ((JS.includes(["Wallbreaker", "Doubles Wallbreaker"], role)) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it5 = movePool
		var _i6 = 0
		while _i6 < _it5.size():
			var moveid_3 = _it5[_i6]
			_i6 += 1
			var move_2 = self.dex.moves.get_(moveid_3)
			var moveType = self.getMoveType(move_2, species, abilities, preferredType)
			if ((((types.has(moveType)) and ((JS.to_num(JS.getp(move_2, "priority")) > 0)))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_3)
		if JS.truthy(priorityMoves.size()):
			var moveid_4 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_4, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	var _it7 = JS.iter(types)
	var _i8 = 0
	while _i8 < _it7.size():
		var type = _it7[_i8]
		_i8 += 1
		var stabMoves = []
		var _it9 = movePool
		var _i10 = 0
		while _i10 < _it9.size():
			var moveid_5 = _it9[_i10]
			_i10 += 1
			var move_3 = self.dex.moves.get_(moveid_5)
			var moveType_2 = self.getMoveType(move_3, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_5))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_5)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_6 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if not (JS.truthy(JS.call_method(counter[0], "get", [preferredType]))):
		var stabMoves_2 = []
		var _it11 = movePool
		var _i12 = 0
		while _i12 < _it11.size():
			var moveid_7 = _it11[_i12]
			_i12 += 1
			var move_4 = self.dex.moves.get_(moveid_7)
			var moveType_3 = self.getMoveType(move_4, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_7))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(preferredType, moveType_3))):
				stabMoves_2.append(moveid_7)
		if JS.truthy(stabMoves_2.size()):
			var moveid_8 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_8, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it13 = movePool
		var _i14 = 0
		while _i14 < _it13.size():
			var moveid_9 = _it13[_i14]
			_i14 += 1
			var move_5 = self.dex.moves.get_(moveid_9)
			var moveType_4 = self.getMoveType(move_5, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_9))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_9)
		if JS.truthy(stabMoves_3.size()):
			var moveid_10 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_10, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup"], role):
		var _f15 = func(moveid_11 = null):
			return JS.includes(PSRandomBattlesChampionsTeamsMod.RECOVERY_MOVES, moveid_11)
		var recoveryMoves = JS.filter(movePool, _f15)
		if JS.truthy(recoveryMoves.size()):
			var moveid_12 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if role.contains("Setup"):
		var _f16 = func(moveid_13 = null):
			return ((JS.includes(PSRandomBattlesChampionsTeamsMod.SETUP, moveid_13)) and (not (JS.includes(PSRandomBattlesChampionsTeamsMod.SPEED_SETUP, moveid_13))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f16)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_14 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		else:
			var _f17 = func(moveid_15 = null):
				return JS.includes(PSRandomBattlesChampionsTeamsMod.SETUP, moveid_15)
			var setupMoves = JS.filter(movePool, _f17)
			if JS.truthy(setupMoves.size()):
				var moveid_16 = self.sample(setupMoves)
				counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if isDoubles:
		var _it18 = ["finalgambit", "mortalspin", "shedtail", "followme", "ragepowder"]
		var _i19 = 0
		while _i19 < _it18.size():
			var moveid_17 = _it18[_i19]
			_i19 += 1
			if JS.includes(movePool, moveid_17):
				counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if role.contains("Protect"):
			var _f20 = func(moveid_18 = null):
				return JS.includes(PSRandomBattlesChampionsTeamsMod.PROTECT_MOVES, moveid_18)
			var protectMoves = JS.filter(movePool, _f20)
			if JS.truthy(protectMoves.size()):
				var moveid_19 = self.sample(protectMoves)
				counter[0] = self.addMove(moveid_19, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if (role == "Doubles Support"):
			if JS.includes(movePool, "fakeout"):
				counter[0] = self.addMove("fakeout", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if (((role == "Doubles Wallbreaker")) or ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 50))):
			if JS.includes(movePool, "trickroom"):
				counter[0] = self.addMove("trickroom", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if JS.includes(["Doubles Fast Attacker", "Doubles Support"], role):
			var _f21 = func(moveid_20 = null):
				return JS.includes(PSRandomBattlesChampionsTeamsMod.SPEED_CONTROL, moveid_20)
			var speedControl = JS.filter(movePool, _f21)
			if JS.truthy(speedControl.size()):
				var moveid_21 = self.sample(speedControl)
				counter[0] = self.addMove(moveid_21, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if (role == "Doubles Fast Attacker"):
			if JS.includes(movePool, "fakeout"):
				counter[0] = self.addMove("fakeout", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
			else:
				var _f22 = func(moveid_22 = null):
					return JS.includes(PSRandomBattlesChampionsTeamsMod.PROTECT_MOVES, moveid_22)
				var protectMoves_2 = JS.filter(movePool, _f22)
				if JS.truthy(protectMoves_2.size()):
					var moveid_23 = self.sample(protectMoves_2)
					counter[0] = self.addMove(moveid_23, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		if (((role == "Doubles Bulky Setup")) and (not (JS.truthy(JS.call_method(counter[0], "get", ["setup"]))))):
			var _f23 = func(moveid_24 = null):
				return JS.includes(PSRandomBattlesChampionsTeamsMod.RECOVERY_MOVES, moveid_24)
			var recoveryMoves_2 = JS.filter(movePool, _f23)
			if JS.truthy(recoveryMoves_2.size()):
				var moveid_25 = self.sample(recoveryMoves_2)
				counter[0] = self.addMove(moveid_25, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
			var _f24 = func(moveid_26 = null):
				return JS.includes(PSRandomBattlesChampionsTeamsMod.PROTECT_MOVES, moveid_26)
			var protectMoves_3 = JS.filter(movePool, _f24)
			if JS.truthy(protectMoves_3.size()):
				var moveid_27 = self.sample(protectMoves_3)
				counter[0] = self.addMove(moveid_27, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it25 = movePool
		var _i26 = 0
		while _i26 < _it25.size():
			var moveid_28 = _it25[_i26]
			_i26 += 1
			var move_6 = self.dex.moves.get_(moveid_28)
			if ((not (JS.includes(self.noStab, moveid_28))) and ((not (JS.getp(move_6, "category") == "Status")))):
				attackingMoves.append(moveid_28)
		if JS.truthy(attackingMoves.size()):
			var moveid_29 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_29, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	if not (JS.includes(["Fast Support", "Bulky Support", "Bulky Setup", "Doubles Bulky Setup", "Doubles Support"], role)):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it27 = movePool
			var _i28 = 0
			while _i28 < _it27.size():
				var moveid_30 = _it27[_i28]
				_i28 += 1
				var move_7 = self.dex.moves.get_(moveid_30)
				var moveType_5 = self.getMoveType(move_7, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_30))) and (((JS.truthy(JS.getp(move_7, "basePower"))) or (JS.truthy(JS.getp(move_7, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_5)):
						coverageMoves.append(moveid_30)
			if JS.truthy(coverageMoves.size()):
				var moveid_31 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_31, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_32 = self.sample(movePool)
		counter[0] = self.addMove(moveid_32, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
		var _it29 = PSRandomBattlesChampionsTeamsMod.MOVE_PAIRS
		var _i30 = 0
		while _i30 < _it29.size():
			var pair = _it29[_i30]
			_i30 += 1
			if ((JS.seq(moveid_32, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
			if ((JS.seq(moveid_32, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Chlorophyll") or JS.seq(_sw1, "Solar Power"):
		return (not JS.truthy(JS.getp(teamDetails, "sun")))
	elif JS.seq(_sw1, "Hydration") or JS.seq(_sw1, "Swift Swim"):
		return (not JS.truthy(JS.getp(teamDetails, "rain")))
	elif JS.seq(_sw1, "Overgrow"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Grass"])))
	elif JS.seq(_sw1, "Sand Force") or JS.seq(_sw1, "Sand Rush"):
		return (not JS.truthy(JS.getp(teamDetails, "sand")))
	elif JS.seq(_sw1, "Slush Rush"):
		return (not JS.truthy(JS.getp(teamDetails, "snow")))
	elif JS.seq(_sw1, "Sheer Force") or JS.seq(_sw1, "Skill Link"):
		return (not JS.truthy(JS.call_method(counter, "get", [JS.invoke(PSDexMod.toID, [ability])])))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null, _unused4 = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if JS.seq(JS.getp(species, "id"), "toucannon"):
		if JS.truthy(JS.call_method(counter, "get", ["skilllink"])):
			return "Skill Link"
		if JS.truthy(JS.call_method(counter, "get", ["sheerforce"])):
			return "Sheer Force"
	if ((JS.includes(abilities, "Slush Rush")) and (moves.has("snowscape"))):
		return "Slush Rush"
	var abilityAllowed = []
	var _it1 = abilities
	var _i2 = 0
	while _i2 < _it1.size():
		var ability = _it1[_i2]
		_i2 += 1
		if not (self.shouldCullAbility(ability, types, moves, abilities, counter, teamDetails, species)):
			abilityAllowed.append(ability)
	if (abilityAllowed.size() >= 1):
		return self.sample(abilityAllowed)
	if not (JS.truthy(abilityAllowed.size())):
		var _f3 = func(a = null):
			return JS.includes(["Chlorophyll", "Sand Rush", "Slush Rush", "Solar Power", "Swift Swim"], a)
		var weatherAbilities = JS.filter(abilities, _f3)
		if JS.truthy(weatherAbilities.size()):
			return self.sample(weatherAbilities)
	if (abilityAllowed.size() >= 1):
		return self.sample(abilityAllowed)
	return self.sample(abilities)

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, isDoubles = null):
	if JS.truthy(JS.getp(species, "requiredItems")):
		return self.sample(JS.getp(species, "requiredItems"))
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if JS.includes(["farfetchd", "sirfetchd"], JS.getp(species, "id")):
		return "Leek"
	if (role == "Choice Item user"):
		return "Choice Scarf"
	var _f1 = func(m = null):
		return JS.seq(ability, m)
	if ((JS.some(["Cheek Pouch", "Cud Chew", "Emergency Exit", "Harvest", "Ripen"], _f1)) or (moves.has("bellydrum"))):
		return "Sitrus Berry"
	if ((JS.seq(JS.getp(species, "id"), "alakazam")) and (self.randomChance(1, 2))):
		return "Focus Sash"
	if JS.seq(JS.getp(species, "id"), "glimmora"):
		return "Focus Sash"
	if ((JS.seq(JS.getp(species, "id"), "rampardos")) and ((role == "Fast Attacker"))):
		return "Choice Scarf"
	if ((JS.seq(JS.getp(species, "id"), "ditto")) and (not (isDoubles))):
		return "Choice Scarf"
	if ((JS.seq(JS.getp(species, "id"), "inteleon")) and (moves.has("focusenergy"))):
		return "Scope Lens"
	var _f2 = func(m_2 = null):
		return moves.has(m_2)
	if JS.some(["healingwish", "switcheroo", "trick"], _f2):
		return "Choice Scarf"
	if (ability == "Unburden"):
		return ("White Herb" if ((moves.has("closecombat")) or (moves.has("leafstorm"))) else "Sitrus Berry")
	if moves.has("shellsmash"):
		return "White Herb"
	if (((((ability == "Magic Guard")) or ((ability == "Sheer Force")))) and ((not JS.seq(JS.getp(species, "id"), "toucannon")))):
		return "Life Orb"
	if moves.has("acrobatics"):
		return ""
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	if ((((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and ((not (ability == "Natural Cure"))))) and ((not (ability == "Shed Skin")))):
		return "Chesto Berry"
	if ((((types.has("Normal")) and (moves.has("doubleedge")))) and (moves.has("fakeout"))):
		return "Silk Scarf"
	if ((((((((JS.seq(JS.getp(species, "id"), "froslass")) and (moves.has("tripleaxel")))) or (moves.has("populationbomb")))) or ((((ability == "Hustle")) and (self.randomChance(1, 2)))))) or (((JS.seq(JS.getp(species, "id"), "tsareena")) and ((role == "Offensive Protect"))))):
		return "Wide Lens"
	if types.has(preferredType):
		return JS.getp(PSRandomBattlesChampionsTeamsMod.TYPE_BOOSTING_ITEMS, preferredType)

func getDoublesItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	if (role == "Doubles Fast Attacker"):
		return "Focus Sash"
	if (((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 70)) and (((moves.has("ragepowder")) or (moves.has("followme"))))):
		return "Rocky Helmet"
	if (((role == "Doubles Bulky Setup")) and (not (moves.has("dragondance")))):
		return "Leftovers"
	if JS.includes(["Offensive Protect", "Doubles Wallbreaker", "Doubles Setup Sweeper"], role):
		return "Life Orb"
	return "Sitrus Berry"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	var _f1 = func(m = null):
		return (not moves.has(m))
	if (((((((role == "Fast Attacker")) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) and (JS.every(["fakeout", "trailblaze"], _f1)))) and (((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) or (((JS.seq(JS.call_method(counter, "get", ["Status"]), 1)) and (moves.has("partingshot"))))))):
		return "Choice Scarf"
	var _f2 = func(m_2 = null):
		return moves.has(m_2)
	if JS.some(["flamecharge", "kingsshield", "nuzzle", "substitute"], _f2):
		return "Leftovers"
	if ((moves.has("outrage")) and (JS.truthy(JS.call_method(counter, "get", ["setup"])))):
		return "Lum Berry"
	if (((((ability == "Rough Skin")) or ((((((((ability == "Regenerator")) and ((((role == "Bulky Support")) or ((role == "Bulky Attacker")))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) >= 180)))) and (self.randomChance(1, 2)))))) or ((((((((((not (ability == "Regenerator"))) and (not (JS.truthy(JS.call_method(counter, "get", ["setup"])))))) and (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) > 200)))) and (self.randomChance(1, 2))))):
		return "Rocky Helmet"
	if role.contains("Bulky"):
		return "Leftovers"
	if ((JS.includes(["Fast Attacker", "Setup Sweeper", "Wallbreaker"], role)) and ((self.dex.getEffectiveness("Rock", species) < 2))):
		return "Life Orb"
	if (role == "Fast Support"):
		if ((((((isLead) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))))) and (JS.truthy(JS.call_method(counter, "get", ["hazards"])))):
			return "Focus Sash"
		return ("Life Orb" if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) >= 3)) and ((self.dex.getEffectiveness("Rock", species) < 2))) else "Leftovers")
	return "Leftovers"

func randomSet(species = null, teamDetails = null, isLead = null, isDoubles = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	if isDoubles == null:
		isDoubles = false
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	species = self.dex.species.get_(species)
	var forme = self.getForme(species)
	var sets = JS.getp(JS.getp(JS.getp(self, ("random" + ("Doubles" if isDoubles else "") + "Sets")), JS.getp(species, "id")), "sets")
	var possibleSets = []
	var _it1 = sets
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		possibleSets.append(set_)
	var set__2 = self.sampleIfArray(possibleSets)
	var role = JS.getp(set__2, "role")
	var movePool = []
	var _it3 = JS.getp(set__2, "movepool")
	var _i4 = 0
	while _i4 < _it3.size():
		var movename = _it3[_i4]
		_i4 += 1
		movePool.append(JS.getp(self.dex.moves.get_(movename), "id"))
	var preferredTypes = JS.getp(set__2, "preferredTypes")
	var _t5 = self.sampleIfArray(preferredTypes)
	var preferredType = (_t5 if (_t5) else "")
	var ability = ""
	var item = null
	var evs = {"hp": 11, "atk": 11, "def": 11, "spa": 11, "spd": 11, "spe": 11}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var baseAbilities = JS.getp(set__2, "abilities")
	var abilities = (JS.values(JS.getp(species, "abilities")) if ((JS.truthy(JS.getp(species, "battleOnly"))) and (not (JS.getp(species, "requiredAbility")))) else baseAbilities)
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role, isDoubles)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	ability = self.getAbility(types, moves, baseAbilities, counter, teamDetails, species)
	item = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role, isDoubles)
	if (item == null):
		if isDoubles:
			item = self.getDoublesItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
		else:
			item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	var level = self.getLevel(species, isDoubles)
	var _f6 = func(m = null):
		var move = self.dex.moves.get_(m)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		if JS.seq(JS.getp(move, "id"), "shellsidearm"):
			return false
		return (((((not (JS.getp(move, "category") == "Physical"))) or (JS.seq(JS.getp(move, "id"), "bodypress")))) or (JS.seq(JS.getp(move, "id"), "foulplay")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f6)
	if ((((((noAttackStatMoves) and (not (moves.has("transform"))))) and ((not (JS.getp(self.format, "mod") == "partnersincrime"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
	var srImmunity = (ability == "Magic Guard")
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species))
	var _f7 = func(m_2 = null):
		return moves.has(m_2)
	if JS.some(["axekick", "highjumpkick", "jumpkick", "supercellslam"], _f7):
		srWeakness = 2
	if JS.seq(JS.getp(species, "id"), "charizardmegax"):
		srWeakness = 2
	while (JS.to_num(JS.getp(evs, "hp")) > 0):
		var hp = (JS.floor_(JS.div(((((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.max_(((2 * JS.getp(evs, "hp")) - 1), 0)) + 100)) * level), 100)) + 10)
		if ((moves.has("substitute")) and ((not (item == "Leftovers")))):
			if (((item == "Sitrus Berry")) or ((item == "Salac Berry"))):
				if JS.seq(JS.mod(hp, 4), 0):
					break
			else:
				if (JS.mod(hp, 4) > 0):
					break
		elif ((((moves.has("bellydrum")) or (moves.has("shedtail")))) and ((item == "Sitrus Berry"))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		else:
			if (((srWeakness <= 0)) or ((ability == "Regenerator"))):
				break
			if ((JS.seq(srWeakness, 1)) and ((((item == "Leftovers")) or (isDoubles)))):
				break
			if (((not (item == "Sitrus Berry"))) and ((JS.mod(hp, (JS.div(4, srWeakness))) > 0))):
				break
			if (((item == "Sitrus Berry")) and (JS.seq(JS.mod(hp, (JS.div(4, srWeakness))), 0))):
				break
		JS.setp(evs, "hp", JS.to_num(JS.getp(evs, "hp")) - 1)
	var _f8 = func(m_3 = null):
		return moves.has(m_3)
	if JS.some(["gyroball", "metalburst", "trickroom"], _f8):
		JS.setp(evs, "spe", 0)
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "role": role}

func getPokemonCompatibility(species = null, pokemon = null, isDoubles = null):
	if isDoubles == null:
		isDoubles = false
	var webSetters = ["ariados", "slurpuff", "araquanid"]
	var screenSetters = ["ninetalesalola", "abomasnow", "abomasnowmega", "froslassmega", "vanilluxe", "aurorus", "grimmsnarl", "meowstic"]
	var doublesScreenSetters = ([] + JS.iter(screenSetters) + ["klefki"])
	var sunSetters = ["charizardmegay", "ninetales", "torkoal"]
	var rainSetters = ["politoed", "pelipper"]
	var sandSetters = ["tyranitar", "tyranitarmega", "hippowdon"]
	var snowSetters = ["ninetalesalola", "abomasnow", "abomasnowmega", "froslassmega", "vanilluxe", "aurorus"]
	var incompatiblePokemon = [[webSetters, webSetters], [screenSetters, screenSetters], ["mrrime", screenSetters], [["toxicroak", "heliolisk"], sunSetters]]
	var doublesIncompatiblePokemon = [[["pikachu", "raichu", "manectric"], ["pikachu", "raichu", "manectric"]], [webSetters, webSetters], [doublesScreenSetters, doublesScreenSetters], ["mrrime", doublesScreenSetters], [["toxicroak", "heliolisk"], sunSetters], [sunSetters, ([] + JS.iter(rainSetters) + JS.iter(sandSetters) + JS.iter(snowSetters))], [rainSetters, ([] + JS.iter(sandSetters) + JS.iter(snowSetters))], [sandSetters, snowSetters], ["pincurchin", ["indeedee", "indeedeef", "rillaboom", "arboliva"]], [["rillaboom", "arboliva"], ["indeedee", "indeedeef"]]]
	var incompatibilityList = (doublesIncompatiblePokemon if isDoubles else incompatiblePokemon)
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

func randomTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var seed_ = JS.call_method(self.prng, "getSeed", [])
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var pokemon = []
	var isMonotype = ((not (not (self.forceMonotype))) or (JS.call_method(ruleTable, "has", ["sametypeclause"])))
	var isDoubles = (not (JS.getp(self.format, "gameType") == "singles"))
	var _f1 = func(name_ = null):
		return (not (name_ == "Stellar"))
	var typePool = JS.filter(self.dex.types.names(), _f1)
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var baseFormes = {}
	var hasMega = false
	var typeCount = {}
	var typeComboCount = {}
	var typeWeaknesses = {}
	var typeDoubleWeaknesses = {}
	var teamDetails = {}
	var pokemonList = (JS.keys(self.randomDoublesSets) if isDoubles else JS.keys(self.randomSets))
	var _t2 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t2, 0)
	var baseSpeciesPool = JS.getp(_t2, 1)
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var currentSpeciesPool = []
		var canMega = false
		var _it3 = JS.getp(pokemonPool, baseSpecies)
		var _i4 = 0
		while _i4 < _it3.size():
			var poke = _it3[_i4]
			_i4 += 1
			var species = self.dex.species.get_(poke)
			if ((not (hasMega)) and (JS.getp(species, "isMega"))):
				canMega = true
		var _it5 = JS.getp(pokemonPool, baseSpecies)
		var _i6 = 0
		while _i6 < _it5.size():
			var poke_2 = _it5[_i6]
			_i6 += 1
			var species_2 = self.dex.species.get_(poke_2)
			if ((hasMega) and (JS.getp(species_2, "isMega"))):
				continue
			if ((canMega) and (not (JS.getp(species_2, "isMega")))):
				continue
			currentSpeciesPool.append(species_2)
		var species_3 = self.sample(currentSpeciesPool)
		if not (JS.getp(species_3, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species_3, "baseSpecies"))):
			continue
		if (((JS.getp(species_3, "baseSpecies") == "Zoroark")) and ((pokemon.size() < 1))):
			continue
		var types = JS.getp(species_3, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species_3) > 0)) or ((((self.dex.getEffectiveness("Ice", species_3) > -2)) and (JS.includes(types, "Water"))))))
		var _t7 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t7 if JS.truthy(_t7) else 1)
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var skip = false
			var _it8 = types
			var _i9 = 0
			while _i9 < _it8.size():
				var typeName = _it8[_i9]
				_i9 += 1
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				continue
			var _it10 = self.dex.types.names()
			var _i11 = 0
			while _i11 < _it10.size():
				var typeName_2 = _it10[_i11]
				_i11 += 1
				if (self.dex.getEffectiveness(typeName_2, species_3) > 0):
					if not (JS.truthy(JS.getp(typeWeaknesses, typeName_2))):
						JS.setp(typeWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeWeaknesses, typeName_2)) >= (3 * limitFactor)):
						skip = true
						break
				if (self.dex.getEffectiveness(typeName_2, species_3) > 1):
					if not (JS.truthy(JS.getp(typeDoubleWeaknesses, typeName_2))):
						JS.setp(typeDoubleWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_2)) >= limitFactor):
						skip = true
						break
			if skip:
				continue
			var _f12 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species_3), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species_3, "abilities")), _f12).size()))):
				if not (JS.truthy(JS.getp(typeWeaknesses, "Fire"))):
					JS.setp(typeWeaknesses, "Fire", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Fire")) >= (3 * limitFactor)):
					continue
			if weakToFreezeDry:
				if not (JS.truthy(JS.getp(typeWeaknesses, "Freeze-Dry"))):
					JS.setp(typeWeaknesses, "Freeze-Dry", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) >= (4 * limitFactor)):
					continue
			if not (self.getPokemonCompatibility(species_3, pokemon, isDoubles)):
				continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= (3 * limitFactor)))):
			continue
		var isLead = (((((((JS.seq(pokemon.size(), (self.maxTeamSize - 1))) or (((isDoubles) and (JS.seq(pokemon.size(), (self.maxTeamSize - 2))))))) and (not (JS.call_method(ruleTable, "has", ["pickedteamsize"]))))) and (not (JS.call_method(ruleTable, "has", ["teampreview"])))))
		var set_ = self.randomSet(species_3, teamDetails, isLead, isDoubles)
		if ((((((isDoubles) and (JS.includes(PSRandomBattlesChampionsTeamsMod.DOUBLES_NO_LEAD_POKEMON, JS.getp(species_3, "id"))))) and (isLead))) or (((((not (isDoubles)) and (JS.includes(PSRandomBattlesChampionsTeamsMod.NO_LEAD_POKEMON, JS.getp(species_3, "id"))))) and (isLead)))):
			pokemon.append(set_)
		else:
			JS.unshift(pokemon, [set_])
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species_3, "baseSpecies"), 1)
		var _it13 = types
		var _i14 = 0
		while _i14 < _it13.size():
			var typeName_3 = _it13[_i14]
			_i14 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		var _it15 = self.dex.types.names()
		var _i16 = 0
		while _i16 < _it15.size():
			var typeName_4 = _it15[_i16]
			_i16 += 1
			if (self.dex.getEffectiveness(typeName_4, species_3) > 0):
				JS.setp(typeWeaknesses, typeName_4, JS.to_num(JS.getp(typeWeaknesses, typeName_4)) + 1)
			if (self.dex.getEffectiveness(typeName_4, species_3) > 1):
				JS.setp(typeDoubleWeaknesses, typeName_4, JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_4)) + 1)
		if ((JS.includes(["Dry Skin", "Fluffy"], JS.getp(set_, "ability"))) and (JS.seq(self.dex.getEffectiveness("Fire", species_3), 0))):
			JS.setp(typeWeaknesses, "Fire", JS.to_num(JS.getp(typeWeaknesses, "Fire")) + 1)
		if weakToFreezeDry:
			JS.setp(typeWeaknesses, "Freeze-Dry", JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) + 1)
		if JS.truthy(JS.getp(self.dex.items.get_(JS.getp(set_, "item")), "megaStone")):
			hasMega = true
		if (((JS.getp(set_, "ability") == "Drizzle")) or (JS.includes(JS.getp(set_, "moves"), "raindance"))):
			JS.setp(teamDetails, "rain", 1)
		if (((JS.getp(set_, "ability") == "Drought")) or (JS.includes(JS.getp(set_, "moves"), "sunnyday"))):
			JS.setp(teamDetails, "sun", 1)
		if (JS.getp(set_, "ability") == "Sand Stream"):
			JS.setp(teamDetails, "sand", 1)
		if (((((JS.getp(set_, "ability") == "Snow Warning")) or (JS.includes(JS.getp(set_, "moves"), "snowscape")))) or (JS.includes(JS.getp(set_, "moves"), "chillyreception"))):
			JS.setp(teamDetails, "snow", 1)
		if JS.includes(JS.getp(set_, "moves"), "healbell"):
			JS.setp(teamDetails, "statusCure", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "spikes")) or (JS.includes(JS.getp(set_, "moves"), "ceaselessedge"))):
			JS.setp(teamDetails, "spikes", (((JS.getp(teamDetails, "spikes") if JS.truthy(JS.getp(teamDetails, "spikes")) else 0)) + 1))
		if ((JS.includes(JS.getp(set_, "moves"), "toxicspikes")) or ((JS.getp(set_, "ability") == "Toxic Debris"))):
			JS.setp(teamDetails, "toxicSpikes", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "stealthrock")) or (JS.includes(JS.getp(set_, "moves"), "stoneaxe"))):
			JS.setp(teamDetails, "stealthRock", 1)
		if JS.includes(JS.getp(set_, "moves"), "stickyweb"):
			JS.setp(teamDetails, "stickyWeb", 1)
		if JS.includes(JS.getp(set_, "moves"), "defog"):
			JS.setp(teamDetails, "defog", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "rapidspin")) or (JS.includes(JS.getp(set_, "moves"), "mortalspin"))):
			JS.setp(teamDetails, "rapidSpin", 1)
		if JS.includes(JS.getp(set_, "moves"), "auroraveil"):
			JS.setp(teamDetails, "screens", 1)
	if (((((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12)))) and (not (isMonotype))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

