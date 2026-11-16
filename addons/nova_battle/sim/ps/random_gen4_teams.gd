class_name PSRandomGen4Teams
extends PSRandomGen5Teams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen4/teams.ts (RandomGen4Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomGen4Teams = {"cachedStatusMoves": true, "moveEnforcementCheckers": true, "noStab": true, "priorityPokemon": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen4/sets.json")
	self.noStab = PSRandomBattlesGen4TeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesGen4TeamsMod.PRIORITY_POKEMON
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) and (JS.includes(movePool, "megahorn"))))
	var _t18 = _f1
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t19 = _f2
	var _f3 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Dragon"])))
	var _t20 = _f3
	var _f4 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Electric"])))
	var _t21 = _f4
	var _f5 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fighting"])))
	var _t22 = _f5
	var _f6 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Fire"])))
	var _t23 = _f6
	var _f7 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null, species = null):
		return ((not (JS.truthy(JS.call_method(counter_7, "get", ["Flying"])))) and ((not JS.seq(JS.getp(species, "id"), "aerodactyl"))))
	var _t24 = _f7
	var _f8 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Ghost"])))
	var _t25 = _f8
	var _f9 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_9, "get", ["Grass"])))) and ((((((JS.to_num(JS.getp(JS.getp(species_2, "baseStats"), "atk")) >= 100)) or (JS.includes(movePool_9, "leafstorm")))) or (JS.includes(movePool_9, "solarbeam"))))))
	var _t26 = _f9
	var _f10 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null):
		return (not JS.truthy(JS.call_method(counter_10, "get", ["Ground"])))
	var _t27 = _f10
	var _f11 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Ice"])))
	var _t28 = _f11
	var _f13 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null, species_3 = null):
		var _f12 = func(type = null):
			return types_12.has(type)
		return (((not (JS.truthy(JS.call_method(counter_12, "get", ["Poison"])))) and (JS.some(["Ghost", "Grass", "Ground"], _f12))))
	var _t29 = _f13
	var _f14 = func(movePool_13 = null, moves_13 = null, abilities_13 = null, types_13 = null, counter_13 = null):
		return (((not (JS.truthy(JS.call_method(counter_13, "get", ["Psychic"])))) and (((types_13.has("Fighting")) or (JS.includes(movePool_13, "calmmind"))))))
	var _t30 = _f14
	var _f15 = func(movePool_14 = null, moves_14 = null, abilities_14 = null, types_14 = null, counter_14 = null, species_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_14, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_4, "baseStats"), "atk")) >= 80))))
	var _t31 = _f15
	var _f16 = func(movePool_15 = null, moves_15 = null, abilities_15 = null, types_15 = null, counter_15 = null, species_5 = null):
		return (((not (JS.truthy(JS.call_method(counter_15, "get", ["Steel"])))) and (JS.seq(JS.getp(species_5, "id"), "metagross"))))
	var _t32 = _f16
	var _f17 = func(movePool_16 = null, moves_16 = null, abilities_16 = null, types_16 = null, counter_16 = null):
		return (not JS.truthy(JS.call_method(counter_16, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Bug": _t18, "Dark": _t19, "Dragon": _t20, "Electric": _t21, "Fighting": _t22, "Fire": _t23, "Flying": _t24, "Ghost": _t25, "Grass": _t26, "Ground": _t27, "Ice": _t28, "Poison": _t29, "Psychic": _t30, "Rock": _t31, "Steel": _t32, "Water": _f17}
	var _f33 = func(move = null):
		return (JS.getp(move, "category") == "Status")
	var _f34 = func(move_2 = null):
		return JS.getp(move_2, "id")
	self.cachedStatusMoves = JS.map(JS.filter(self.dex.moves.all(), _f33), _f34)

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, _unused1 = null):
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
		var _it5 = PSRandomBattlesGen4TeamsMod.MOVE_PAIRS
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
		var _it7 = PSRandomBattlesGen4TeamsMod.MOVE_PAIRS
		var _i8 = 0
		while _i8 < _it7.size():
			var pair_2 = _it7[_i8]
			_i8 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	if ((JS.truthy(JS.getp(teamDetails, "screens"))) and ((movePool.size() >= (self.maxMoveCount + 2)))):
		if JS.includes(movePool, "reflect"):
			self.fastPop(movePool, JS.index_of(movePool, "reflect"))
		if JS.includes(movePool, "lightscreen"):
			self.fastPop(movePool, JS.index_of(movePool, "lightscreen"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	if JS.truthy(JS.getp(teamDetails, "rapidSpin")):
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
		if JS.includes(movePool, "aromatherapy"):
			self.fastPop(movePool, JS.index_of(movePool, "aromatherapy"))
		if JS.includes(movePool, "healbell"):
			self.fastPop(movePool, JS.index_of(movePool, "healbell"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	var badWithSetup = ["pursuit", "toxic"]
	var statusMoves = self.cachedStatusMoves
	var incompatiblePairs = [[statusMoves, ["healingwish", "switcheroo", "trick"]], [PSRandomBattlesGen4TeamsMod.SETUP, "uturn"], [PSRandomBattlesGen4TeamsMod.SETUP, PSRandomBattlesGen4TeamsMod.HAZARDS], [PSRandomBattlesGen4TeamsMod.SETUP, badWithSetup], [PSRandomBattlesGen4TeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen4TeamsMod.PHYSICAL_SETUP], [["fakeout", "uturn"], ["switcheroo", "trick"]], ["substitute", "uturn"], ["rest", "substitute"], ["explosion", ["destinybond", "painsplit", "rest", "trick"]], ["surf", "hydropump"], [["bodyslam", "return"], ["bodyslam", "doubleedge"]], [["energyball", "leafstorm"], ["leafblade", "leafstorm", "powerwhip"]], ["lavaplume", ["fireblast", "overheat"]], ["closecombat", "drainpunch"], ["discharge", "thunderbolt"], ["gunkshot", "poisonjab"], ["payback", "pursuit"], ["protect", "swordsdance"], ["flamethrower", "overheat"], ["encore", "roar"], ["explosion", "whirlwind"], ["switcheroo", "suckerpunch"], ["bodyslam", "healingwish"], ["agility", "vacuumwave"]]
	var _it9 = incompatiblePairs
	var _i10 = 0
	while _i10 < _it9.size():
		var pair_3 = _it9[_i10]
		_i10 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	var statusInflictingMoves = ["hypnosis", "stunspore", "thunderwave", "toxic", "willowisp", "yawn"]
	if (not (role == "Staller")):
		self.incompatibleMoves(moves, movePool, statusInflictingMoves, statusInflictingMoves)

func randomMoveset(types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, preferredType = null, role = null, _unused1 = null):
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
	if ((JS.includes(movePool, "facade")) and (JS.includes(abilities, "Guts"))):
		counter[0] = self.addMove("facade", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it2 = ["seismictoss", "spore", "volttackle"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(["Bulky Support"], role)) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(["Bulky Attacker", "Bulky Setup"], role)) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it4 = movePool
		var _i5 = 0
		while _i5 < _it4.size():
			var moveid_3 = _it4[_i5]
			_i5 += 1
			var move_2 = self.dex.moves.get_(moveid_3)
			var moveType = self.getMoveType(move_2, species, abilities, preferredType)
			if ((((types.has(moveType)) and ((JS.to_num(JS.getp(move_2, "priority")) > 0)))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_3)
		if JS.truthy(priorityMoves.size()):
			var moveid_4 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_4, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it6 = JS.iter(types)
	var _i7 = 0
	while _i7 < _it6.size():
		var type = _it6[_i7]
		_i7 += 1
		var stabMoves = []
		var _it8 = movePool
		var _i9 = 0
		while _i9 < _it8.size():
			var moveid_5 = _it8[_i9]
			_i9 += 1
			var move_3 = self.dex.moves.get_(moveid_5)
			var moveType_2 = self.getMoveType(move_3, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_5))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_5)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_6 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(JS.call_method(counter[0], "get", [preferredType]))):
		var stabMoves_2 = []
		var _it10 = movePool
		var _i11 = 0
		while _i11 < _it10.size():
			var moveid_7 = _it10[_i11]
			_i11 += 1
			var move_4 = self.dex.moves.get_(moveid_7)
			var moveType_3 = self.getMoveType(move_4, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_7))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(preferredType, moveType_3))):
				stabMoves_2.append(moveid_7)
		if JS.truthy(stabMoves_2.size()):
			var moveid_8 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_8, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it12 = movePool
		var _i13 = 0
		while _i13 < _it12.size():
			var moveid_9 = _it12[_i13]
			_i13 += 1
			var move_5 = self.dex.moves.get_(moveid_9)
			var moveType_4 = self.getMoveType(move_5, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_9))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_9)
		if JS.truthy(stabMoves_3.size()):
			var moveid_10 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_10, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _f14 = func(moveid_11 = null):
		return JS.includes(["spikes", "toxicspikes"], moveid_11)
	var hazardMoves = JS.filter(movePool, _f14)
	if JS.truthy(hazardMoves.size()):
		if ((JS.truthy(JS.getp(teamDetails, "spikes"))) and (JS.includes(hazardMoves, "toxicspikes"))):
			counter[0] = self.addMove("toxicspikes", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		else:
			var moveid_12 = self.sample(hazardMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup", "Staller"], role):
		var _f15 = func(moveid_13 = null):
			return JS.includes(PSRandomBattlesGen4TeamsMod.RECOVERY_MOVES, moveid_13)
		var recoveryMoves = JS.filter(movePool, _f15)
		if JS.truthy(recoveryMoves.size()):
			var moveid_14 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Staller"):
		var enforcedMoves = ["protect", "toxic", "wish"]
		var _it16 = enforcedMoves
		var _i17 = 0
		while _i17 < _it16.size():
			var move_6 = _it16[_i17]
			_i17 += 1
			if JS.includes(movePool, move_6):
				counter[0] = self.addMove(move_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if role.contains("Setup"):
		var _f18 = func(moveid_15 = null):
			return JS.includes(PSRandomBattlesGen4TeamsMod.SETUP, moveid_15)
		var setupMoves = JS.filter(movePool, _f18)
		if JS.truthy(setupMoves.size()):
			var moveid_16 = self.sample(setupMoves)
			counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it19 = movePool
		var _i20 = 0
		while _i20 < _it19.size():
			var moveid_17 = _it19[_i20]
			_i20 += 1
			var move_7 = self.dex.moves.get_(moveid_17)
			if ((not (JS.includes(self.noStab, moveid_17))) and ((not (JS.getp(move_7, "category") == "Status")))):
				attackingMoves.append(moveid_17)
		if JS.truthy(attackingMoves.size()):
			var moveid_18 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_18, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Fast Attacker", "Setup Sweeper", "Bulky Attacker", "Wallbreaker"], role):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it21 = movePool
			var _i22 = 0
			while _i22 < _it21.size():
				var moveid_19 = _it21[_i22]
				_i22 += 1
				var move_8 = self.dex.moves.get_(moveid_19)
				var moveType_5 = self.getMoveType(move_8, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_19))) and (((JS.truthy(JS.getp(move_8, "basePower"))) or (JS.truthy(JS.getp(move_8, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_5)):
						coverageMoves.append(moveid_19)
			if JS.truthy(coverageMoves.size()):
				var moveid_20 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_20, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_21 = self.sample(movePool)
		counter[0] = self.addMove(moveid_21, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var _it23 = PSRandomBattlesGen4TeamsMod.MOVE_PAIRS
		var _i24 = 0
		while _i24 < _it23.size():
			var pair = _it23[_i24]
			_i24 += 1
			if ((JS.seq(moveid_21, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
			if ((JS.seq(moveid_21, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Chlorophyll") or JS.seq(_sw1, "Leaf Guard"):
		return (not JS.truthy(JS.getp(teamDetails, "sun")))
	elif JS.seq(_sw1, "Swift Swim"):
		return (not JS.truthy(JS.getp(teamDetails, "rain")))
	elif JS.seq(_sw1, "Rock Head"):
		return (not JS.truthy(JS.call_method(counter, "get", ["recoil"])))
	elif JS.seq(_sw1, "Skill Link"):
		return (not JS.truthy(JS.call_method(counter, "get", ["skilllink"])))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null, _unused4 = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if JS.seq(JS.getp(species, "id"), "dewgong"):
		return ("Hydration" if moves.has("raindance") else "Thick Fat")
	if ((JS.seq(JS.getp(species, "id"), "cloyster")) and (JS.truthy(JS.call_method(counter, "get", ["skilllink"])))):
		return "Skill Link"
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
			return JS.includes(["Chlorophyll", "Leaf Guard", "Swift Swim"], a)
		var weatherAbilities = JS.filter(abilities, _f3)
		if JS.truthy(weatherAbilities.size()):
			return self.sample(weatherAbilities)
	return self.sample(abilities)

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, _unused1 = null):
	if JS.truthy(JS.getp(species, "requiredItems")):
		return self.sample(JS.getp(species, "requiredItems"))
	if ((JS.seq(JS.getp(species, "id"), "latias")) or (JS.seq(JS.getp(species, "id"), "latios"))):
		return "Soul Dew"
	if JS.seq(JS.getp(species, "id"), "marowak"):
		return "Thick Club"
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if ((JS.seq(JS.getp(species, "id"), "shedinja")) or (JS.seq(JS.getp(species, "id"), "smeargle"))):
		return "Focus Sash"
	if ((JS.seq(JS.getp(species, "id"), "delibird")) and (moves.has("counter"))):
		return "Focus Sash"
	if JS.seq(JS.getp(species, "id"), "wobbuffet"):
		return "Custap Berry"
	if JS.seq(JS.getp(species, "id"), "ditto"):
		return self.sample(["Choice Scarf", "Quick Powder", "Sitrus Berry"])
	if ((JS.seq(JS.getp(species, "id"), "rampardos")) and ((role == "Fast Attacker"))):
		return "Choice Scarf"
	if JS.seq(JS.getp(species, "id"), "honchkrow"):
		return "Life Orb"
	if JS.seq(JS.getp(species, "id"), "shuckle"):
		return "Leftovers"
	if (((ability == "Poison Heal")) or (moves.has("facade"))):
		return "Toxic Orb"
	if (((ability == "Speed Boost")) and (JS.seq(JS.getp(species, "id"), "yanmega"))):
		return "Life Orb"
	var _f1 = func(m = null):
		return moves.has(m)
	if JS.some(["healingwish", "switcheroo", "trick"], _f1):
		if (((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (role == "Wallbreaker"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if moves.has("bellydrum"):
		return "Sitrus Berry"
	if moves.has("waterspout"):
		return "Choice Scarf"
	if (ability == "Magic Guard"):
		return "Life Orb"
	if ((moves.has("lightscreen")) and (moves.has("reflect"))):
		return "Light Clay"
	if ((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and (not (JS.includes(["Natural Cure", "Shed Skin"], ability)))):
		return ("Damp Rock" if ((moves.has("raindance")) and ((ability == "Hydration"))) else "Chesto Berry")
	if (ability == "Unburden"):
		return "Sitrus Berry"
	if (role == "Staller"):
		return "Leftovers"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	var defensiveStatTotal = ((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))
	var scarfReqs = ((((((((((not (role == "Wallbreaker"))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) and (not (moves.has("pursuit")))))
	if ((((((moves.has("pursuit")) and (moves.has("suckerpunch")))) and (JS.truthy(JS.call_method(counter, "get", ["Dark"]))))) and (((not (JS.includes(self.priorityPokemon, JS.getp(species, "id")))) or ((JS.call_method(counter, "get", ["Dark"]) >= 2))))):
		return "Black Glasses"
	if JS.seq(JS.call_method(counter, "get", ["Special"]), 4):
		return ("Choice Scarf" if ((((scarfReqs) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) >= 90)))) and (self.randomChance(1, 2))) else "Choice Specs")
	if ((((JS.seq(JS.call_method(counter, "get", ["Special"]), 3)) and ((role == "Fast Attacker")))) and (((moves.has("explosion")) or (moves.has("selfdestruct"))))):
		return "Choice Scarf"
	if ((JS.seq(JS.call_method(counter, "get", ["Special"]), 3)) and (moves.has("uturn"))):
		return "Choice Specs"
	var _f1 = func(m = null):
		return (not moves.has(m))
	if ((((JS.seq(JS.call_method(counter, "get", ["Physical"]), 4)) and ((not JS.seq(JS.getp(species, "id"), "jirachi"))))) and (JS.every(["fakeout", "rapidspin"], _f1))):
		return ("Choice Scarf" if ((((scarfReqs) and ((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)) or ((ability == "Pure Power")))) or ((ability == "Huge Power")))))) and (self.randomChance(1, 2))) else "Choice Band")
	if ((((types.has("Normal")) and (moves.has("fakeout")))) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Normal"])))))):
		return "Silk Scarf"
	if JS.seq(JS.getp(species, "id"), "palkia"):
		return "Lustrous Orb"
	if JS.seq(JS.getp(species, "id"), "farfetchd"):
		return "Stick"
	if ((((moves.has("outrage")) and (JS.truthy(JS.call_method(counter, "get", ["setup"]))))) and (not (moves.has("sleeptalk")))):
		return "Lum Berry"
	var _f2 = func(m_2 = null):
		return moves.has(m_2)
	if JS.some(["protect", "substitute"], _f2):
		return "Leftovers"
	if (((((((((((role == "Fast Support")) and (isLead))) and ((defensiveStatTotal < 255)))) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (((JS.truthy(JS.call_method(counter, "get", ["hazards"]))) or (JS.truthy(JS.call_method(counter, "get", ["setup"]))))))) and (((not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))) or ((ability == "Rock Head"))))):
		return "Focus Sash"
	if (role == "Fast Support"):
		var _f3 = func(m_3 = null):
			return (not moves.has(m_3))
		return ("Life Orb" if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) >= 3)) and (JS.every(["rapidspin", "uturn"], _f3))) else "Leftovers")
	var _f4 = func(moveid = null):
		return JS.includes(["Dragon", "Normal", "Poison"], JS.getp(self.dex.moves.get_(moveid), "type"))
	var noExpertBeltMoves = JS.filter(self.noStab, _f4)
	var _f5 = func(m_4 = null):
		return (not moves.has(m_4))
	var expertBeltReqs = (((((((not (JS.truthy(JS.call_method(counter, "get", ["Dragon"])))) and (not (JS.truthy(JS.call_method(counter, "get", ["Normal"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["Poison"])))))) and (JS.every(noExpertBeltMoves, _f5))))
	if ((((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) and (expertBeltReqs))) and ((role == "Fast Attacker"))):
		return "Expert Belt"
	var _f6 = func(m_5 = null):
		return JS.seq(role, m_5)
	if ((JS.some(["Fast Attacker", "Setup Sweeper", "Wallbreaker"], _f6)) and (not (moves.has("rapidspin")))):
		return "Life Orb"
	return "Leftovers"

func randomSet(species = null, teamDetails = null, isLead = null, _unused1 = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	species = self.dex.species.get_(species)
	var forme = self.getForme(species)
	var sets = JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets")
	var possibleSets = []
	var _it1 = sets
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		possibleSets.append(set_)
	var set__2 = self.sampleIfArray(possibleSets)
	var role = JS.getp(set__2, "role")
	var movePool = JS.array_from(JS.getp(set__2, "movepool"))
	var preferredTypes = JS.getp(set__2, "preferredTypes")
	var _t3 = self.sampleIfArray(preferredTypes)
	var preferredType = (_t3 if (_t3) else "")
	var ability = ""
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	ability = self.getAbility(JSSet.new(types), moves, abilities, counter, teamDetails, species)
	item = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (item == null):
		item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (((item == "Leftovers")) and (types.has("Poison"))):
		item = "Black Sludge"
	var level = self.getLevel(species)
	var hasHiddenPower = false
	var _it4 = JS.iter(moves)
	var _i5 = 0
	while _i5 < _it4.size():
		var move = _it4[_i5]
		_i5 += 1
		if move.begins_with("hiddenpower"):
			hasHiddenPower = true
	if hasHiddenPower:
		var hpType = null
		var _it6 = JS.iter(moves)
		var _i7 = 0
		while _i7 < _it6.size():
			var move_2 = _it6[_i7]
			_i7 += 1
			if move_2.begins_with("hiddenpower"):
				hpType = JS.substr(move_2, 11)
		if not (hpType):
			JS.throw_error(JS.error("hasHiddenPower is true, but no Hidden Power move was found.", "Error"))
			return null
		var HPivs = JS.getp(self.dex.types.get_(hpType), "HPivs")
		var iv = null
		for _k8 in JS.keys(HPivs):
			iv = _k8
			JS.setp(ivs, iv, JS.getp(HPivs, iv))
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((moves.has("substitute")) and ((item == "Sitrus Berry"))):
			if JS.seq(JS.mod(hp, 4), 0):
				break
		elif ((moves.has("bellydrum")) and ((item == "Sitrus Berry"))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		else:
			break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	if ((((not (JS.truthy(JS.call_method(counter, "get", ["Physical"])))) and (not (moves.has("transform"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", ((((JS.getp(ivs, "atk") if JS.truthy(JS.getp(ivs, "atk")) else 31)) - 28) if hasHiddenPower else 0))
	var _f9 = func(m = null):
		return moves.has(m)
	if JS.some(["gyroball", "metalburst", "trickroom"], _f9):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", ((((JS.getp(ivs, "spe") if JS.truthy(JS.getp(ivs, "spe")) else 31)) - 28) if hasHiddenPower else 0))
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": JS.getp(species, "gender"), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "role": role}

func getPokemonCompatibility(species = null, pokemon = null, _unused1 = null):
	var incompatibilityList = [[["parasect", "toxicroak"], "groudon"], ["shedinja", ["tyranitar", "hippowdon", "abomasnow"]]]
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

