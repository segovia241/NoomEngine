class_name PSRandomFFATeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen9ffa/teams.ts (RandomFFATeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomFFATeams = {"noStab": true, "priorityPokemon": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen9ffa/sets.json")
	self.noStab = PSRandomBattlesGen9ffaTeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesGen9ffaTeamsMod.PRIORITY_POKEMON
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null, species = null):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["Grass"])))) and (((((((((JS.includes(movePool, "leafstorm")) or ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)))) or (types.has("Electric")))) or (JS.includes(abilities, "Seed Sower")))) or (JS.seq(JS.getp(species, "id"), "ludicolo"))))))
	JS.setp(self.moveEnforcementCheckers, "Grass", _f1)
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_2, "get", ["Steel"])))) and (not (JS.includes(["Empoleon", "Magearna", "Bronzong"], JS.getp(species_2, "baseSpecies"))))))
	JS.setp(self.moveEnforcementCheckers, "Steel", _f2)

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it1 = PSRandomBattlesGen9ffaTeamsMod.MOVE_PAIRS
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
		var _it3 = PSRandomBattlesGen9ffaTeamsMod.MOVE_PAIRS
		var _i4 = 0
		while _i4 < _it3.size():
			var pair_2 = _it3[_i4]
			_i4 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	if JS.truthy(JS.getp(teamDetails, "screens")):
		if JS.includes(movePool, "auroraveil"):
			self.fastPop(movePool, JS.index_of(movePool, "auroraveil"))
		if (movePool.size() >= (self.maxMoveCount + 2)):
			if JS.includes(movePool, "reflect"):
				self.fastPop(movePool, JS.index_of(movePool, "reflect"))
			if JS.includes(movePool, "lightscreen"):
				self.fastPop(movePool, JS.index_of(movePool, "lightscreen"))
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
	var incompatiblePairs = [[PSRandomBattlesGen9ffaTeamsMod.SETUP, PSRandomBattlesGen9ffaTeamsMod.PIVOT_MOVES], [PSRandomBattlesGen9ffaTeamsMod.SETUP, ["defog", "haze"]], [PSRandomBattlesGen9ffaTeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen9ffaTeamsMod.PHYSICAL_SETUP], [PSRandomBattlesGen9ffaTeamsMod.SPECIAL_SETUP, PSRandomBattlesGen9ffaTeamsMod.SPECIAL_SETUP], ["substitute", PSRandomBattlesGen9ffaTeamsMod.PIVOT_MOVES], [PSRandomBattlesGen9ffaTeamsMod.SPEED_SETUP, ["aquajet", "rest", "trickroom"]], [["icywind", "thunderwave", "futuresight"], "trickroom"], [["psychic", "psychicnoise"], ["psyshock", "psychicnoise"]], [["liquidation", "scald"], ["wavecrash", "hydropump"]], [["gigadrain", "leafstorm"], ["leafstorm", "energyball"]], ["powerwhip", "hornleech"], ["airslash", "hurricane"], ["knockoff", ["jawlock", "foulplay"]], ["throatchop", ["crunch", "foulplay"]], ["doubleedge", ["bodyslam", "headbutt"]], ["fireblast", ["fierydance", "flamethrower"]], ["thunderpunch", "wildcharge"], ["thunderbolt", "thundercage"], ["gunkshot", "poisonjab"], ["aurasphere", "focusblast"], ["closecombat", "drainpunch"], [["dragonpulse", "spacialrend"], "dracometeor"], ["alluringvoice", "dazzlinggleam"], ["surf", "muddywater"], ["nuzzle", "discharge"], ["phantomforce", ["poltergeist", "shadowball"]], ["bugbite", "pounce"], ["taunt", ["disable", "encore"]], ["thunderwave", "willowisp"], ["lifedew", "wish"], ["rest", "protect"], ["bulkup", "irondefense"], ["healbell", "stealthrock"], [PSRandomBattlesGen9ffaTeamsMod.PROTECT_MOVES, PSRandomBattlesGen9ffaTeamsMod.PROTECT_MOVES], ["roar", "slackoff"], ["lowkick", "petalblizzard"]]
	var _it5 = incompatiblePairs
	var _i6 = 0
	while _i6 < _it5.size():
		var pair_3 = _it5[_i6]
		_i6 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	if not (types.has("Ice")):
		self.incompatibleMoves(moves, movePool, "icebeam", "icywind")
	if ((not (types.has("Dark"))) and ((not (teraType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", "suckerpunch")
	if not (types.has("Rock")):
		self.incompatibleMoves(moves, movePool, "rockslide", "stoneedge")
	if not (types.has("Ground")):
		self.incompatibleMoves(moves, movePool, "earthquake", "stompingtantrum")
	if JS.seq(JS.getp(species, "id"), "barraskewda"):
		self.incompatibleMoves(moves, movePool, ["psychicfangs", "throatchop"], ["poisonjab", "throatchop"])
	if (not JS.seq(JS.getp(species, "id"), "blissey")):
		self.incompatibleMoves(moves, movePool, PSRandomBattlesGen9ffaTeamsMod.SETUP, PSRandomBattlesGen9ffaTeamsMod.HAZARDS)
	if JS.seq(JS.getp(species, "id"), "glimmora"):
		self.incompatibleMoves(moves, movePool, "spikes", "stealthrock")

func randomMoveset(types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, teraType = null, role = null, isDoubles = null):
	var moves = JSSet.new()
	var counter = [self.queryMoves(moves, species, teraType, abilities)]
	self.cullMovePool(types, moves, abilities, counter[0], movePool, teamDetails, species, isLead, teraType, role, isDoubles)
	if (movePool.size() <= JS.to_num(self.maxMoveCount)):
		var _it1 = movePool
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid = _it1[_i2]
			_i2 += 1
			moves.add(moveid)
		return moves
	var _f3 = func(checkerName = null):
		if not (JS.truthy(JS.getp(self.moveEnforcementCheckers, checkerName))):
			return false
		return JS.call_method(self.moveEnforcementCheckers, JS.key(checkerName), [movePool, moves, abilities, types, counter[0], species, teamDetails, isLead, isDoubles, teraType, role])
	var runEnforcementChecker = _f3
	var _f6 = func(moveid_2 = null):
		var _it4 = PSRandomBattlesGen9ffaTeamsMod.MOVE_PAIRS
		var _i5 = 0
		while _i5 < _it4.size():
			var pair = _it4[_i5]
			_i5 += 1
			if ((JS.seq(moveid_2, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			if ((JS.seq(moveid_2, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var addPairedMove = _f6
	if (role == "Tera Blast user"):
		counter[0] = self.addMove("terablast", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (role == "Imprisoner"):
		counter[0] = self.addMove("imprison", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.getp(species, "requiredMove"):
		var move = JS.getp(self.dex.moves.get_(JS.getp(species, "requiredMove")), "id")
		counter[0] = self.addMove(move, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(movePool, "facade")) and (JS.includes(abilities, "Guts"))):
		counter[0] = self.addMove("facade", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(movePool, "stickyweb"):
		counter[0] = self.addMove("stickyweb", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(movePool, "auroraveil"):
		counter[0] = self.addMove("auroraveil", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.seq(types.size, 1)) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((types.has("Rock")) and ((role == "Wallbreaker"))):
		if JS.includes(movePool, "rockslide"):
			counter[0] = self.addMove("rockslide", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (((role == "Wallbreaker")) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it7 = movePool
		var _i8 = 0
		while _i8 < _it7.size():
			var moveid_3 = _it7[_i8]
			_i8 += 1
			var move_2 = self.dex.moves.get_(moveid_3)
			var moveType = self.getMoveType(move_2, species, abilities, teraType)
			if ((((types.has(moveType)) and ((((JS.to_num(JS.getp(move_2, "priority")) > 0)) or ((((moveid_3 == "grassyglide")) and (JS.includes(abilities, "Grassy Surge")))))))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_3)
		if JS.truthy(priorityMoves.size()):
			var moveid_4 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_4, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var _it9 = JS.iter(types)
	var _i10 = 0
	while _i10 < _it9.size():
		var type = _it9[_i10]
		_i10 += 1
		var stabMoves = []
		var _it11 = movePool
		var _i12 = 0
		while _i12 < _it11.size():
			var moveid_5 = _it11[_i12]
			_i12 += 1
			var move_3 = self.dex.moves.get_(moveid_5)
			var moveType_2 = self.getMoveType(move_3, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_5))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_5)
		var _f13 = func(s = null):
			return (not JS.includes(PSRandomBattlesGen9ffaTeamsMod.SPREAD, s))
		var nonSpreadSTAB = JS.filter(stabMoves, _f13)
		if JS.truthy(nonSpreadSTAB.size()):
			stabMoves = nonSpreadSTAB
		while ((JS.truthy(stabMoves.size())) and (JS.invoke(runEnforcementChecker, [type]))):
			var moveid_6 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_6, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			JS.invoke(addPairedMove, [moveid_6])
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stabtera"]))):
		var stabMoves_2 = []
		var _it14 = movePool
		var _i15 = 0
		while _i15 < _it14.size():
			var moveid_7 = _it14[_i15]
			_i15 += 1
			var move_4 = self.dex.moves.get_(moveid_7)
			var moveType_3 = self.getMoveType(move_4, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_7))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(teraType, moveType_3))):
				stabMoves_2.append(moveid_7)
		var _f16 = func(s_2 = null):
			return (not JS.includes(PSRandomBattlesGen9ffaTeamsMod.SPREAD, s_2))
		var nonSpreadSTAB_2 = JS.filter(stabMoves_2, _f16)
		if JS.truthy(nonSpreadSTAB_2.size()):
			stabMoves_2 = nonSpreadSTAB_2
		if JS.truthy(stabMoves_2.size()):
			var moveid_8 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_8, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			JS.invoke(addPairedMove, [moveid_8])
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it17 = movePool
		var _i18 = 0
		while _i18 < _it17.size():
			var moveid_9 = _it17[_i18]
			_i18 += 1
			var move_5 = self.dex.moves.get_(moveid_9)
			var moveType_4 = self.getMoveType(move_5, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_9))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_9)
		if JS.truthy(stabMoves_3.size()):
			var moveid_10 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_10, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (role == "AV Pivot"):
		var _f19 = func(moveid_11 = null):
			return JS.includes(["uturn", "voltswitch"], moveid_11)
		var pivotMoves = JS.filter(movePool, _f19)
		if JS.truthy(pivotMoves.size()):
			var moveid_12 = self.sample(pivotMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(["Bulky Support"], role)) or (JS.includes(["blissey", "dudunsparce"], JS.getp(species, "id")))):
		var _f20 = func(moveid_13 = null):
			return JS.includes(PSRandomBattlesGen9ffaTeamsMod.RECOVERY_MOVES, moveid_13)
		var recoveryMoves = JS.filter(movePool, _f20)
		if JS.truthy(recoveryMoves.size()):
			var moveid_14 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((role.contains("Setup")) or ((role == "Tera Blast user"))):
		var _f21 = func(moveid_15 = null):
			return ((JS.includes(PSRandomBattlesGen9ffaTeamsMod.SETUP, moveid_15)) and (not (JS.includes(PSRandomBattlesGen9ffaTeamsMod.SPEED_SETUP, moveid_15))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f21)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_16 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		else:
			var _f22 = func(moveid_17 = null):
				return JS.includes(PSRandomBattlesGen9ffaTeamsMod.SETUP, moveid_17)
			var setupMoves = JS.filter(movePool, _f22)
			if JS.truthy(setupMoves.size()):
				var moveid_18 = self.sample(setupMoves)
				counter[0] = self.addMove(moveid_18, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.includes(["Bulky Setup", "Bulky Support", "Wallbreaker"], role)):
		var _f23 = func(moveid_19 = null):
			return JS.includes(PSRandomBattlesGen9ffaTeamsMod.PROTECT_MOVES, moveid_19)
		var protectMoves = JS.filter(movePool, _f23)
		if JS.truthy(protectMoves.size()):
			var moveid_20 = self.sample(protectMoves)
			counter[0] = self.addMove(moveid_20, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			JS.invoke(addPairedMove, [moveid_20])
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it24 = movePool
		var _i25 = 0
		while _i25 < _it24.size():
			var moveid_21 = _it24[_i25]
			_i25 += 1
			var move_6 = self.dex.moves.get_(moveid_21)
			if ((not (JS.includes(self.noStab, moveid_21))) and ((not (JS.getp(move_6, "category") == "Status")))):
				attackingMoves.append(moveid_21)
		if JS.truthy(attackingMoves.size()):
			var moveid_22 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_22, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			var _it26 = movePool
			var _i27 = 0
			while _i27 < _it26.size():
				var moveid_23 = _it26[_i27]
				_i27 += 1
				moves.add(moveid_23)
			break
		var moveid_24 = self.sample(movePool)
		counter[0] = self.addMove(moveid_24, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		JS.invoke(addPairedMove, [moveid_24])
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, role = null, isLead = null, isDoubles = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Chlorophyll") or JS.seq(_sw1, "Solar Power"):
		return (not JS.truthy(JS.getp(teamDetails, "sun")))
	elif JS.seq(_sw1, "Defiant"):
		return (((JS.seq(JS.getp(species, "id"), "thundurus")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"])))))))
	elif JS.seq(_sw1, "Hydration") or JS.seq(_sw1, "Swift Swim"):
		return (not JS.truthy(JS.getp(teamDetails, "rain")))
	elif JS.seq(_sw1, "Iron Fist") or JS.seq(_sw1, "Skill Link"):
		return (not JS.truthy(JS.call_method(counter, "get", [JS.call_fn(self.dex.toID, self.dex, [ability])])))
	elif JS.seq(_sw1, "Overgrow"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Grass"])))
	elif JS.seq(_sw1, "Prankster"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Status"])))
	elif JS.seq(_sw1, "Sand Force") or JS.seq(_sw1, "Sand Rush"):
		return (not JS.truthy(JS.getp(teamDetails, "sand")))
	elif JS.seq(_sw1, "Slush Rush"):
		return (not JS.truthy(JS.getp(teamDetails, "snow")))
	elif JS.seq(_sw1, "Swarm"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Bug"])))
	elif JS.seq(_sw1, "Torrent"):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["Water"])))) and (not (moves.has("flipturn")))))
	elif JS.seq(_sw1, "Serene Grace"):
		return ((not JS.truthy(JS.call_method(counter, "get", ["serenegrace"]))))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, isLead = null, isDoubles = null, teraType = null, role = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	var abilityAllowed = []
	var _it1 = abilities
	var _i2 = 0
	while _i2 < _it1.size():
		var ability = _it1[_i2]
		_i2 += 1
		if not (self.shouldCullAbility(ability, types, moves, abilities, counter, teamDetails, species, role, isLead, isDoubles)):
			abilityAllowed.append(ability)
	if (abilityAllowed.size() >= 1):
		return self.sample(abilityAllowed)
	if not (JS.truthy(abilityAllowed.size())):
		var _f3 = func(a = null):
			return JS.includes(["Chlorophyll", "Hydration", "Sand Force", "Sand Rush", "Slush Rush", "Solar Power", "Swift Swim"], a)
		var weatherAbilities = JS.filter(abilities, _f3)
		if JS.truthy(weatherAbilities.size()):
			return self.sample(weatherAbilities)
	return self.sample(abilities)

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if JS.truthy(JS.getp(species, "requiredItems")):
		if (JS.getp(species, "baseSpecies") == "Arceus"):
			return JS.getp(JS.getp(species, "requiredItems"), 0)
		return self.sample(JS.getp(species, "requiredItems"))
	if (role == "AV Pivot"):
		return "Assault Vest"
	if (ability == "Unburden"):
		return ("White Herb" if ((moves.has("closecombat")) or (moves.has("leafstorm"))) else "Sitrus Berry")
	if moves.has("acrobatics"):
		return ("Booster Energy" if (ability == "Protosynthesis") else "")
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if JS.seq(JS.getp(species, "id"), "regieleki"):
		return "Magnet"
	if JS.seq(JS.getp(species, "id"), "blaziken"):
		return "Life Orb"
	if JS.seq(JS.getp(species, "id"), "lokix"):
		return ("Silver Powder" if (role == "Fast Attacker") else "Life Orb")
	if JS.seq(JS.getp(species, "id"), "pawmot"):
		return "Leppa Berry"
	if ((JS.seq(JS.getp(species, "id"), "slaking")) or (((JS.seq(JS.getp(species, "id"), "persian")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"])))))))):
		return "Silk Scarf"
	if JS.seq(JS.getp(species, "id"), "luvdisc"):
		return "Binding Band"
	if (((JS.getp(species, "name") == "Latias")) or ((JS.getp(species, "name") == "Latios"))):
		return "Soul Dew"
	if ((((JS.includes(["froslass", "ambipom"], JS.getp(species, "id"))) or (moves.has("populationbomb")))) or ((((((ability == "Hustle")) and (JS.truthy(JS.call_method(counter, "get", ["setup"]))))) and (self.randomChance(1, 2))))):
		return "Wide Lens"
	if ((moves.has("clangoroussoul")) or (((JS.seq(JS.getp(species, "id"), "toxtricity")) and (moves.has("shiftgear"))))):
		return "Throat Spray"
	if ((JS.seq(JS.getp(species, "id"), "necrozmaduskmane")) or (JS.seq(JS.getp(species, "id"), "rhyperior"))):
		return "Weakness Policy"
	var _f1 = func(m = null):
		return moves.has(m)
	if ((JS.some(["dragonenergy", "waterspout"], _f1)) or (((JS.seq(JS.getp(species, "id"), "rampardos")) and ((role == "Choice Item user"))))):
		return "Choice Scarf"
	if ((JS.seq(JS.getp(species, "id"), "mabosstiff")) and (moves.has("jawlock"))):
		return "Shed Shell"
	if ((JS.seq(JS.getp(species, "id"), "terapagos")) and (moves.has("rapidspin"))):
		return "Heavy-Duty Boots"
	var _f2 = func(m_2 = null):
		return JS.seq(ability, m_2)
	if ((JS.some(["Cheek Pouch", "Cud Chew", "Harvest", "Ripen"], _f2)) or (moves.has("bellydrum"))):
		return "Sitrus Berry"
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if JS.some(["healingwish", "switcheroo", "trick"], _f3):
		if (((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (role == "Wallbreaker"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if JS.seq(JS.getp(species, "id"), "scyther"):
		return ("Eviolite" if ((isLead) and (not (moves.has("uturn")))) else "Heavy-Duty Boots")
	if ((JS.seq(JS.getp(species, "id"), "electivire")) and ((JS.call_method(counter, "get", ["Electric"]) < (3 - JS.to_num(moves.has("protect")))))):
		return "Expert Belt"
	if (ability == "Poison Heal"):
		return "Toxic Orb"
	if JS.getp(species, "nfe"):
		return "Eviolite"
	if moves.has("facade"):
		return ("Toxic Orb" if ((types.has("Fire")) or ((ability == "Toxic Boost"))) else "Flame Orb")
	if (((ability == "Magic Guard")) or ((((ability == "Sheer Force")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))))):
		return "Life Orb"
	if moves.has("dragondance"):
		return "Clear Amulet"
	if ((((JS.truthy(JS.call_method(counter, "get", ["skilllink"]))) and ((not (ability == "Skill Link"))))) and ((not JS.seq(JS.getp(species, "id"), "breloom")))):
		return "Loaded Dice"
	if ((moves.has("shellsmash")) and ((not (ability == "Weak Armor")))):
		return "White Herb"
	if ((moves.has("meteorbeam")) or (((moves.has("electroshot")) and (not (JS.truthy(JS.getp(teamDetails, "rain"))))))):
		return "Power Herb"
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	if (ability == "Gluttony"):
		return (self.sample(["Aguav", "Figy", "Iapapa", "Mago", "Wiki"]) + " Berry")
	if ((((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and ((not (ability == "Natural Cure"))))) and ((not (ability == "Shed Skin")))):
		return "Chesto Berry"
	if (((((not JS.seq(JS.getp(species, "id"), "yanmega"))) and ((self.dex.getEffectiveness("Rock", species) >= 2)))) and (not (types.has("Flying")))):
		return "Heavy-Duty Boots"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null):
	var scarfReqs = (((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))
	if (role == "Choice Item user"):
		if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])):
			return ("Choice Scarf" if ((scarfReqs) and (self.randomChance(1, 2))) else "Choice Band")
		else:
			return ("Choice Scarf" if ((scarfReqs) and (self.randomChance(1, 2))) else "Choice Specs")
	var _f1 = func(m = null):
		return moves.has(m)
	if (((role == "Wallbreaker")) and ((((((JS.call_method(counter, "get", ["Physical"]) >= JS.to_num(moves.size))) or ((JS.call_method(counter, "get", ["Special"]) >= JS.to_num(moves.size))))) or (((JS.seq(JS.call_method(counter, "get", ["Special"]), ((moves.size - 1)))) and (JS.some(["flipturn", "uturn"], _f1))))))):
		return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	var _f2 = func(m_2 = null):
		return moves.has(m_2)
	if JS.some(["blizzard", "originpulse", "precipiceblades"], _f2):
		return "Blunder Policy"
	if ((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) and ((not (role == "Wallbreaker")))):
		return "Assault Vest"
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if (((self.dex.getEffectiveness("Rock", species) >= 1)) or (((((moves.has("defog")) or (moves.has("rapidspin")))) and (((JS.truthy(JS.call_method(counter, "get", ["recovery"]))) or (JS.some(["flipturn", "partingshot", "shedtail", "uturn", "voltswitch"], _f3))))))):
		return "Heavy-Duty Boots"
	if ((JS.includes(["Wallbreaker", "Fast Attacker"], role)) or (((JS.seq(JS.getp(species, "id"), "golduck")) and (JS.call_method(self.prng, "randomChance", [1, 2]))))):
		var _f4 = func(m_4 = null):
			return JS.getp(m_4, "type")
		var damagingTypes = JS.map(([] + JS.iter(counter.basePowerMoves)), _f4)
		if (((JS.to_num(counter.basePowerMoves.size) >= 2)) and (JS.seq((JSSet.new(damagingTypes)).size, 1))):
			if (JS.getp(damagingTypes, 0) == "Normal"):
				return "Silk Scarf"
			return JS.getp(JS.getp(self.dex.species.get_(("arceus" + JS.getp(damagingTypes, 0))), "requiredItems"), 0)
	if ((JS.includes(["Bulky Attacker", "Bulky Setup", "Bulky Support"], role)) or (moves.has("substitute"))):
		return "Leftovers"
	var _f5 = func(m_5 = null):
		return (not moves.has(m_5))
	if (((((((((((((ability == "Protosynthesis")) or ((ability == "Quark Drive")))) and (not (isLead)))) and (not (JS.truthy(JS.call_method(counter, "get", ["hazards"])))))) and ((not JS.seq(JS.getp(species, "id"), "screamtail"))))) and ((((not JS.seq(JS.getp(species, "id"), "ironvaliant"))) or ((not (role == "Wallbreaker"))))))) and (JS.every(["flipturn", "uturn", "voltswitch"], _f5))):
		return "Booster Energy"
	if (role == "Imprisoner"):
		return "Leftovers"
	if (role == "Wallbreaker"):
		return "Life Orb"
	return "Sitrus Berry"

func getLevel(species = null, _unused1 = null):
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	return JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "level")

func randomSet(s = null, teamDetails = null, isLead = null, isDoubles = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	if isDoubles == null:
		isDoubles = false
	var species = self.dex.species.get_(s)
	var forme = (JS.getp(species, "name") if (JS.getp(species, "baseSpecies") == "Basculin") else self.getForme(species))
	var sets = JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets")
	var possibleSets = []
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var _it1 = sets
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		if ((((JS.truthy(JS.getp(teamDetails, "teraBlast"))) or (JS.call_method(ruleTable, "has", ["terastalclause"])))) and ((JS.getp(set_, "role") == "Tera Blast user"))):
			continue
		if ((((not (not (JS.truthy(JS.getp(teamDetails, "imprison"))))) and ((JS.to_num(JS.getp(teamDetails, "imprison")) >= 2)))) and ((JS.getp(set_, "role") == "Imprisoner"))):
			continue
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
	var teraTypes = JS.getp(set__2, "teraTypes")
	var teraType = self.sampleIfArray(teraTypes)
	var ability = ""
	var item = [null]
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var counter = self.queryMoves(moves, species, teraType, abilities)
	ability = self.getAbility(types, moves, abilities, counter, teamDetails, species, isLead, isDoubles, teraType, role)
	item[0] = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role, isDoubles)
	if (item[0] == null):
		item[0] = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role)
	var level = self.getLevel(species)
	var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
	var targetHP = hp
	var minimumHP = JS.floor_((JS.div((JS.floor_(((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + 100)) * level), 100) + 10))
	if (item[0] == "Life Orb"):
		targetHP = ((JS.floor_(JS.div(hp, 10)) * 10) - 1)
	elif moves.has("bellydrum"):
		targetHP = (JS.floor_(JS.div(hp, 2)) * 2)
	if (((((hp > targetHP)) and (((hp - targetHP) <= 3)))) and ((targetHP >= minimumHP))):
		if (JS.floor_((JS.div((JS.floor_((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + 100)) * level), 100) + 10)) >= targetHP):
			JS.setp(evs, "hp", 0)
			hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
			while (hp > targetHP):
				JS.setp(ivs, "hp", JS.getp(ivs, "hp") - 1)
				hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		else:
			while (hp > targetHP):
				JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
				hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
	var _f5 = func(m = null):
		var move = self.dex.moves.get_(m)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		if ((JS.seq(JS.getp(move, "id"), "shellsidearm")) and ((not (item[0] == "Choice Specs")))):
			return false
		if ((JS.seq(JS.getp(move, "id"), "terablast")) and (((JS.seq(JS.getp(species, "id"), "porygon")) or ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) > JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa"))))))):
			return false
		return (((((not (JS.getp(move, "category") == "Physical"))) or (JS.seq(JS.getp(move, "id"), "bodypress")))) or (JS.seq(JS.getp(move, "id"), "foulplay")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f5)
	if ((noAttackStatMoves) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	if ((moves.has("gyroball")) or (moves.has("trickroom"))):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", 0)
	if self.forceTeraType:
		teraType = self.forceTeraType
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "gender": JS.getp(species, "gender"), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item[0], "teraType": teraType, "role": role}

func randomFFATeam():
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
	var _t2 = JS.call_method(ruleTable, "has", ["potd"])
	var _t3 = (((null if JS.nullish(JS.getp(JS.global_obj, "Config")) else JS.getp(JS.getp(JS.global_obj, "Config"), "potd")) if (_t2) else _t2))
	var potdName = (_t3 if JS.truthy(_t3) else JS.NULL)
	var potd = (self.dex.species.get_(potdName) if JS.truthy(potdName) else JS.NULL)
	var baseFormes = {}
	var typeCount = {}
	var typeComboCount = {}
	var typeWeaknesses = {}
	var typeDoubleWeaknesses = {}
	var teamDetails = {}
	var numMaxLevelPokemon = 0
	var pokemonList = JS.keys(self.randomSets)
	var _t4 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t4, 0)
	var baseSpeciesPool = JS.getp(_t4, 1)
	var leadsRemaining = 1
	if ((JS.call_method(ruleTable, "has", ["pickedteamsize"])) or (JS.call_method(ruleTable, "has", ["teampreview"]))):
		leadsRemaining = 0
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var species = self.dex.species.get_(self.sample(JS.getp(pokemonPool, baseSpecies)))
		if not (JS.getp(species, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species, "baseSpecies"))):
			continue
		if ((JS.includes(["ogerponhearthflame", "terapagos"], JS.getp(species, "id"))) and (JS.truthy(JS.getp(teamDetails, "teraBlast")))):
			continue
		if (((JS.getp(species, "baseSpecies") == "Zoroark")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		var types = JS.getp(species, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species) > 0)) or ((((self.dex.getEffectiveness("Ice", species) > -2)) and (JS.includes(types, "Water"))))))
		var _t5 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t5 if JS.truthy(_t5) else 1)
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var skip = false
			var _it6 = types
			var _i7 = 0
			while _i7 < _it6.size():
				var typeName = _it6[_i7]
				_i7 += 1
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				continue
			var _it8 = self.dex.types.names()
			var _i9 = 0
			while _i9 < _it8.size():
				var typeName_2 = _it8[_i9]
				_i9 += 1
				if (self.dex.getEffectiveness(typeName_2, species) > 0):
					if not (JS.truthy(JS.getp(typeWeaknesses, typeName_2))):
						JS.setp(typeWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeWeaknesses, typeName_2)) >= (3 * limitFactor)):
						skip = true
						break
				if (self.dex.getEffectiveness(typeName_2, species) > 1):
					if not (JS.truthy(JS.getp(typeDoubleWeaknesses, typeName_2))):
						JS.setp(typeDoubleWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_2)) >= limitFactor):
						skip = true
						break
			if skip:
				continue
			var _f10 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f10).size()))):
				if not (JS.truthy(JS.getp(typeWeaknesses, "Fire"))):
					JS.setp(typeWeaknesses, "Fire", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Fire")) >= (3 * limitFactor)):
					continue
			if weakToFreezeDry:
				if not (JS.truthy(JS.getp(typeWeaknesses, "Freeze-Dry"))):
					JS.setp(typeWeaknesses, "Freeze-Dry", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) >= (4 * limitFactor)):
					continue
			if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
				continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= (3 * limitFactor)))):
			continue
		if (((null if JS.nullish(potd) else JS.getp(potd, "exists"))) and (((JS.seq(pokemon.size(), 1)) or (JS.seq(self.maxTeamSize, 1))))):
			species = potd
		var set_ = null
		if JS.truthy(leadsRemaining):
			if JS.includes(PSRandomBattlesGen9ffaTeamsMod.NO_LEAD_POKEMON, JS.getp(species, "baseSpecies")):
				if JS.seq((pokemon.size() + leadsRemaining), self.maxTeamSize):
					continue
				set_ = self.randomSet(species, teamDetails, false, isDoubles)
				pokemon.append(set_)
			else:
				set_ = self.randomSet(species, teamDetails, true, isDoubles)
				JS.unshift(pokemon, [set_])
				leadsRemaining = leadsRemaining - 1
		else:
			set_ = self.randomSet(species, teamDetails, false, isDoubles)
			pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species, "baseSpecies"), 1)
		var _it11 = types
		var _i12 = 0
		while _i12 < _it11.size():
			var typeName_3 = _it11[_i12]
			_i12 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		var _it13 = self.dex.types.names()
		var _i14 = 0
		while _i14 < _it13.size():
			var typeName_4 = _it13[_i14]
			_i14 += 1
			if (self.dex.getEffectiveness(typeName_4, species) > 0):
				JS.setp(typeWeaknesses, typeName_4, JS.to_num(JS.getp(typeWeaknesses, typeName_4)) + 1)
			if (self.dex.getEffectiveness(typeName_4, species) > 1):
				JS.setp(typeDoubleWeaknesses, typeName_4, JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_4)) + 1)
		if ((JS.includes(["Dry Skin", "Fluffy"], JS.getp(set_, "ability"))) and (JS.seq(self.dex.getEffectiveness("Fire", species), 0))):
			JS.setp(typeWeaknesses, "Fire", JS.to_num(JS.getp(typeWeaknesses, "Fire")) + 1)
		if weakToFreezeDry:
			JS.setp(typeWeaknesses, "Freeze-Dry", JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) + 1)
		if JS.seq(JS.getp(set_, "level"), 100):
			numMaxLevelPokemon = numMaxLevelPokemon + 1
		if (((JS.getp(set_, "ability") == "Drizzle")) or (JS.includes(JS.getp(set_, "moves"), "raindance"))):
			JS.setp(teamDetails, "rain", 1)
		if (((((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Orichalcum Pulse")))) or (JS.includes(JS.getp(set_, "moves"), "sunnyday"))):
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
		if ((JS.includes(JS.getp(set_, "moves"), "auroraveil")) or (((JS.includes(JS.getp(set_, "moves"), "reflect")) and (JS.includes(JS.getp(set_, "moves"), "lightscreen"))))):
			JS.setp(teamDetails, "screens", 1)
		if ((JS.seq(JS.getp(set_, "role"), "Tera Blast user")) or (JS.includes(["ogerponhearthflame", "terapagos"], JS.getp(species, "id")))):
			JS.setp(teamDetails, "teraBlast", 1)
		if JS.seq(JS.getp(set_, "role"), "Imprisoner"):
			JS.setp(teamDetails, "imprison", (((JS.getp(teamDetails, "imprison") if JS.truthy(JS.getp(teamDetails, "imprison")) else 0)) + 1))
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

