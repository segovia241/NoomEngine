class_name PSRandomChatBatsTeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/chatbats/teams.ts (RandomChatBatsTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomChatBatsTeams = {"randomSets": true}

func _init(a1 = null, a2 = null) -> void:
	if PSObject._skip_init:
		return
	super(a1, a2)
	self.randomSets = JS.require("data/random-battles/chatbats/random-sets.json")

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it1 = PSRandomBattlesChatbatsTeamsMod.MOVE_PAIRS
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
		var _it3 = PSRandomBattlesChatbatsTeamsMod.MOVE_PAIRS
		var _i4 = 0
		while _i4 < _it3.size():
			var pair_2 = _it3[_i4]
			_i4 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	var statusMoves = self.cachedStatusMoves
	if ((JS.truthy(JS.getp(teamDetails, "screens"))) and ((movePool.size() >= (self.maxMoveCount + 2)))):
		if JS.includes(movePool, "reflect"):
			self.fastPop(movePool, JS.index_of(movePool, "reflect"))
		if JS.includes(movePool, "lightscreen"):
			self.fastPop(movePool, JS.index_of(movePool, "lightscreen"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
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
	if isDoubles:
		var doublesIncompatiblePairs = [[PSRandomBattlesChatbatsTeamsMod.SPEED_CONTROL, PSRandomBattlesChatbatsTeamsMod.SPEED_CONTROL], [PSRandomBattlesChatbatsTeamsMod.HAZARDS, PSRandomBattlesChatbatsTeamsMod.HAZARDS], [PSRandomBattlesChatbatsTeamsMod.PROTECT_MOVES, PSRandomBattlesChatbatsTeamsMod.PROTECT_MOVES], ["rockslide", "stoneedge"], [PSRandomBattlesChatbatsTeamsMod.SETUP, ["fakeout", "helpinghand"]], [PSRandomBattlesChatbatsTeamsMod.PROTECT_MOVES, "wideguard"], [["fierydance", "fireblast"], "heatwave"], ["dazzlinggleam", ["fleurcannon", "moonblast"]], ["poisongas", ["toxicspikes", "willowisp"]], [PSRandomBattlesChatbatsTeamsMod.RECOVERY_MOVES, "healpulse"], ["lifedew", "healpulse"], ["haze", "icywind"], [["hydropump", "muddywater"], ["muddywater", "scald"]], ["disable", "encore"], ["freezedry", "icebeam"], ["energyball", "leafstorm"], ["wildcharge", "thunderbolt"], ["earthpower", "sandsearstorm"], ["coaching", ["helpinghand", "howl"]]]
		var _it5 = doublesIncompatiblePairs
		var _i6 = 0
		while _i6 < _it5.size():
			var pair_3 = _it5[_i6]
			_i6 += 1
			self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
		if (not (role == "Offensive Protect")):
			self.incompatibleMoves(moves, movePool, PSRandomBattlesChatbatsTeamsMod.PROTECT_MOVES, ["flipturn", "uturn"])
	var incompatiblePairs = [[statusMoves, ["healingwish", "switcheroo", "trick"]], [PSRandomBattlesChatbatsTeamsMod.SETUP, PSRandomBattlesChatbatsTeamsMod.PIVOT_MOVES], [PSRandomBattlesChatbatsTeamsMod.SETUP, PSRandomBattlesChatbatsTeamsMod.HAZARDS], [PSRandomBattlesChatbatsTeamsMod.SETUP, ["defog", "nuzzle", "toxic", "yawn", "haze"]], [PSRandomBattlesChatbatsTeamsMod.PHYSICAL_SETUP, PSRandomBattlesChatbatsTeamsMod.PHYSICAL_SETUP], [PSRandomBattlesChatbatsTeamsMod.SPECIAL_SETUP, "thunderwave"], ["substitute", PSRandomBattlesChatbatsTeamsMod.PIVOT_MOVES], [PSRandomBattlesChatbatsTeamsMod.SPEED_SETUP, ["aquajet", "rest", "trickroom"]], ["curse", ["irondefense", "rapidspin"]], ["dragondance", "dracometeor"], ["surf", "hydropump"], ["liquidation", "wavecrash"], ["aquajet", "flipturn"], ["gigadrain", "leafstorm"], ["powerwhip", "hornleech"], [["airslash", "bravebird", "hurricane"], ["airslash", "bravebird", "hurricane"]], ["knockoff", "foulplay"], ["throatchop", ["crunch", "lashout"]], ["doubleedge", ["bodyslam", "headbutt"]], ["fireblast", ["fierydance", "flamethrower"]], ["lavaplume", "magmastorm"], ["thunderpunch", "wildcharge"], [["thunderbolt", "discharge", "thunder"], ["thunderbolt", "discharge", "thunder"]], ["gunkshot", ["direclaw", "poisonjab", "sludgebomb"]], ["aurasphere", "focusblast"], ["closecombat", "drainpunch"], ["bugbite", "pounce"], [["dragonpulse", "spacialrend"], "dracometeor"], ["heavyslam", "flashcannon"], ["alluringvoice", "dazzlinggleam"], ["taunt", "disable"], [["thunderwave", "toxic"], ["thunderwave", "willowisp"]], [["thunderwave", "toxic", "willowisp"], "toxicspikes"]]
	var _it7 = incompatiblePairs
	var _i8 = 0
	while _i8 < _it7.size():
		var pair_4 = _it7[_i8]
		_i8 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_4, 0), JS.getp(pair_4, 1))
	if not (types.has("Ice")):
		self.incompatibleMoves(moves, movePool, "icebeam", "icywind")
	if not (isDoubles):
		self.incompatibleMoves(moves, movePool, ["taunt", "strengthsap"], "encore")
	if ((not (types.has("Dark"))) and ((not (teraType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", "suckerpunch")
	if not (JS.includes(abilities, "Prankster")):
		self.incompatibleMoves(moves, movePool, "thunderwave", "yawn")
	if JS.seq(JS.getp(species, "id"), "lurantis"):
		self.incompatibleMoves(moves, movePool, "leafstorm", "powerwhip")
	if JS.seq(JS.getp(species, "id"), "ironcrown"):
		self.incompatibleMoves(moves, movePool, "kingsshield", "stealthrock")
	if JS.seq(JS.getp(species, "id"), "ironcrown"):
		self.incompatibleMoves(moves, movePool, "kingsshield", "rest")
	if JS.seq(JS.getp(species, "id"), "ironcrown"):
		self.incompatibleMoves(moves, movePool, "rest", "stealthrock")
	if JS.seq(JS.getp(species, "id"), "carbink"):
		self.incompatibleMoves(moves, movePool, "spikes", "stealthrock")
	if JS.seq(JS.getp(species, "id"), "moltres"):
		self.incompatibleMoves(moves, movePool, "bravebird", "woodhammer")
	if JS.seq(JS.getp(species, "id"), "moltres"):
		self.incompatibleMoves(moves, movePool, "flareblitz", "wavecrash")
	if JS.seq(JS.getp(species, "id"), "kommoo"):
		self.incompatibleMoves(moves, movePool, "aurasphere", "closecombat")
	if JS.seq(JS.getp(species, "id"), "archaludon"):
		self.incompatibleMoves(moves, movePool, "scald", "hydropump")
	if JS.seq(JS.getp(species, "id"), "abomasnowmega"):
		self.incompatibleMoves(moves, movePool, "iceshard", "snowscape")
	if JS.seq(JS.getp(species, "id"), "regieleki"):
		self.incompatibleMoves(moves, movePool, "blazingtorque", "soak")
	if JS.seq(JS.getp(species, "id"), "golurk"):
		self.incompatibleMoves(moves, movePool, "icepunch", "dynamicpunch")
	if JS.seq(JS.getp(species, "id"), "ogerponhearthflame"):
		self.incompatibleMoves(moves, movePool, "crabhammer", "stoneedge")
	if JS.seq(JS.getp(species, "id"), "hitmontop"):
		self.incompatibleMoves(moves, movePool, "bulkup", "rapidspin")
	if JS.seq(JS.getp(species, "id"), "mesprit"):
		self.incompatibleMoves(moves, movePool, "psychic", "storedpower")
	if JS.seq(JS.getp(species, "id"), "primeape"):
		self.incompatibleMoves(moves, movePool, "knockoff", "earthquake")
	if JS.seq(JS.getp(species, "id"), "feraligatrmega"):
		self.incompatibleMoves(moves, movePool, "thunderfang", "poisonfang")
	if JS.seq(JS.getp(species, "id"), "salazzle"):
		self.incompatibleMoves(moves, movePool, "malignantchain", "venoshock")
	if JS.seq(JS.getp(species, "id"), "glimmora"):
		self.incompatibleMoves(moves, movePool, "powergem", "meteorbeam")
	if JS.seq(JS.getp(species, "id"), "wobbuffet"):
		self.incompatibleMoves(moves, movePool, "shedtail", "encore")
	if JS.seq(JS.getp(species, "id"), "wobbuffet"):
		self.incompatibleMoves(moves, movePool, "nightshade", "guillotine")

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
	if (role == "Tera Blast user"):
		counter[0] = self.addMove("terablast", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.getp(species, "requiredMove"):
		var move = JS.getp(self.dex.moves.get_(JS.getp(species, "requiredMove")), "id")
		counter[0] = self.addMove(move, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.seq(JS.getp(species, "id"), "chiyu"):
		if JS.includes(movePool, "splash"):
			counter[0] = self.addMove("splash", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.seq(JS.getp(species, "id"), "infernape")) and (JS.includes(movePool, "mindblown"))):
		counter[0] = self.addMove("mindblown", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		counter[0] = self.addMove("alloutassault", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(movePool, "facade")) and (JS.includes(abilities, "Guts"))):
		counter[0] = self.addMove("facade", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var _it4 = ["nightshade", "revelationdance", "revivalblessing", "stickyweb"]
	var _i5 = 0
	while _i5 < _it4.size():
		var moveid_2 = _it4[_i5]
		_i5 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(movePool, "trickroom")) and ((role == "Doubles Wallbreaker"))):
		counter[0] = self.addMove("trickroom", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((((not (isDoubles)) and (JS.seq(types.size, 1)))) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((((((JS.seq(types.size, 1)) and (types.has("Water")))) and ((role == "Wallbreaker")))) and (JS.includes(movePool, "flipturn"))):
		counter[0] = self.addMove("flipturn", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.seq(JS.getp(species, "id"), "smeargle"):
		if JS.includes(movePool, "spore"):
			counter[0] = self.addMove("spore", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if isDoubles:
		var doublesEnforcedMoves = ["auroraveil", "mortalspin", "spore"]
		var _it6 = doublesEnforcedMoves
		var _i7 = 0
		while _i7 < _it6.size():
			var moveid_3 = _it6[_i7]
			_i7 += 1
			if JS.includes(movePool, moveid_3):
				counter[0] = self.addMove(moveid_3, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if ((JS.includes(movePool, "fakeout")) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 50))):
			counter[0] = self.addMove("fakeout", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if ((JS.includes(movePool, "tailwind")) and (((JS.includes(abilities, "Prankster")) or (JS.includes(abilities, "Gale Wings"))))):
			counter[0] = self.addMove("tailwind", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if ((JS.includes(movePool, "thunderwave")) and (JS.includes(abilities, "Prankster"))):
			counter[0] = self.addMove("thunderwave", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(["Bulky Attacker", "Bulky Setup", "Wallbreaker", "Doubles Wallbreaker"], role)) or (JS.includes(PSRandomBattlesChatbatsTeamsMod.PRIORITY_POKEMON, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it8 = movePool
		var _i9 = 0
		while _i9 < _it8.size():
			var moveid_4 = _it8[_i9]
			_i9 += 1
			var move_2 = self.dex.moves.get_(moveid_4)
			var moveType = self.getMoveType(move_2, species, abilities, teraType)
			if ((((types.has(moveType)) and ((((JS.to_num(JS.getp(move_2, "priority")) > 0)) or ((((moveid_4 == "grassyglide")) and (JS.includes(abilities, "Grassy Surge")))))))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_4)
		if JS.truthy(priorityMoves.size()):
			var moveid_5 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_5, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.seq(JS.getp(species, "id"), "moltres"):
		var typeToEnforce = ("Fire" if self.randomChance(1, 2) else "Flying")
		var stabMoves = []
		var _it10 = movePool
		var _i11 = 0
		while _i11 < _it10.size():
			var moveid_6 = _it10[_i11]
			_i11 += 1
			var move_3 = self.dex.moves.get_(moveid_6)
			var moveType_2 = self.getMoveType(move_3, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_6))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(typeToEnforce, moveType_2))):
				stabMoves.append(moveid_6)
		while JS.invoke(runEnforcementChecker, [typeToEnforce]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_7 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_7, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var _it12 = JS.iter(types)
	var _i13 = 0
	while _i13 < _it12.size():
		var type = _it12[_i13]
		_i13 += 1
		if JS.seq(JS.getp(species, "id"), "moltres"):
			break
		if JS.seq(JS.getp(species, "id"), "meowscarada"):
			break
		var stabMoves_2 = []
		var _it14 = movePool
		var _i15 = 0
		while _i15 < _it14.size():
			var moveid_8 = _it14[_i15]
			_i15 += 1
			var move_4 = self.dex.moves.get_(moveid_8)
			var moveType_3 = self.getMoveType(move_4, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_8))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(type, moveType_3))):
				stabMoves_2.append(moveid_8)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves_2.size())):
				break
			var moveid_9 = self.sampleNoReplace(stabMoves_2)
			counter[0] = self.addMove(moveid_9, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((((not (JS.truthy(JS.call_method(counter[0], "get", ["stabtera"])))) and (not (JS.includes(["Bulky Support", "Doubles Support"], role))))) and (not (JS.includes(abilities, "Protean")))):
		var stabMoves_3 = []
		var _it16 = movePool
		var _i17 = 0
		while _i17 < _it16.size():
			var moveid_10 = _it16[_i17]
			_i17 += 1
			var move_5 = self.dex.moves.get_(moveid_10)
			var moveType_4 = self.getMoveType(move_5, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_10))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (JS.seq(teraType, moveType_4))):
				stabMoves_3.append(moveid_10)
		if JS.truthy(stabMoves_3.size()):
			var moveid_11 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_11, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((not (JS.truthy(JS.call_method(counter[0], "get", ["stab"])))) and (not (JS.includes(abilities, "Protean")))):
		var stabMoves_4 = []
		var _it18 = movePool
		var _i19 = 0
		while _i19 < _it18.size():
			var moveid_12 = _it18[_i19]
			_i19 += 1
			var move_6 = self.dex.moves.get_(moveid_12)
			var moveType_5 = self.getMoveType(move_6, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_12))) and (((JS.truthy(JS.getp(move_6, "basePower"))) or (JS.truthy(JS.getp(move_6, "basePowerCallback"))))))) and (types.has(moveType_5))):
				stabMoves_4.append(moveid_12)
		if JS.truthy(stabMoves_4.size()):
			var moveid_13 = self.sample(stabMoves_4)
			counter[0] = self.addMove(moveid_13, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup"], role):
		var _f20 = func(moveid_14 = null):
			return JS.includes(PSRandomBattlesChatbatsTeamsMod.RECOVERY_MOVES, moveid_14)
		var recoveryMoves = JS.filter(movePool, _f20)
		if JS.truthy(recoveryMoves.size()):
			var moveid_15 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_15, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((role.contains("Setup")) or ((role == "Tera Blast user"))):
		var _f21 = func(moveid_16 = null):
			return ((JS.includes(PSRandomBattlesChatbatsTeamsMod.SETUP, moveid_16)) and (not (JS.includes(PSRandomBattlesChatbatsTeamsMod.SPEED_SETUP, moveid_16))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f21)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_17 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		else:
			var _f22 = func(moveid_18 = null):
				return JS.includes(PSRandomBattlesChatbatsTeamsMod.SETUP, moveid_18)
			var setupMoves = JS.filter(movePool, _f22)
			if JS.truthy(setupMoves.size()):
				var moveid_19 = self.sample(setupMoves)
				counter[0] = self.addMove(moveid_19, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (role == "Doubles Support"):
		var _it23 = ["fakeout", "followme", "ragepowder"]
		var _i24 = 0
		while _i24 < _it23.size():
			var moveid_20 = _it23[_i24]
			_i24 += 1
			if JS.includes(movePool, moveid_20):
				counter[0] = self.addMove(moveid_20, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if role.contains("Protect"):
		var _f25 = func(moveid_21 = null):
			return JS.includes(PSRandomBattlesChatbatsTeamsMod.PROTECT_MOVES, moveid_21)
		var protectMoves = JS.filter(movePool, _f25)
		if JS.truthy(protectMoves.size()):
			var moveid_22 = self.sample(protectMoves)
			counter[0] = self.addMove(moveid_22, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it26 = movePool
		var _i27 = 0
		while _i27 < _it26.size():
			var moveid_23 = _it26[_i27]
			_i27 += 1
			var move_7 = self.dex.moves.get_(moveid_23)
			if ((not (JS.includes(self.noStab, moveid_23))) and ((not (JS.getp(move_7, "category") == "Status")))):
				attackingMoves.append(moveid_23)
		if JS.truthy(attackingMoves.size()):
			var moveid_24 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_24, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.includes(["AV Pivot", "Fast Support", "Bulky Support", "Bulky Protect", "Doubles Support"], role)):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it28 = movePool
			var _i29 = 0
			while _i29 < _it28.size():
				var moveid_25 = _it28[_i29]
				_i29 += 1
				var move_8 = self.dex.moves.get_(moveid_25)
				var moveType_6 = self.getMoveType(move_8, species, abilities, teraType)
				if ((not (JS.includes(self.noStab, moveid_25))) and (((JS.truthy(JS.getp(move_8, "basePower"))) or (JS.truthy(JS.getp(move_8, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_6)):
						coverageMoves.append(moveid_25)
			if JS.truthy(coverageMoves.size()):
				var moveid_26 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_26, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			var _it30 = movePool
			var _i31 = 0
			while _i31 < _it30.size():
				var moveid_27 = _it30[_i31]
				_i31 += 1
				moves.add(moveid_27)
			break
		var moveid_28 = self.sample(movePool)
		counter[0] = self.addMove(moveid_28, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		var _it32 = PSRandomBattlesChatbatsTeamsMod.MOVE_PAIRS
		var _i33 = 0
		while _i33 < _it32.size():
			var pair = _it32[_i33]
			_i33 += 1
			if ((JS.seq(moveid_28, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			if ((JS.seq(moveid_28, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	return moves

func randomSet(s = null, teamDetails = null, isLead = null, isDoubles = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	if isDoubles == null:
		isDoubles = false
	var species = self.dex.species.get_(s)
	var forme = self.getForme(species)
	var sets = JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets")
	var possibleSets = []
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var _it1 = sets
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var abilities = JS.getp(set_, "abilities")
		if ((((isLead) and (((JS.includes(abilities, "Protosynthesis")) or (JS.includes(abilities, "Quark Drive")))))) and ((JS.getp(set_, "role") == "Fast Bulky Setup"))):
			continue
		if ((((JS.truthy(JS.getp(teamDetails, "teraBlast"))) or (JS.call_method(ruleTable, "has", ["terastalclause"])))) and ((JS.getp(set_, "role") == "Tera Blast user"))):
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
	var item = ""
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities_2 = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities_2, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var counter = self.queryMoves(moves, species, teraType, abilities_2)
	ability = self.getAbility(types, moves, abilities_2, counter, teamDetails, species, isLead, isDoubles, teraType, role)
	var _t5 = (JS.getp(species, "requiredItem") if (JS.getp(species, "requiredItem")) else self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role, isDoubles))
	item = (_t5 if (_t5) else "")
	if (item == ""):
		item = (self.sample(JS.getp(set__2, "items")) if JS.truthy(JS.getp(set__2, "items")) else self.getItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role))
	var level = self.getLevel(species, isDoubles)
	var srImmunity = (((((ability == "Magic Guard")) or ((ability == "Frost Cloak")))) or ((item == "Heavy-Duty Boots")))
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species))
	var _f6 = func(m = null):
		return moves.has(m)
	if JS.some(["axekick", "highjumpkick", "jumpkick"], _f6):
		srWeakness = 2
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((moves.has("substitute")) and (JS.includes(["Sitrus Berry", "Salac Berry"], item))):
			if JS.seq(JS.mod(hp, 4), 0):
				break
		elif ((((moves.has("bellydrum")) or (moves.has("filletaway")))) and ((((item == "Sitrus Berry")) or ((ability == "Gluttony"))))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		elif ((moves.has("substitute")) and (moves.has("endeavor"))):
			if (JS.mod(hp, 4) > 0):
				break
		else:
			if (((((srWeakness <= 0)) or ((ability == "Regenerator")))) or (JS.includes(["Leftovers", "Life Orb"], item))):
				break
			if (((not (item == "Sitrus Berry"))) and ((JS.mod(hp, (JS.div(4, srWeakness))) > 0))):
				break
			if (((item == "Sitrus Berry")) and (JS.seq(JS.mod(hp, (JS.div(4, srWeakness))), 0))):
				break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	var _f7 = func(m_2 = null):
		var move = self.dex.moves.get_(m_2)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		if JS.seq(JS.getp(move, "id"), "shellsidearm"):
			return false
		if ((JS.seq(JS.getp(move, "id"), "terablast")) and (((((JS.seq(JS.getp(species, "id"), "porygon2")) or (moves.has("shiftgear")))) or ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) > JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa"))))))):
			return false
		return (((((not (JS.getp(move, "category") == "Physical"))) or (JS.seq(JS.getp(move, "id"), "bodypress")))) or (JS.seq(JS.getp(move, "id"), "foulplay")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f7)
	if ((((((noAttackStatMoves) and (not (moves.has("transform"))))) and ((not (JS.getp(self.format, "mod") == "partnersincrime"))))) and ((not JS.seq(JS.getp(species, "id"), "illumise")))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	if ((((moves.has("gyroball")) or (moves.has("trickroom")))) or (moves.has("archaicglare"))):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", 0)
	if self.forceTeraType:
		teraType = self.forceTeraType
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "gender": ("M" if (JS.getp(species, "baseSpecies") == "Greninja") else ((JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))))), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "teraType": teraType, "role": role}

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if JS.seq(JS.getp(species, "id"), "ironcrown"):
		return ("Chesto Berry" if moves.has("rest") else "Leftovers")
	if JS.seq(JS.getp(species, "id"), "dugtrio"):
		return ("Focus Sash" if moves.has("swordsdance") else "Choice Band")
	if ((JS.seq(JS.getp(species, "id"), "mesprit")) and (moves.has("aquaring"))):
		return "Leftovers"
	if JS.seq(JS.getp(species, "id"), "electrode"):
		return ("Heavy-Duty Boots" if moves.has("rapidspin") else self.sample(["Normal Gem", "Heavy-Duty Boots"]))
	if JS.seq(JS.getp(species, "id"), "empoleon"):
		return ("Loaded Dice" if moves.has("watershuriken") else "Leftovers")
	if JS.seq(JS.getp(species, "id"), "glastrier"):
		return ("Heavy-Duty Boots" if moves.has("swordsdance") else "Assault Vest")
	if ((JS.seq(JS.getp(species, "id"), "dodrio")) and (moves.has("drillpeck"))):
		return "Life Orb"
	if ((JS.seq(JS.getp(species, "id"), "dodrio")) and (moves.has("bravebird"))):
		return "Heavy-Duty Boots"
	if ((JS.seq(JS.getp(species, "id"), "kyuremblack")) and (moves.has("roost"))):
		return "Heavy-Duty Boots"
	if ((JS.seq(JS.getp(species, "id"), "pelipper")) and (moves.has("roost"))):
		return "Heavy-Duty Boots"
	if JS.seq(JS.getp(species, "id"), "articunogalar"):
		return ("Heavy-Duty Boots" if moves.has("roost") else "Choice Specs")
	if JS.seq(JS.getp(species, "id"), "glimmora"):
		return ("Power Herb" if moves.has("meteorbeam") else "Air Balloon")

func randomChatBatsTeam():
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
	var numMaxLevelPokemon = 0
	var pokemonList = JS.keys(self.randomSets)
	var _t2 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t2, 0)
	var baseSpeciesPool = JS.getp(_t2, 1)
	var leadsRemaining = (2 if (JS.getp(self.format, "gameType") == "doubles") else 1)
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		if ((hasMega) and (((((JS.seq(baseSpecies, "Typhlosion")) or (JS.seq(baseSpecies, "Altaria")))) or (JS.seq(baseSpecies, "Raticate"))))):
			continue
		var currentSpeciesPool = []
		var _it3 = JS.getp(pokemonPool, baseSpecies)
		var _i4 = 0
		while _i4 < _it3.size():
			var poke = _it3[_i4]
			_i4 += 1
			var species = self.dex.species.get_(poke)
			if ((hasMega) and (JS.getp(species, "isMega"))):
				continue
			currentSpeciesPool.append(species)
		var species_2 = self.sample(currentSpeciesPool)
		if not (JS.getp(species_2, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species_2, "baseSpecies"))):
			continue
		if ((hasMega) and (JS.getp(species_2, "isMega"))):
			continue
		if (((((JS.getp(species_2, "baseSpecies") == "Ogerpon")) or ((JS.getp(species_2, "baseSpecies") == "Terapagos")))) and (JS.truthy(JS.getp(teamDetails, "teraBlast")))):
			continue
		if (((JS.getp(species_2, "baseSpecies") == "Zoroark")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		var types = JS.getp(species_2, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species_2) > 0)) or ((((self.dex.getEffectiveness("Ice", species_2) > -2)) and (JS.includes(types, "Water"))))))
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
				if (self.dex.getEffectiveness(typeName_2, species_2) > 0):
					if not (JS.truthy(JS.getp(typeWeaknesses, typeName_2))):
						JS.setp(typeWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeWeaknesses, typeName_2)) >= (3 * limitFactor)):
						skip = true
						break
				if (self.dex.getEffectiveness(typeName_2, species_2) > 1):
					if not (JS.truthy(JS.getp(typeDoubleWeaknesses, typeName_2))):
						JS.setp(typeDoubleWeaknesses, typeName_2, 0)
					if (JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_2)) >= (1 * JS.to_num(limitFactor))):
						skip = true
						break
			if skip:
				continue
			var _f10 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species_2), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species_2, "abilities")), _f10).size()))):
				if not (JS.truthy(JS.getp(typeWeaknesses, "Fire"))):
					JS.setp(typeWeaknesses, "Fire", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Fire")) >= (3 * limitFactor)):
					continue
			if weakToFreezeDry:
				if not (JS.truthy(JS.getp(typeWeaknesses, "Freeze-Dry"))):
					JS.setp(typeWeaknesses, "Freeze-Dry", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) >= (4 * limitFactor)):
					continue
			if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species_2, isDoubles), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
				continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= (3 * limitFactor)))):
			continue
		var set_ = null
		if JS.truthy(leadsRemaining):
			if ((((isDoubles) and (JS.includes(PSRandomBattlesChatbatsTeamsMod.DOUBLES_NO_LEAD_POKEMON, JS.getp(species_2, "baseSpecies"))))) or (((not (isDoubles)) and (JS.includes(PSRandomBattlesChatbatsTeamsMod.NO_LEAD_POKEMON, JS.getp(species_2, "baseSpecies")))))):
				if JS.seq((pokemon.size() + leadsRemaining), self.maxTeamSize):
					continue
				set_ = self.randomSet(species_2, teamDetails, false, isDoubles)
				pokemon.append(set_)
			else:
				set_ = self.randomSet(species_2, teamDetails, true, isDoubles)
				JS.unshift(pokemon, [set_])
				leadsRemaining = leadsRemaining - 1
		else:
			set_ = self.randomSet(species_2, teamDetails, false, isDoubles)
			pokemon.append(set_)
		var item = self.dex.items.get_(JS.getp(set_, "item"))
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species_2, "baseSpecies"), 1)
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
			if (self.dex.getEffectiveness(typeName_4, species_2) > 0):
				JS.setp(typeWeaknesses, typeName_4, JS.to_num(JS.getp(typeWeaknesses, typeName_4)) + 1)
			if (self.dex.getEffectiveness(typeName_4, species_2) > 1):
				JS.setp(typeDoubleWeaknesses, typeName_4, JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_4)) + 1)
		if ((JS.includes(["Dry Skin", "Fluffy"], JS.getp(set_, "ability"))) and (JS.seq(self.dex.getEffectiveness("Fire", species_2), 0))):
			JS.setp(typeWeaknesses, "Fire", JS.to_num(JS.getp(typeWeaknesses, "Fire")) + 1)
		if weakToFreezeDry:
			JS.setp(typeWeaknesses, "Freeze-Dry", JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) + 1)
		if JS.seq(JS.getp(set_, "level"), 100):
			numMaxLevelPokemon = numMaxLevelPokemon + 1
		if JS.truthy(JS.getp(item, "megaStone")):
			hasMega = true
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
		if ((((JS.seq(JS.getp(set_, "role"), "Tera Blast user")) or ((JS.getp(species_2, "baseSpecies") == "Ogerpon")))) or ((JS.getp(species_2, "baseSpecies") == "Terapagos"))):
			JS.setp(teamDetails, "teraBlast", 1)
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

