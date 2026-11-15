class_name PSRandomBabyTeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen9baby/teams.ts (RandomBabyTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomBabyTeams = {"randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen9baby/sets.json")
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		return ((not JS.truthy(JS.call_method(counter, "get", ["Bug"]))))
	JS.setp(self.moveEnforcementCheckers, "Bug", _f1)
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null, species = null):
		return (((not (JS.truthy(JS.call_method(counter_2, "get", ["Grass"])))) and ((not JS.seq(JS.getp(species, "id"), "rowlet")))))
	JS.setp(self.moveEnforcementCheckers, "Grass", _f2)

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it1 = PSRandomBattlesGen9babyTeamsMod.MOVE_PAIRS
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
		var _it3 = PSRandomBattlesGen9babyTeamsMod.MOVE_PAIRS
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
	var incompatiblePairs = [[PSRandomBattlesGen9babyTeamsMod.SETUP, "defog"], [PSRandomBattlesGen9babyTeamsMod.SETUP, PSRandomBattlesGen9babyTeamsMod.PIVOT_MOVES], [PSRandomBattlesGen9babyTeamsMod.SETUP, PSRandomBattlesGen9babyTeamsMod.HAZARDS], [PSRandomBattlesGen9babyTeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen9babyTeamsMod.PHYSICAL_SETUP], [statusMoves, ["destinybond", "healingwish", "switcheroo", "trick"]], ["curse", "rapidspin"], [["alluringvoice", "dazzlinggleam", "drainingkiss", "moonblast"], ["alluringvoice", "dazzlinggleam", "drainingkiss", "moonblast"]], [["bulletseed", "gigadrain", "leafstorm", "powerwhip", "seedbomb"], ["bulletseed", "gigadrain", "leafstorm", "seedbomb"]], [["hypnosis", "thunderwave", "toxic", "willowisp", "yawn"], ["hypnosis", "thunderwave", "toxic", "willowisp", "yawn"]], ["roar", "yawn"], ["dragonclaw", "outrage"], ["dracometeor", "dragonpulse"], ["toxic", "toxicspikes"], ["rockblast", "stoneedge"], ["bodyslam", "doubleedge"], ["gunkshot", "poisonjab"], [["hydropump", "liquidation"], "surf"], ["psychic", "psyshock"]]
	var _it5 = incompatiblePairs
	var _i6 = 0
	while _i6 < _it5.size():
		var pair_3 = _it5[_i6]
		_i6 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))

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
	if ((JS.includes(movePool, "facade")) and (JS.includes(abilities, "Guts"))):
		counter[0] = self.addMove("facade", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(movePool, "stickyweb"):
		counter[0] = self.addMove("stickyweb", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(movePool, "knockoff")) and ((not (role == "Bulky Support")))):
		counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.seq(types.size, 1)) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (role == "Wallbreaker"):
		var priorityMoves = []
		var _it4 = movePool
		var _i5 = 0
		while _i5 < _it4.size():
			var moveid_2 = _it4[_i5]
			_i5 += 1
			var move_2 = self.dex.moves.get_(moveid_2)
			var moveType = self.getMoveType(move_2, species, abilities, teraType)
			if ((((types.has(moveType)) and ((((JS.to_num(JS.getp(move_2, "priority")) > 0)) or ((((moveid_2 == "grassyglide")) and (JS.includes(abilities, "Grassy Surge")))))))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_2)
		if JS.truthy(priorityMoves.size()):
			var moveid_3 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_3, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var _it6 = JS.iter(types)
	var _i7 = 0
	while _i7 < _it6.size():
		var type = _it6[_i7]
		_i7 += 1
		var stabMoves = []
		var _it8 = movePool
		var _i9 = 0
		while _i9 < _it8.size():
			var moveid_4 = _it8[_i9]
			_i9 += 1
			var move_3 = self.dex.moves.get_(moveid_4)
			var moveType_2 = self.getMoveType(move_3, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_4))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_4)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_5 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_5, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((not (JS.truthy(JS.call_method(counter[0], "get", ["stabtera"])))) and ((not (role == "Bulky Support")))):
		var stabMoves_2 = []
		var _it10 = movePool
		var _i11 = 0
		while _i11 < _it10.size():
			var moveid_6 = _it10[_i11]
			_i11 += 1
			var move_4 = self.dex.moves.get_(moveid_6)
			var moveType_3 = self.getMoveType(move_4, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_6))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(teraType, moveType_3))):
				stabMoves_2.append(moveid_6)
		if JS.truthy(stabMoves_2.size()):
			var moveid_7 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_7, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it12 = movePool
		var _i13 = 0
		while _i13 < _it12.size():
			var moveid_8 = _it12[_i13]
			_i13 += 1
			var move_5 = self.dex.moves.get_(moveid_8)
			var moveType_4 = self.getMoveType(move_5, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_8))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_8)
		if JS.truthy(stabMoves_3.size()):
			var moveid_9 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_9, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(abilities, "Contrary"):
		var _f14 = func(moveid_10 = null):
			return JS.includes(PSRandomBattlesGen9babyTeamsMod.CONTRARY_MOVES, moveid_10)
		var contraryMoves = JS.filter(movePool, _f14)
		var _it15 = contraryMoves
		var _i16 = 0
		while _i16 < _it15.size():
			var moveid_11 = _it15[_i16]
			_i16 += 1
			counter[0] = self.addMove(moveid_11, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup"], role):
		var _f17 = func(moveid_12 = null):
			return JS.includes(PSRandomBattlesGen9babyTeamsMod.RECOVERY_MOVES, moveid_12)
		var recoveryMoves = JS.filter(movePool, _f17)
		if JS.truthy(recoveryMoves.size()):
			var moveid_13 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_13, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((role.contains("Setup")) or ((role == "Tera Blast user"))):
		var _f18 = func(moveid_14 = null):
			return ((JS.includes(PSRandomBattlesGen9babyTeamsMod.SETUP, moveid_14)) and (not (JS.includes(PSRandomBattlesGen9babyTeamsMod.SPEED_SETUP, moveid_14))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f18)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_15 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_15, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		else:
			var _f19 = func(moveid_16 = null):
				return JS.includes(PSRandomBattlesGen9babyTeamsMod.SETUP, moveid_16)
			var setupMoves = JS.filter(movePool, _f19)
			if JS.truthy(setupMoves.size()):
				var moveid_17 = self.sample(setupMoves)
				counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it20 = movePool
		var _i21 = 0
		while _i21 < _it20.size():
			var moveid_18 = _it20[_i21]
			_i21 += 1
			var move_6 = self.dex.moves.get_(moveid_18)
			if ((not (JS.includes(self.noStab, moveid_18))) and ((not (JS.getp(move_6, "category") == "Status")))):
				attackingMoves.append(moveid_18)
		if JS.truthy(attackingMoves.size()):
			var moveid_19 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_19, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((not (JS.includes(["Fast Support", "Bulky Support"], role))) or (JS.seq(JS.getp(species, "id"), "magnemite"))):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it22 = movePool
			var _i23 = 0
			while _i23 < _it22.size():
				var moveid_20 = _it22[_i23]
				_i23 += 1
				var move_7 = self.dex.moves.get_(moveid_20)
				var moveType_5 = self.getMoveType(move_7, species, abilities, teraType)
				if ((not (JS.includes(self.noStab, moveid_20))) and (((JS.truthy(JS.getp(move_7, "basePower"))) or (JS.truthy(JS.getp(move_7, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_5)):
						coverageMoves.append(moveid_20)
			if JS.truthy(coverageMoves.size()):
				var moveid_21 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_21, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			var _it24 = movePool
			var _i25 = 0
			while _i25 < _it24.size():
				var moveid_22 = _it24[_i25]
				_i25 += 1
				moves.add(moveid_22)
			break
		var moveid_23 = self.sample(movePool)
		counter[0] = self.addMove(moveid_23, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		var _it26 = PSRandomBattlesGen9babyTeamsMod.MOVE_PAIRS
		var _i27 = 0
		while _i27 < _it26.size():
			var pair = _it26[_i27]
			_i27 += 1
			if ((JS.seq(moveid_23, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			if ((JS.seq(moveid_23, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	return moves

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, isLead = null, isDoubles = null, teraType = null, role = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if ((JS.seq(JS.getp(species, "id"), "rowlet")) and (JS.truthy(JS.call_method(counter, "get", ["Grass"])))):
		return "Overgrow"
	if JS.seq(JS.getp(species, "id"), "riolu"):
		return ("Prankster" if moves.has("copycat") else "Inner Focus")
	if ((JS.seq(JS.getp(species, "id"), "pikipek")) and (JS.truthy(JS.call_method(counter, "get", ["skilllink"])))):
		return "Skill Link"
	if ((JS.seq(JS.getp(species, "id"), "psyduck")) and (JS.truthy(JS.getp(teamDetails, "rain")))):
		return "Swift Swim"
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
		return self.sample(JS.getp(species, "requiredItems"))
	if moves.has("focusenergy"):
		return "Scope Lens"
	if moves.has("thief"):
		return ""
	if ((moves.has("trick")) or (moves.has("switcheroo"))):
		return "Choice Scarf"
	if moves.has("acrobatics"):
		return ("Oran Berry" if (ability == "Unburden") else "")
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	if (((ability == "Guts")) and (moves.has("facade"))):
		return "Flame Orb"
	if (ability == "Quick Feet"):
		return "Toxic Orb"
	if ((JS.includes(["Harvest", "Ripen", "Unburden"], ability)) or (moves.has("bellydrum"))):
		return "Oran Berry"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null):
	if (((role == "Fast Attacker")) and (((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) or (((JS.seq(JS.call_method(counter, "get", ["Status"]), 1)) and (moves.has("destinybond"))))))):
		return "Choice Scarf"
	if JS.includes(["Setup Sweeper", "Wallbreaker"], role):
		return "Life Orb"
	return "Eviolite"

func getLevel(species = null, _unused1 = null):
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	return ((null if JS.nullish(JS.getp(self.randomSets, JS.getp(species, "id"))) else JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "level")) if JS.truthy((null if JS.nullish(JS.getp(self.randomSets, JS.getp(species, "id"))) else JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "level"))) else 10)

func getForme(species = null):
	if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
		return JS.getp(species, "battleOnly")
	if JS.truthy(JS.getp(species, "cosmeticFormes")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "cosmeticFormes")]))
	if JS.includes(["Poltchageist", "Sinistea"], JS.getp(species, "baseSpecies")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "otherFormes")]))
	return JS.getp(species, "name")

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
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var counter = self.queryMoves(moves, species, teraType, abilities)
	ability = self.getAbility(types, moves, abilities, counter, teamDetails, species, isLead, isDoubles, teraType, role)
	item = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role, isDoubles)
	if (item == null):
		item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, teraType, role)
	var level = self.getLevel(species)
	var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
	var targetHP = hp
	var minimumHP = JS.floor_((JS.div((JS.floor_(((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + 100)) * level), 100) + 10))
	if (item == "Life Orb"):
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
		if JS.seq(JS.getp(move, "id"), "shellsidearm"):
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
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "gender": JS.getp(species, "gender"), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "teraType": teraType, "role": role}

func randomBabyTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var seed_ = JS.call_method(self.prng, "getSeed", [])
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var pokemon = []
	var isMonotype = ((not (not (self.forceMonotype))) or (JS.call_method(ruleTable, "has", ["sametypeclause"])))
	var _f1 = func(name_ = null):
		return (not (name_ == "Stellar"))
	var typePool = JS.filter(self.dex.types.names(), _f1)
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var baseFormes = JSSet.new()
	var typeCount = PSMultiset.new()
	var typeComboCount = PSMultiset.new()
	var typeWeaknesses = PSMultiset.new()
	var typeDoubleWeaknesses = PSMultiset.new()
	var teamDetails = {}
	var pokemonList = JS.keys(self.randomSets)
	var _t2 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t2, 0)
	var baseSpeciesPool = JS.getp(_t2, 1)
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var species = self.dex.species.get_(self.sample(JS.getp(pokemonPool, baseSpecies)))
		if not (JS.getp(species, "exists")):
			continue
		if baseFormes.has(JS.getp(species, "baseSpecies")):
			continue
		if (((JS.getp(species, "baseSpecies") == "Zorua")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		var types = JS.getp(species, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species) > 0)) or ((((self.dex.getEffectiveness("Ice", species) > -2)) and (JS.includes(types, "Water"))))))
		var _t3 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t3 if JS.truthy(_t3) else 1)
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var skip = false
			var _it4 = types
			var _i5 = 0
			while _i5 < _it4.size():
				var typeName = _it4[_i5]
				_i5 += 1
				if (JS.call_method(typeCount, "get", [typeName]) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				continue
			var _it6 = self.dex.types.names()
			var _i7 = 0
			while _i7 < _it6.size():
				var typeName_2 = _it6[_i7]
				_i7 += 1
				if (self.dex.getEffectiveness(typeName_2, species) > 0):
					if (JS.call_method(typeWeaknesses, "get", [typeName_2]) >= (3 * limitFactor)):
						skip = true
						break
				if (self.dex.getEffectiveness(typeName_2, species) > 1):
					if (JS.call_method(typeDoubleWeaknesses, "get", [typeName_2]) >= limitFactor):
						skip = true
						break
			if skip:
				continue
			var _f8 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f8).size())))) and ((JS.call_method(typeWeaknesses, "get", ["Fire"]) >= (3 * limitFactor)))):
				continue
			if weakToFreezeDry:
				if (JS.call_method(typeWeaknesses, "get", ["Freeze-Dry"]) >= (4 * limitFactor)):
					continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.call_method(typeComboCount, "get", [typeCombo]) >= (3 * limitFactor)))):
			continue
		var set_ = self.randomSet(species, teamDetails, false, false)
		pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		baseFormes.add(JS.getp(species, "baseSpecies"))
		var _it9 = types
		var _i10 = 0
		while _i10 < _it9.size():
			var typeName_3 = _it9[_i10]
			_i10 += 1
			JS.call_method(typeCount, "add", [typeName_3])
		JS.call_method(typeComboCount, "add", [typeCombo])
		var _it11 = self.dex.types.names()
		var _i12 = 0
		while _i12 < _it11.size():
			var typeName_4 = _it11[_i12]
			_i12 += 1
			if (self.dex.getEffectiveness(typeName_4, species) > 0):
				JS.call_method(typeWeaknesses, "add", [typeName_4])
			if (self.dex.getEffectiveness(typeName_4, species) > 1):
				JS.call_method(typeDoubleWeaknesses, "add", [typeName_4])
		if ((JS.includes(["Dry Skin", "Fluffy"], JS.getp(set_, "ability"))) and (JS.seq(self.dex.getEffectiveness("Fire", species), 0))):
			JS.call_method(typeWeaknesses, "add", ["Fire"])
		if weakToFreezeDry:
			JS.call_method(typeWeaknesses, "add", ["Freeze-Dry"])
		if (((JS.getp(set_, "ability") == "Drizzle")) or (JS.includes(JS.getp(set_, "moves"), "raindance"))):
			JS.setp(teamDetails, "rain", 1)
		if (((JS.getp(set_, "ability") == "Drought")) or (JS.includes(JS.getp(set_, "moves"), "sunnyday"))):
			JS.setp(teamDetails, "sun", 1)
		if (JS.getp(set_, "ability") == "Sand Stream"):
			JS.setp(teamDetails, "sand", 1)
		if (((((JS.getp(set_, "ability") == "Snow Warning")) or (JS.includes(JS.getp(set_, "moves"), "snowscape")))) or (JS.includes(JS.getp(set_, "moves"), "chillyreception"))):
			JS.setp(teamDetails, "snow", 1)
		if JS.includes(JS.getp(set_, "moves"), "spikes"):
			JS.setp(teamDetails, "spikes", (((JS.getp(teamDetails, "spikes") if JS.truthy(JS.getp(teamDetails, "spikes")) else 0)) + 1))
		if JS.includes(JS.getp(set_, "moves"), "stealthrock"):
			JS.setp(teamDetails, "stealthRock", 1)
		if JS.includes(JS.getp(set_, "moves"), "stickyweb"):
			JS.setp(teamDetails, "stickyWeb", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "toxicspikes")) or ((JS.getp(set_, "ability") == "Toxic Debris"))):
			JS.setp(teamDetails, "toxicSpikes", 1)
		if JS.includes(JS.getp(set_, "moves"), "defog"):
			JS.setp(teamDetails, "defog", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "rapidspin")) or (JS.includes(JS.getp(set_, "moves"), "mortalspin"))):
			JS.setp(teamDetails, "rapidSpin", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "auroraveil")) or (((JS.includes(JS.getp(set_, "moves"), "reflect")) and (JS.includes(JS.getp(set_, "moves"), "lightscreen"))))):
			JS.setp(teamDetails, "screens", 1)
		if JS.seq(JS.getp(set_, "role"), "Tera Blast user"):
			JS.setp(teamDetails, "teraBlast", 1)
	if (((((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12)))) and (not (isMonotype))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

