class_name PSRandomGen8Teams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen8/teams.ts (RandomGen8Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var randomCAP1v1Sets = null
var randomOldGenFactorySets = null
const _CTOR_FIELDS_PSRandomGen8Teams = {"cachedStatusMoves": true, "moveEnforcementCheckers": true, "noStab": true, "priorityPokemon": true, "randomBSSFactorySets": true, "randomCAP1v1Sets": true, "randomOldGenFactorySets": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen8/sets.json")
	self.randomCAP1v1Sets = JS.require("data/random-battles/gen8/cap-1v1-sets.json")
	self.randomOldGenFactorySets = JS.require("data/random-battles/gen8/factory-sets.json")
	self.randomBSSFactorySets = JS.require("data/random-battles/gen8/bss-factory-sets.json")
	self.noStab = PSRandomBattlesGen8TeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesGen8TeamsMod.PRIORITY_POKEMON
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		return (((JS.includes(movePool, "megahorn")) or (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) and (((types.has("Electric")) or (types.has("Psychic"))))))))
	var _t20 = _f1
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t21 = _f2
	var _f3 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Dragon"])))
	var _t22 = _f3
	var _f4 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Electric"])))
	var _t23 = _f4
	var _f5 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fairy"])))
	var _t24 = _f5
	var _f6 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Fighting"])))
	var _t25 = _f6
	var _f7 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Fire"])))
	var _t26 = _f7
	var _f8 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null, species = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Flying"])))
	var _t27 = _f8
	var _f9 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return (not JS.truthy(JS.call_method(counter_9, "get", ["Ghost"])))
	var _t28 = _f9
	var _f10 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_10, "get", ["Grass"])))) and ((((((JS.to_num(JS.getp(JS.getp(species_2, "baseStats"), "atk")) >= 100)) or (JS.includes(movePool_10, "leafstorm")))) or (types_10.has("Ghost"))))))
	var _t29 = _f10
	var _f11 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Ground"])))
	var _t30 = _f11
	var _f12 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null):
		return (not JS.truthy(JS.call_method(counter_12, "get", ["Ice"])))
	var _t31 = _f12
	var _f13 = func(movePool_13 = null, moves_13 = null, abilities_13 = null, types_13 = null, counter_13 = null):
		return (((JS.includes(movePool_13, "hypervoice")) or (((not (JS.truthy(JS.call_method(counter_13, "get", ["Normal"])))) and (types_13.has("Ground"))))))
	var _t32 = _f13
	var _f14 = func(movePool_14 = null, moves_14 = null, abilities_14 = null, types_14 = null, counter_14 = null):
		return (not JS.truthy(JS.call_method(counter_14, "get", ["Poison"])))
	var _t33 = _f14
	var _f16 = func(movePool_15 = null, moves_15 = null, abilities_15 = null, types_15 = null, counter_15 = null):
		var _f15 = func(t = null):
			return types_15.has(t)
		return (((not (JS.truthy(JS.call_method(counter_15, "get", ["Psychic"])))) and (((JS.includes(movePool_15, "calmmind")) or (JS.some(["Bug", "Electric", "Fairy", "Fighting", "Flying", "Poison"], _f15))))))
	var _t34 = _f16
	var _f17 = func(movePool_16 = null, moves_16 = null, abilities_16 = null, types_16 = null, counter_16 = null, species_3 = null):
		return (((not (JS.truthy(JS.call_method(counter_16, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_3, "baseStats"), "atk")) >= 80))))
	var _t35 = _f17
	var _f18 = func(movePool_17 = null, moves_17 = null, abilities_17 = null, types_17 = null, counter_17 = null, species_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_17, "get", ["Steel"])))) and ((JS.to_num(JS.getp(JS.getp(species_4, "baseStats"), "atk")) >= 100))))
	var _t36 = _f18
	var _f19 = func(movePool_18 = null, moves_18 = null, abilities_18 = null, types_18 = null, counter_18 = null):
		return (not JS.truthy(JS.call_method(counter_18, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Bug": _t20, "Dark": _t21, "Dragon": _t22, "Electric": _t23, "Fairy": _t24, "Fighting": _t25, "Fire": _t26, "Flying": _t27, "Ghost": _t28, "Grass": _t29, "Ground": _t30, "Ice": _t31, "Normal": _t32, "Poison": _t33, "Psychic": _t34, "Rock": _t35, "Steel": _t36, "Water": _f19}
	var _f37 = func(move = null):
		return (((JS.getp(move, "category") == "Status")) and ((not JS.seq(JS.getp(move, "id"), "naturepower"))))
	var _f38 = func(move_2 = null):
		return JS.getp(move_2, "id")
	self.cachedStatusMoves = JS.map(JS.filter(self.dex.moves.all(), _f37), _f38)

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
		var _it5 = PSRandomBattlesGen8TeamsMod.MOVE_PAIRS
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
		var _it7 = PSRandomBattlesGen8TeamsMod.MOVE_PAIRS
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
		if JS.includes(movePool, "aromatherapy"):
			self.fastPop(movePool, JS.index_of(movePool, "aromatherapy"))
		if JS.includes(movePool, "healbell"):
			self.fastPop(movePool, JS.index_of(movePool, "healbell"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	var statusMoves = self.cachedStatusMoves
	var statusInflictingMoves = ["nuzzle", "thunderwave", "toxic", "willowisp", "yawn"]
	var incompatiblePairs = [[statusMoves, ["healingwish", "switcheroo", "trick"]], [PSRandomBattlesGen8TeamsMod.PIVOT_MOVES, PSRandomBattlesGen8TeamsMod.PIVOT_MOVES], [PSRandomBattlesGen8TeamsMod.SETUP, PSRandomBattlesGen8TeamsMod.PIVOT_MOVES], [PSRandomBattlesGen8TeamsMod.SETUP, PSRandomBattlesGen8TeamsMod.HAZARDS], [PSRandomBattlesGen8TeamsMod.SETUP, ["defog", "haze", "toxic"]], [PSRandomBattlesGen8TeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen8TeamsMod.PHYSICAL_SETUP], [PSRandomBattlesGen8TeamsMod.SPEED_SETUP, "quickattack"], ["curse", ["irondefense", "rapidspin"]], ["defog", PSRandomBattlesGen8TeamsMod.HAZARDS], ["uturn", "trick"], ["substitute", PSRandomBattlesGen8TeamsMod.PIVOT_MOVES], ["psychic", "psyshock"], [["scald", "surf"], ["hydropump", "originpulse"]], [["flamethrower", "lavaplume"], ["fireblast", "magmastorm", "overheat"]], ["hornleech", "woodhammer"], ["gigadrain", "leafstorm"], ["airslash", "hurricane"], ["thunderbolt", "discharge"], ["dracometeor", "dragonpulse"], ["dragonclaw", "outrage"], ["taunt", "encore"], [statusInflictingMoves, "toxicspikes"], ["bodyslam", "healingwish"], ["glare", "suckerpunch"], ["stompingtantrum", "throatchop"]]
	var _it9 = incompatiblePairs
	var _i10 = 0
	while _i10 < _it9.size():
		var pair_3 = _it9[_i10]
		_i10 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	if ((not (types.has("Dark"))) and ((not (preferredType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", "suckerpunch")
	if (not (role == "Staller")):
		self.incompatibleMoves(moves, movePool, statusInflictingMoves, statusInflictingMoves)
	if JS.seq(JS.getp(species, "id"), "corsolagalar"):
		self.incompatibleMoves(moves, movePool, "haze", "stealthrock")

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
	var _it2 = ["auroraveil", "blizzard", "nightshade", "seismictoss", "spore", "stickyweb"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.seq(types.size, 1)) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(movePool, "acidarmor")) or (JS.includes(movePool, "irondefense"))):
		if JS.includes(movePool, "bodypress"):
			counter[0] = self.addMove("bodypress", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(["Bulky Attacker", "Wallbreaker"], role)) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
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
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup", "Staller"], role):
		var _f14 = func(moveid_11 = null):
			return JS.includes(PSRandomBattlesGen8TeamsMod.RECOVERY_MOVES, moveid_11)
		var recoveryMoves = JS.filter(movePool, _f14)
		if JS.truthy(recoveryMoves.size()):
			var moveid_12 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Staller"):
		var enforcedMoves = ([] + JS.iter(PSRandomBattlesGen8TeamsMod.PROTECT_MOVES) + ["toxic"])
		var _it15 = enforcedMoves
		var _i16 = 0
		while _i16 < _it15.size():
			var move_6 = _it15[_i16]
			_i16 += 1
			if JS.includes(movePool, move_6):
				counter[0] = self.addMove(move_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "AV Pivot"):
		var _f17 = func(moveid_13 = null):
			return JS.includes(["uturn", "voltswitch"], moveid_13)
		var pivotMoves = JS.filter(movePool, _f17)
		if JS.truthy(pivotMoves.size()):
			var moveid_14 = self.sample(pivotMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((role.contains("Setup")) or ((role == "Dynamax User"))):
		var _f18 = func(moveid_15 = null):
			return ((JS.includes(PSRandomBattlesGen8TeamsMod.SETUP, moveid_15)) and (not (JS.includes(PSRandomBattlesGen8TeamsMod.SPEED_SETUP, moveid_15))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f18)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_16 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		else:
			var _f19 = func(moveid_17 = null):
				return JS.includes(PSRandomBattlesGen8TeamsMod.SETUP, moveid_17)
			var setupMoves = JS.filter(movePool, _f19)
			if JS.truthy(setupMoves.size()):
				var moveid_18 = self.sample(setupMoves)
				counter[0] = self.addMove(moveid_18, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Dynamax User"):
		if not (JS.truthy(JS.call_method(counter[0], "get", ["Fighting"]))):
			var fightingMoves = []
			var _it20 = movePool
			var _i21 = 0
			while _i21 < _it20.size():
				var moveid_19 = _it20[_i21]
				_i21 += 1
				var move_7 = self.dex.moves.get_(moveid_19)
				var moveType_5 = self.getMoveType(move_7, species, abilities, preferredType)
				if ((((not (JS.includes(self.noStab, moveid_19))) and (((JS.truthy(JS.getp(move_7, "basePower"))) or (JS.truthy(JS.getp(move_7, "basePowerCallback"))))))) and ((moveType_5 == "Fighting"))):
					fightingMoves.append(moveid_19)
			if JS.truthy(fightingMoves.size()):
				var moveid_20 = self.sample(fightingMoves)
				counter[0] = self.addMove(moveid_20, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		if not (JS.truthy(JS.call_method(counter[0], "get", ["Flying"]))):
			var flyingMoves = []
			var _it22 = movePool
			var _i23 = 0
			while _i23 < _it22.size():
				var moveid_21 = _it22[_i23]
				_i23 += 1
				var move_8 = self.dex.moves.get_(moveid_21)
				var moveType_6 = self.getMoveType(move_8, species, abilities, preferredType)
				if ((((not (JS.includes(self.noStab, moveid_21))) and (((JS.truthy(JS.getp(move_8, "basePower"))) or (JS.truthy(JS.getp(move_8, "basePowerCallback"))))))) and ((moveType_6 == "Flying"))):
					flyingMoves.append(moveid_21)
			if JS.truthy(flyingMoves.size()):
				var moveid_22 = self.sample(flyingMoves)
				counter[0] = self.addMove(moveid_22, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it24 = movePool
		var _i25 = 0
		while _i25 < _it24.size():
			var moveid_23 = _it24[_i25]
			_i25 += 1
			var move_9 = self.dex.moves.get_(moveid_23)
			if ((not (JS.includes(self.noStab, moveid_23))) and ((not (JS.getp(move_9, "category") == "Status")))):
				attackingMoves.append(moveid_23)
		if JS.truthy(attackingMoves.size()):
			var moveid_24 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_24, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Fast Attacker", "Setup Sweeper", "Bulky Attacker", "Wallbreaker", "Dynamax User"], role):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it26 = movePool
			var _i27 = 0
			while _i27 < _it26.size():
				var moveid_25 = _it26[_i27]
				_i27 += 1
				var move_10 = self.dex.moves.get_(moveid_25)
				var moveType_7 = self.getMoveType(move_10, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_25))) and (((JS.truthy(JS.getp(move_10, "basePower"))) or (JS.truthy(JS.getp(move_10, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_7)):
						coverageMoves.append(moveid_25)
			if JS.truthy(coverageMoves.size()):
				var moveid_26 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_26, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_27 = self.sample(movePool)
		counter[0] = self.addMove(moveid_27, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var _it28 = PSRandomBattlesGen8TeamsMod.MOVE_PAIRS
		var _i29 = 0
		while _i29 < _it28.size():
			var pair = _it28[_i29]
			_i29 += 1
			if ((JS.seq(moveid_27, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
			if ((JS.seq(moveid_27, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Prankster"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Status"])))
	elif JS.seq(_sw1, "Rock Head"):
		return (not JS.truthy(JS.call_method(counter, "get", ["recoil"])))
	elif JS.seq(_sw1, "Swarm"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Bug"])))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null, _unused4 = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if (JS.getp(species, "baseSpecies") == "Venusaur"):
		return ("Overgrow" if JS.truthy(JS.call_method(counter, "get", ["Grass"])) else "Chlorophyll")
	if ((JS.includes(["tornadus", "thundurus"], JS.getp(species, "id"))) and (((JS.truthy(JS.call_method(counter, "get", ["Status"]))) or (not (JS.truthy(JS.call_method(counter, "get", ["Physical"]))))))):
		return "Prankster"
	if ((JS.seq(JS.getp(species, "id"), "marowak")) and (JS.truthy(JS.call_method(counter, "get", ["recoil"])))):
		return "Rock Head"
	if ((JS.seq(JS.getp(species, "id"), "clefable")) and (moves.has("teleport"))):
		return "Magic Guard"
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
	return self.sample(abilities)

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, _unused1 = null):
	if JS.truthy(JS.getp(species, "requiredItems")):
		return self.sample(JS.getp(species, "requiredItems"))
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if JS.seq(JS.getp(species, "id"), "pheromosa"):
		return "Life Orb"
	if (role == "AV Pivot"):
		return "Assault Vest"
	if JS.seq(JS.getp(species, "id"), "regieleki"):
		return "Magnet"
	if JS.includes(["farfetchd", "sirfetchd"], JS.getp(species, "id")):
		return "Leek"
	if (JS.getp(species, "baseSpecies") == "Marowak"):
		return "Thick Club"
	if ((JS.seq(JS.getp(species, "id"), "unfezant")) or (moves.has("focusenergy"))):
		return "Scope Lens"
	if JS.seq(JS.getp(species, "id"), "wobbuffet"):
		return "Custap Berry"
	if (((ability == "Harvest")) or ((ability == "Cheek Pouch"))):
		return "Sitrus Berry"
	if ((JS.seq(JS.getp(species, "id"), "ditto")) or (((JS.seq(JS.getp(species, "id"), "magnezone")) and ((role == "Fast Attacker"))))):
		return "Choice Scarf"
	if JS.seq(JS.getp(species, "id"), "froslass"):
		return "Wide Lens"
	if (ability == "Speed Boost"):
		return "Life Orb"
	if ((((types.has("Normal")) and (JS.truthy(JS.call_method(counter, "get", ["Normal"]))))) and (moves.has("fakeout"))):
		return "Silk Scarf"
	if ((moves.has("clangoroussoul")) or (((JS.seq(JS.getp(species, "id"), "toxtricity")) and (moves.has("shiftgear"))))):
		return "Throat Spray"
	if ((JS.seq(JS.getp(species, "id"), "palkia")) and (JS.truthy(JS.call_method(counter, "get", ["Status"])))):
		return "Lustrous Orb"
	if ((JS.seq(JS.getp(species, "id"), "xurkitree")) and (moves.has("hypnosis"))):
		return "Blunder Policy"
	var _f1 = func(m = null):
		return moves.has(m)
	if JS.some(["healingwish", "switcheroo", "trick"], _f1):
		if (((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (role == "Wallbreaker"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if JS.includes(["latias", "latios"], JS.getp(species, "id")):
		return "Soul Dew"
	if moves.has("bellydrum"):
		if (ability == "Gluttony"):
			return (self.sample(["Aguav", "Figy", "Iapapa", "Mago", "Wiki"]) + " Berry")
		elif moves.has("substitute"):
			return "Salac Berry"
		else:
			return "Sitrus Berry"
	if ((moves.has("dragonenergy")) or (moves.has("waterspout"))):
		return "Choice Scarf"
	if ((moves.has("boltbeak")) or (moves.has("fishiousrend"))):
		return ("Choice Scarf" if (role == "Fast Attacker") else "Choice Band")
	if ((moves.has("geomancy")) or (moves.has("meteorbeam"))):
		return "Power Herb"
	if moves.has("shellsmash"):
		return ("Heavy-Duty Boots" if (ability == "Sturdy") else "White Herb")
	if (((ability == "Guts")) and (moves.has("facade"))):
		return ("Toxic Orb" if types.has("Fire") else "Flame Orb")
	if (ability == "Magic Guard"):
		return ("Focus Sash" if moves.has("counter") else "Life Orb")
	if (((ability == "Sheer Force")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))):
		return "Life Orb"
	if (ability == "Unburden"):
		return ("White Herb" if moves.has("closecombat") else "Sitrus Berry")
	if moves.has("acrobatics"):
		return ""
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	if (((self.dex.getEffectiveness("Rock", species) >= 2)) or ((ability == "Multiscale"))):
		return "Heavy-Duty Boots"
	if JS.getp(species, "nfe"):
		return "Eviolite"
	if ((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and (not (JS.includes(["Natural Cure", "Shed Skin"], ability)))):
		return "Chesto Berry"
	var _f2 = func(m_2 = null):
		return moves.has(m_2)
	if (((role == "Staller")) and (JS.some(PSRandomBattlesGen8TeamsMod.PROTECT_MOVES, _f2))):
		return "Leftovers"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	var _f1 = func(m = null):
		return (not moves.has(m))
	var lifeOrbReqs = JS.every(["flamecharge", "nuzzle", "rapidspin"], _f1)
	var defensiveStatTotal = ((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))
	var _f2 = func(m_2 = null):
		return (not moves.has(m_2))
	if (((((not JS.seq(JS.getp(species, "id"), "jirachi"))) and ((JS.call_method(counter, "get", ["Physical"]) >= JS.to_num(moves.size))))) and (JS.every(["dragontail", "fakeout", "firstimpression", "flamecharge", "nuzzle", "rapidspin"], _f2))):
		var scarfReqs = ((((((((((((not (role == "Wallbreaker"))) and ((((not (role == "Dynamax User"))) or (not (JS.truthy(JS.call_method(counter, "get", ["Flying"])))))))) and ((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)) or ((ability == "Huge Power")))) or ((ability == "Pure Power")))))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 109)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))))
		return ("Choice Scarf" if ((scarfReqs) and (self.randomChance(1, 2))) else "Choice Band")
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if (((JS.call_method(counter, "get", ["Special"]) >= JS.to_num(moves.size))) or ((((JS.call_method(counter, "get", ["Special"]) >= (moves.size - 1))) and (JS.some(["flipturn", "uturn"], _f3))))):
		var scarfReqs_2 = ((((((((((((((not (role == "Wallbreaker"))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) >= 100)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (ability == "Tinted Lens"))))) and (not (moves.has("uturn"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))))
		return ("Choice Scarf" if ((scarfReqs_2) and (self.randomChance(1, 2))) else "Choice Specs")
	if (((((role == "Bulky Setup")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) and ((JS.call_method(counter, "get", ["Status"]) <= 1))):
		return "Weakness Policy"
	var _f4 = func(m_4 = null):
		return JS.seq(role, m_4)
	if ((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) and (JS.some(["Fast Support", "Bulky Support", "Bulky Attacker"], _f4))):
		return "Assault Vest"
	if moves.has("substitute"):
		return "Leftovers"
	if ((((moves.has("stickyweb")) and (isLead))) and (((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))) <= 235))):
		return "Focus Sash"
	if (((self.dex.getEffectiveness("Rock", species) >= 1)) or (((JS.seq(JS.getp(species, "id"), "sawk")) and ((ability == "Sturdy"))))):
		return "Heavy-Duty Boots"
	var _f5 = func(m_5 = null):
		return moves.has(m_5)
	if ((moves.has("teleport")) or ((((((((role == "Fast Support")) and (JS.some(([] + JS.iter(PSRandomBattlesGen8TeamsMod.PIVOT_MOVES) + ["defog"] + ["rapidspin"]), _f5)))) and (not (types.has("Flying"))))) and ((not (ability == "Levitate")))))):
		return "Heavy-Duty Boots"
	if ((moves.has("dragondance")) and ((role == "Bulky Setup"))):
		return "Weakness Policy"
	if ((moves.has("outrage")) and (JS.truthy(JS.call_method(counter, "get", ["setup"])))):
		return "Lum Berry"
	if (((((ability == "Rough Skin")) or ((((((((ability == "Regenerator")) and ((((role == "Bulky Support")) or ((role == "Bulky Attacker")))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) >= 180)))) and (self.randomChance(1, 2)))))) or ((((((((((((not (ability == "Regenerator"))) and (not (JS.truthy(JS.call_method(counter, "get", ["setup"])))))) and (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))) and ((self.dex.getEffectiveness("Fighting", species) < 1)))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) > 200)))) and (self.randomChance(1, 2))))):
		return "Rocky Helmet"
	var _f6 = func(m_6 = null):
		return moves.has(m_6)
	if JS.some(["kingsshield", "protect", "spikyshield"], _f6):
		return "Leftovers"
	var _f7 = func(m_7 = null):
		return JS.seq(role, (m_7))
	if JS.some(["Bulky Attacker", "Bulky Support", "Bulky Setup"], _f7):
		return "Leftovers"
	if (((((((((((role == "Fast Support")) and (isLead))) and ((defensiveStatTotal < 255)))) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (((JS.truthy(JS.call_method(counter, "get", ["hazards"]))) or (JS.truthy(JS.call_method(counter, "get", ["setup"]))))))) and (not (JS.truthy(JS.call_method(counter, "get", ["recoil"]))))):
		return "Focus Sash"
	if (role == "Fast Support"):
		return ("Life Orb" if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) > JS.call_method(counter, "get", ["Status"]))) and (lifeOrbReqs)) else "Leftovers")
	var _f8 = func(m_8 = null):
		return JS.seq(role, (m_8))
	if ((lifeOrbReqs) and (JS.some(["Fast Attacker", "Setup Sweeper", "Wallbreaker", "Dynamax User"], _f8))):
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
	var gmax = JS.getp(species, "name").ends_with("-Gmax")
	var sets = JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets")
	var possibleSets = []
	var _it1 = sets
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		if ((JS.truthy(JS.getp(teamDetails, "dynamaxUser"))) and ((JS.getp(set_, "role") == "Dynamax User"))):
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
	var preferredTypes = JS.getp(set__2, "preferredTypes")
	var _t5 = self.sampleIfArray(preferredTypes)
	var preferredType = (_t5 if (_t5) else "")
	var ability = ""
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var baseAbilities = JS.getp(set__2, "abilities")
	var abilities = (JS.values(JS.getp(species, "abilities")) if ((JS.truthy(JS.getp(species, "battleOnly"))) and (not (JS.getp(species, "requiredAbility")))) else baseAbilities)
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	ability = self.getAbility(types, moves, baseAbilities, counter, teamDetails, species)
	item = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (item == null):
		item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (((item == "Leftovers")) and (types.has("Poison"))):
		item = "Black Sludge"
	var level = self.getLevel(species)
	var _f6 = func(m = null):
		var move = self.dex.moves.get_(m)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		if JS.seq(JS.getp(move, "id"), "shellsidearm"):
			return false
		return (((not (JS.getp(move, "category") == "Physical"))) or (JS.seq(JS.getp(move, "id"), "bodypress")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f6)
	if ((((((((noAttackStatMoves) and (not (moves.has("copycat"))))) and (not (moves.has("transform"))))) and ((not (JS.getp(self.format, "mod") == "partnersincrime"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	if (((ability == "Beast Boost")) and (not (JS.truthy(JS.call_method(counter, "get", ["Special"]))))):
		JS.setp(evs, "spa", 0)
		JS.setp(ivs, "spa", 0)
	var srImmunity = (((ability == "Magic Guard")) or ((item == "Heavy-Duty Boots")))
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species))
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((moves.has("substitute")) and (not (JS.includes(["Black Sludge", "Leftovers"], item)))):
			if (((((item == "Sitrus Berry")) or ((item == "Salac Berry")))) or ((ability == "Power Construct"))):
				if JS.seq(JS.mod(hp, 4), 0):
					break
			else:
				if (JS.mod(hp, 4) > 0):
					break
		elif ((moves.has("bellydrum")) and ((((item == "Sitrus Berry")) or ((ability == "Gluttony"))))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		else:
			var _f7 = func(m_3 = null):
				return moves.has(m_3)
			if JS.some(["highjumpkick", "jumpkick"], _f7):
				if (JS.mod(hp, 2) > 0):
					break
			else:
				if (((srWeakness <= 0)) or ((ability == "Regenerator"))):
					break
				if ((JS.seq(srWeakness, 1)) and (JS.includes(["Black Sludge", "Leftovers", "Life Orb"], item))):
					break
				if (((not (item == "Sitrus Berry"))) and ((JS.mod(hp, (JS.div(4, srWeakness))) > 0))):
					break
				if (((item == "Sitrus Berry")) and (JS.seq(JS.mod(hp, (JS.div(4, srWeakness))), 0))):
					break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	if (forme == "Nihilego"):
		while (JS.to_num(JS.getp(evs, "spd")) > 1):
			var spa = JS.floor_((JS.div((JS.floor_((((2 * JS.getp(JS.getp(species, "baseStats"), "spa")) + JS.getp(ivs, "spa")) + JS.floor_(JS.div(JS.getp(evs, "spa"), 4)))) * level), 100) + 5))
			var spd = JS.floor_((JS.div((JS.floor_((((2 * JS.getp(JS.getp(species, "baseStats"), "spd")) + JS.getp(ivs, "spd")) + JS.floor_(JS.div(JS.getp(evs, "spd"), 4)))) * level), 100) + 5))
			if (spa >= spd):
				break
			JS.setp(evs, "spd", JS.getp(evs, "spd") - 4)
	var _f8 = func(m_4 = null):
		return moves.has(m_4)
	if JS.some(["gyroball", "metalburst", "trickroom"], _f8):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", 0)
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "shiny": self.randomChance(1, 1024), "gigantamax": gmax, "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "role": role}

func getPokemonCompatibility(species = null, pokemon = null, _unused1 = null):
	var webSetters = ["shuckle", "galvantula", "vikavolt", "ribombee", "araquanid", "orbeetle"]
	var screenSetters = ["meowstic", "grimmsnarlgmax", "ninetalesalola", "abomasnow", "vanilluxe", "aurorus"]
	var noDynamaxMons = ["zacian", "zaciancrowned", "zamazenta", "zamazentacrowned", "eternatus"]
	var sunSetters = ["ninetales", "torkoal", "groudon"]
	var sandSetters = ["tyranitar", "hippowdon", "gigalith"]
	var hailSetters = ["ninetalesalola", "abomasnow", "vanilluxe", "aurorus"]
	var incompatibilityList = [["blissey", "chansey"], [webSetters, webSetters], [screenSetters, screenSetters], ["mrrime", screenSetters], [["jynx", "toxicroak", "heliolisk"], sunSetters], ["shedinja", ([] + JS.iter(sandSetters) + JS.iter(hailSetters))], ["zoroark", noDynamaxMons]]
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
	var _f1 = func(name_ = null):
		return (not (name_ == "Stellar"))
	var typePool = JS.filter(self.dex.types.names(), _f1)
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var baseFormes = {}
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
	if ((JS.call_method(ruleTable, "has", ["pickedteamsize"])) or (JS.call_method(ruleTable, "has", ["teampreview"]))):
		leadsRemaining = 0
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var species = self.dex.species.get_(self.sample(JS.getp(pokemonPool, baseSpecies)))
		if not (JS.getp(species, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species, "baseSpecies"))):
			continue
		if (((JS.getp(species, "name") == "Zoroark")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		if ((((JS.truthy(JS.getp(teamDetails, "dynamaxUser"))) and (JS.seq(JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets").size(), 1)))) and ((JS.getp(JS.getp(JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "sets"), 0), "role") == "Dynamax User"))):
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
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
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
			var _f8 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f8).size()))):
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
			if not (self.getPokemonCompatibility(species, pokemon)):
				continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= (3 * limitFactor)))):
			continue
		var set_ = null
		if JS.truthy(leadsRemaining):
			if JS.includes(PSRandomBattlesGen8TeamsMod.NO_LEAD_POKEMON, JS.getp(species, "id")):
				if JS.seq((pokemon.size() + leadsRemaining), self.maxTeamSize):
					continue
				set_ = self.randomSet(species, teamDetails, false)
				pokemon.append(set_)
			else:
				set_ = self.randomSet(species, teamDetails, true)
				JS.unshift(pokemon, [set_])
				leadsRemaining = leadsRemaining - 1
		else:
			set_ = self.randomSet(species, teamDetails, false)
			pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species, "baseSpecies"), 1)
		var _it9 = types
		var _i10 = 0
		while _i10 < _it9.size():
			var typeName_3 = _it9[_i10]
			_i10 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		var _it11 = self.dex.types.names()
		var _i12 = 0
		while _i12 < _it11.size():
			var typeName_4 = _it11[_i12]
			_i12 += 1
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
		if ((JS.includes(JS.getp(set_, "moves"), "aromatherapy")) or (JS.includes(JS.getp(set_, "moves"), "healbell"))):
			JS.setp(teamDetails, "statusCure", 1)
		if JS.includes(JS.getp(set_, "moves"), "spikes"):
			JS.setp(teamDetails, "spikes", (((JS.getp(teamDetails, "spikes") if JS.truthy(JS.getp(teamDetails, "spikes")) else 0)) + 1))
		if JS.includes(JS.getp(set_, "moves"), "toxicspikes"):
			JS.setp(teamDetails, "toxicSpikes", 1)
		if JS.includes(JS.getp(set_, "moves"), "stealthrock"):
			JS.setp(teamDetails, "stealthRock", 1)
		if JS.includes(JS.getp(set_, "moves"), "stickyweb"):
			JS.setp(teamDetails, "stickyWeb", 1)
		if JS.includes(JS.getp(set_, "moves"), "defog"):
			JS.setp(teamDetails, "defog", 1)
		if JS.includes(JS.getp(set_, "moves"), "rapidspin"):
			JS.setp(teamDetails, "rapidSpin", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "auroraveil")) or (((JS.includes(JS.getp(set_, "moves"), "reflect")) and (JS.includes(JS.getp(set_, "moves"), "lightscreen"))))):
			JS.setp(teamDetails, "screens", 1)
		if JS.seq(JS.getp(set_, "role"), "Dynamax User"):
			JS.setp(teamDetails, "dynamaxUser", 1)
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

func randomCAP1v1Team():
	self.enforceNoDirectCustomBanlistChanges()
	var pokemon = []
	var pokemonPool = JS.keys(self.randomCAP1v1Sets)
	while ((JS.truthy(pokemonPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(self.sampleNoReplace(pokemonPool))
		if not (JS.getp(species, "exists")):
			JS.throw_error(JS.error(("Invalid Pokemon \"" + JS.string(species) + "\" in " + JS.string(self.format)), "Error"))
			return null
		if ((self.forceMonotype) and (not (JS.includes(JS.getp(species, "types"), self.forceMonotype)))):
			continue
		var setData = self.sample(JS.getp(self.randomCAP1v1Sets, JS.getp(species, "name")))
		var _t3 = (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M")))
		var _t1 = self.sampleIfArray(JS.getp(setData, "item"))
		var _t4 = (_t1 if JS.truthy(_t1) else "")
		var _t5 = (self.sampleIfArray(JS.getp(setData, "ability")))
		var _t6 = self.randomChance(1, 1024)
		var _t7 = (self.adjustLevel if JS.truthy(self.adjustLevel) else 100)
		var _t8 = JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(setData, "evs")])
		var _t9 = JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(setData, "ivs")])
		var _f2 = func(move = null):
			return self.sampleIfArray(move)
		var set_ = {"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "gender": _t3, "item": _t4, "ability": _t5, "shiny": _t6, "level": _t7, "evs": _t8, "nature": JS.getp(setData, "nature"), "ivs": _t9, "moves": JS.call_method(JS.getp(setData, "moves"), "map", [_f2])}
		if JS.truthy(self.adjustLevel):
			JS.setp(set_, "level", self.adjustLevel)
		pokemon.append(set_)
	return pokemon

func randomFactorySet(species = null, teamData = null, tier = null):
	var id = JS.invoke(PSDexMod.toID, [JS.getp(species, "name")])
	var setList = JS.getp(JS.getp(JS.getp(self.randomOldGenFactorySets, tier), id), "sets")
	var itemsMax = {"choicespecs": 1, "choiceband": 1, "choicescarf": 1}
	var movesMax = {"rapidspin": 1, "batonpass": 1, "stealthrock": 1, "defog": 1, "spikes": 1, "toxicspikes": 1}
	var requiredMoves = {"stealthrock": "hazardSet", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var weatherAbilities = ["drizzle", "drought", "snowwarning", "sandstream"]
	var effectivePool = []
	var priorityPool = []
	var _it1 = setList
	var _i2 = 0
	while _i2 < _it1.size():
		var curSet = _it1[_i2]
		_i2 += 1
		var allowedItems = []
		var _it3 = JS.iter(JS.getp(curSet, "item"))
		var _i4 = 0
		while _i4 < _it3.size():
			var itemString = _it3[_i4]
			_i4 += 1
			var item = self.dex.items.get_(itemString)
			if ((JS.truthy(JS.getp(itemsMax, JS.getp(item, "id")))) and ((JS.to_num(JS.getp(JS.getp(teamData, "has"), JS.getp(item, "id"))) >= JS.to_num(JS.getp(itemsMax, JS.getp(item, "id")))))):
				continue
			allowedItems.append(itemString)
		if JS.seq(allowedItems.size(), 0):
			continue
		var curSetItem = self.sample(allowedItems)
		var allowedAbilities = []
		var _it5 = JS.iter(JS.getp(curSet, "ability"))
		var _i6 = 0
		while _i6 < _it5.size():
			var abilityString = _it5[_i6]
			_i6 += 1
			var ability = self.dex.abilities.get_(abilityString)
			if ((JS.getp(teamData, "weather")) and (JS.includes(weatherAbilities, JS.getp(ability, "id")))):
				continue
			allowedAbilities.append(abilityString)
		if JS.seq(allowedAbilities.size(), 0):
			continue
		var curSetAbility = self.sample(allowedAbilities)
		var reject = false
		var hasRequiredMove = false
		var curSetVariants = []
		var _it7 = JS.getp(curSet, "moves")
		var _i8 = 0
		while _i8 < _it7.size():
			var move = _it7[_i8]
			_i8 += 1
			var variantIndex = self.random(JS.getp(move, "length"))
			var moveId = JS.invoke(PSDexMod.toID, [JS.getp(move, variantIndex)])
			if ((JS.truthy(JS.getp(movesMax, moveId))) and ((JS.to_num(JS.getp(JS.getp(teamData, "has"), moveId)) >= JS.to_num(JS.getp(movesMax, moveId))))):
				reject = true
				break
			if ((JS.getp(requiredMoves, moveId)) and (not (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(requiredMoves, moveId)))))):
				hasRequiredMove = true
			curSetVariants.append(variantIndex)
		if reject:
			continue
		var fullSetSpec = {"set": curSet, "moveVariants": curSetVariants, "item": curSetItem, "ability": curSetAbility}
		effectivePool.append(fullSetSpec)
		if hasRequiredMove:
			priorityPool.append(fullSetSpec)
	if JS.truthy(priorityPool.size()):
		effectivePool = priorityPool
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it9 = setList
		var _i10 = 0
		while _i10 < _it9.size():
			var curSet_2 = _it9[_i10]
			_i10 += 1
			effectivePool.append({"set": curSet_2})
	var setData = self.sample(effectivePool)
	var moves = []
	var _it11 = JS.iter(JS.call_method(JS.getp(JS.getp(setData, "set"), "moves"), "entries", []))
	var _i12 = 0
	while _i12 < _it11.size():
		var _t13 = _it11[_i12]
		var i = JS.getp(_t13, 0)
		var moveSlot = JS.getp(_t13, 1)
		_i12 += 1
		moves.append((JS.getp(moveSlot, JS.getp(JS.getp(setData, "moveVariants"), i)) if JS.truthy(JS.getp(setData, "moveVariants")) else self.sample(moveSlot)))
	var item_2 = (JS.getp(setData, "item") if (JS.getp(setData, "item")) else self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "item")))
	var ability_2 = (JS.getp(setData, "ability") if (JS.getp(setData, "ability")) else self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "ability")))
	var nature = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "nature"))
	var _t14 = (self.adjustLevel if JS.truthy(self.adjustLevel) else JS.getp(JS.getp(setData, "set"), "level"))
	var level = (_t14 if JS.truthy(_t14) else ((5 if (tier == "LC") else 100)))
	var _t16 = (JS.getp(JS.getp(setData, "set"), "name") if JS.truthy(JS.getp(JS.getp(setData, "set"), "name")) else JS.getp(species, "baseSpecies"))
	var _t15 = (JS.getp(JS.getp(setData, "set"), "gender") if JS.truthy(JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	return {"name": _t16, "species": JS.getp(JS.getp(setData, "set"), "species"), "gender": (_t15 if JS.truthy(_t15) else (("M" if self.randomChance(1, 2) else "F"))), "item": (item_2 if JS.truthy(item_2) else ""), "ability": (ability_2 if JS.truthy(ability_2) else JS.getp(JS.getp(species, "abilities"), "0")), "shiny": (self.randomChance(1, 1024) if (JS.type_of(JS.getp(JS.getp(setData, "set"), "shiny")) == "undefined") else JS.getp(JS.getp(setData, "set"), "shiny")), "level": level, "happiness": (255 if (JS.type_of(JS.getp(JS.getp(setData, "set"), "happiness")) == "undefined") else JS.getp(JS.getp(setData, "set"), "happiness")), "evs": JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(JS.getp(setData, "set"), "evs")]), "ivs": JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(JS.getp(setData, "set"), "ivs")]), "nature": (nature if JS.truthy(nature) else "Serious"), "moves": moves}

func randomFactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = ((depth >= 12))
	if not (self.factoryTier):
		self.factoryTier = self.sample(["Uber", "OU", "UU", "RU", "NU", "PU", "LC"])
	var tierValues = {"Uber": 5, "OU": 4, "UUBL": 4, "UU": 3, "RUBL": 3, "RU": 2, "NUBL": 2, "NU": 1, "PUBL": 1, "PU": 0}
	var pokemon = []
	var pokemonPool = JS.keys(JS.getp(self.randomOldGenFactorySets, self.factoryTier))
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "has": {}, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var requiredMoveFamilies = ["hazardSet", "hazardClear"]
	var requiredMoves = {"stealthrock": "hazardSet", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var weatherAbilitiesSet = {"drizzle": "raindance", "drought": "sunnyday", "snowwarning": "hail", "sandstream": "sandstorm"}
	var resistanceAbilities = {"dryskin": ["Water"], "waterabsorb": ["Water"], "stormdrain": ["Water"], "flashfire": ["Fire"], "heatproof": ["Fire"], "lightningrod": ["Electric"], "motordrive": ["Electric"], "voltabsorb": ["Electric"], "sapsipper": ["Grass"], "thickfat": ["Ice", "Fire"], "levitate": ["Ground"]}
	while ((JS.truthy(pokemonPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(self.sampleNoReplace(pokemonPool))
		if not (JS.getp(species, "exists")):
			continue
		if ((((JS.has_key(tierValues, self.factoryTier)) and (JS.has_key(tierValues, JS.getp(species, "tier"))))) and ((JS.to_num(JS.getp(tierValues, JS.getp(species, "tier"))) > JS.to_num(JS.getp(tierValues, self.factoryTier))))):
			continue
		if JS.truthy(JS.getp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"))):
			continue
		var set_ = self.randomFactorySet(species, teamData, self.factoryTier)
		if not (JS.truthy(set_)):
			continue
		var itemData = self.dex.items.get_(JS.getp(set_, "item"))
		var types = JS.getp(species, "types")
		var _t1 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t1 if JS.truthy(_t1) else 1)
		if true:
			var skip = false
			var _it2 = types
			var _i3 = 0
			while _i3 < _it2.size():
				var typeName = _it2[_i3]
				_i3 += 1
				if (((JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), typeName)) >= (2 * limitFactor))) and (self.randomChance(4, 5))):
					skip = true
					break
			if skip:
				continue
			var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
			if (((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Drizzle"))):
				typeCombo = JS.getp(set_, "ability")
			if (JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) >= limitFactor):
				continue
		pokemon.append(set_)
		var typeCombo_2 = JS.join(JS.sort(JS.arr_slice(types)))
		var _it4 = types
		var _i5 = 0
		while _i5 < _it4.size():
			var typeName_2 = _it4[_i5]
			_i5 += 1
			if JS.has_key(JS.getp(teamData, "typeCount"), typeName_2):
				JS.setp(JS.getp(teamData, "typeCount"), typeName_2, JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), typeName_2)) + 1)
			else:
				JS.setp(JS.getp(teamData, "typeCount"), typeName_2, 1)
		var _t6 = (JS.add(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo_2), 1))
		JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo_2, (_t6 if JS.truthy(_t6) else 1))
		JS.setp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"), 1)
		if JS.has_key(JS.getp(teamData, "has"), JS.getp(itemData, "id")):
			JS.setp(JS.getp(teamData, "has"), JS.getp(itemData, "id"), JS.to_num(JS.getp(JS.getp(teamData, "has"), JS.getp(itemData, "id"))) + 1)
		else:
			JS.setp(JS.getp(teamData, "has"), JS.getp(itemData, "id"), 1)
		var abilityState = self.dex.abilities.get_(JS.getp(set_, "ability"))
		if JS.has_key(weatherAbilitiesSet, JS.getp(abilityState, "id")):
			JS.setp(teamData, "weather", JS.getp(weatherAbilitiesSet, JS.getp(abilityState, "id")))
		var _it7 = JS.getp(set_, "moves")
		var _i8 = 0
		while _i8 < _it7.size():
			var move = _it7[_i8]
			_i8 += 1
			var moveId = JS.invoke(PSDexMod.toID, [move])
			if JS.has_key(JS.getp(teamData, "has"), moveId):
				JS.setp(JS.getp(teamData, "has"), moveId, JS.to_num(JS.getp(JS.getp(teamData, "has"), moveId)) + 1)
			else:
				JS.setp(JS.getp(teamData, "has"), moveId, 1)
			if JS.has_key(requiredMoves, moveId):
				JS.setp(JS.getp(teamData, "has"), JS.getp(requiredMoves, moveId), 1)
		var _it9 = self.dex.types.names()
		var _i10 = 0
		while _i10 < _it9.size():
			var typeName_3 = _it9[_i10]
			_i10 += 1
			if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName_3)) >= 1):
				continue
			if (((null if JS.nullish(JS.getp(resistanceAbilities, JS.getp(abilityState, "id"))) else JS.includes(JS.getp(resistanceAbilities, JS.getp(abilityState, "id")), typeName_3))) or (not (self.dex.getImmunity(typeName_3, types)))):
				JS.setp(JS.getp(teamData, "resistances"), typeName_3, (((JS.getp(JS.getp(teamData, "resistances"), typeName_3) if JS.truthy(JS.getp(JS.getp(teamData, "resistances"), typeName_3)) else 0)) + 1))
				if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName_3)) >= 1):
					JS.setp(JS.getp(teamData, "weaknesses"), typeName_3, 0)
				continue
			var typeMod = self.dex.getEffectiveness(typeName_3, types)
			if (typeMod < 0):
				JS.setp(JS.getp(teamData, "resistances"), typeName_3, (((JS.getp(JS.getp(teamData, "resistances"), typeName_3) if JS.truthy(JS.getp(JS.getp(teamData, "resistances"), typeName_3)) else 0)) + 1))
				if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName_3)) >= 1):
					JS.setp(JS.getp(teamData, "weaknesses"), typeName_3, 0)
			elif (typeMod > 0):
				JS.setp(JS.getp(teamData, "weaknesses"), typeName_3, (((JS.getp(JS.getp(teamData, "weaknesses"), typeName_3) if JS.truthy(JS.getp(JS.getp(teamData, "weaknesses"), typeName_3)) else 0)) + 1))
	if (pokemon.size() < JS.to_num(self.maxTeamSize)):
		depth = depth + 1
		return self.randomFactoryTeam(side, depth)
	if not (JS.getp(teamData, "forceResult")):
		var _it11 = requiredMoveFamilies
		var _i12 = 0
		while _i12 < _it11.size():
			var requiredFamily = _it11[_i12]
			_i12 += 1
			if not (JS.truthy(JS.getp(JS.getp(teamData, "has"), requiredFamily))):
				depth = depth + 1
				return self.randomFactoryTeam(side, depth)
		for _k13 in JS.keys(JS.getp(teamData, "weaknesses")):
			var typeName_4 = _k13
			if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), typeName_4)) >= 3):
				depth = depth + 1
				return self.randomFactoryTeam(side, depth)
	return pokemon

func randomBSSFactorySet(species = null, teamData = null):
	var id = JS.invoke(PSDexMod.toID, [JS.getp(species, "name")])
	var setList = JS.getp(JS.getp(self.randomBSSFactorySets, id), "sets")
	var movesMax = {"batonpass": 1, "stealthrock": 1, "toxicspikes": 1, "trickroom": 1, "auroraveil": 1}
	var requiredMoves = {}
	var effectivePool = []
	var priorityPool = []
	var _it1 = JS.iter(setList)
	var _i2 = 0
	while _i2 < _it1.size():
		var curSet = _it1[_i2]
		_i2 += 1
		var reject = false
		var hasRequiredMove = false
		var curSetMoveVariants = []
		var _it3 = JS.iter(JS.getp(curSet, "moves"))
		var _i4 = 0
		while _i4 < _it3.size():
			var move = _it3[_i4]
			_i4 += 1
			var variantIndex = self.random(JS.getp(move, "length"))
			var moveId = JS.invoke(PSDexMod.toID, [JS.getp(move, variantIndex)])
			if ((JS.truthy(JS.getp(movesMax, moveId))) and ((JS.to_num(JS.getp(JS.getp(teamData, "has"), moveId)) >= JS.to_num(JS.getp(movesMax, moveId))))):
				reject = true
				break
			if ((JS.truthy(JS.getp(requiredMoves, moveId))) and (not (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(requiredMoves, moveId)))))):
				hasRequiredMove = true
			curSetMoveVariants.append(variantIndex)
		if reject:
			continue
		var set_ = {"set": curSet, "moveVariants": curSetMoveVariants}
		effectivePool.append(set_)
		if hasRequiredMove:
			priorityPool.append(set_)
	if JS.truthy(priorityPool.size()):
		effectivePool = priorityPool
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it5 = JS.iter(setList)
		var _i6 = 0
		while _i6 < _it5.size():
			var curSet_2 = _it5[_i6]
			_i6 += 1
			effectivePool.append({"set": curSet_2})
	var setData = self.sample(effectivePool)
	var moves = []
	var _it7 = JS.iter(JS.call_method(JS.getp(JS.getp(setData, "set"), "moves"), "entries", []))
	var _i8 = 0
	while _i8 < _it7.size():
		var _t9 = _it7[_i8]
		var i = JS.getp(_t9, 0)
		var moveSlot = JS.getp(_t9, 1)
		_i8 += 1
		moves.append((JS.getp(moveSlot, JS.getp(JS.getp(setData, "moveVariants"), i)) if JS.truthy(JS.getp(setData, "moveVariants")) else self.sample(moveSlot)))
	var setDataAbility = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "ability"))
	var _t10 = (JS.getp(JS.getp(setData, "set"), "nickname") if JS.truthy(JS.getp(JS.getp(setData, "set"), "nickname")) else JS.getp(JS.getp(setData, "set"), "name"))
	var _t13 = (_t10 if JS.truthy(_t10) else JS.getp(species, "baseSpecies"))
	var _t11 = (JS.getp(JS.getp(setData, "set"), "gender") if JS.truthy(JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	var _t14 = (_t11 if JS.truthy(_t11) else (("M" if self.randomChance(1, 2) else "F")))
	var _t12 = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "item"))
	return {"name": _t13, "species": JS.getp(JS.getp(setData, "set"), "species"), "gigantamax": JS.getp(JS.getp(setData, "set"), "gigantamax"), "gender": _t14, "item": (_t12 if JS.truthy(_t12) else ""), "ability": (setDataAbility if JS.truthy(setDataAbility) else JS.getp(JS.getp(species, "abilities"), "0")), "shiny": (self.randomChance(1, 1024) if (JS.type_of(JS.getp(JS.getp(setData, "set"), "shiny")) == "undefined") else JS.getp(JS.getp(setData, "set"), "shiny")), "level": (JS.getp(JS.getp(setData, "set"), "level") if JS.truthy(JS.getp(JS.getp(setData, "set"), "level")) else 50), "happiness": (255 if (JS.type_of(JS.getp(JS.getp(setData, "set"), "happiness")) == "undefined") else JS.getp(JS.getp(setData, "set"), "happiness")), "evs": JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(JS.getp(setData, "set"), "evs")]), "ivs": JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(JS.getp(setData, "set"), "ivs")]), "nature": (JS.getp(JS.getp(setData, "set"), "nature") if JS.truthy(JS.getp(JS.getp(setData, "set"), "nature")) else "Serious"), "moves": moves}

func randomBSSFactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = ((depth >= 4))
	var pokemon = []
	var pokemonPool = JS.keys(self.randomBSSFactorySets)
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "has": {}, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var weatherAbilitiesSet = {"drizzle": "raindance", "drought": "sunnyday", "snowwarning": "hail", "sandstream": "sandstorm"}
	var resistanceAbilities = {"waterabsorb": ["Water"], "flashfire": ["Fire"], "lightningrod": ["Electric"], "voltabsorb": ["Electric"], "thickfat": ["Ice", "Fire"], "levitate": ["Ground"]}
	var limitFactor = JS.ceil_(JS.div(self.maxTeamSize, 6))
	var shuffledSpecies = []
	var _it1 = pokemonPool
	var _i2 = 0
	while _i2 < _it1.size():
		var speciesName = _it1[_i2]
		_i2 += 1
		var sortObject = {"speciesName": speciesName, "score": JS.num(pow(JS.call_method(self.prng, "random", []), (JS.div(1, JS.getp(JS.getp(self.randomBSSFactorySets, speciesName), "usage")))))}
		shuffledSpecies.append(sortObject)
	var _f3 = func(a = null, b = null):
		return (JS.getp(a, "score") - JS.getp(b, "score"))
	JS.sort(shuffledSpecies, _f3)
	while ((JS.truthy(shuffledSpecies.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var specie = JS.getp(shuffledSpecies.pop_back(), "speciesName")
		var species = self.dex.species.get_(specie)
		if not (JS.getp(species, "exists")):
			continue
		if ((self.forceMonotype) and (not (JS.includes(JS.getp(species, "types"), self.forceMonotype)))):
			continue
		if JS.truthy(JS.getp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"))):
			continue
		var types = JS.getp(species, "types")
		var skip = false
		if not (self.forceMonotype):
			var _it4 = types
			var _i5 = 0
			while _i5 < _it4.size():
				var type = _it4[_i5]
				_i5 += 1
				if (((JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type)) >= (2 * limitFactor))) and (self.randomChance(4, 5))):
					skip = true
					break
		if skip:
			continue
		var set_ = self.randomBSSFactorySet(species, teamData)
		if not (JS.truthy(set_)):
			continue
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		if (((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Drizzle"))):
			typeCombo = JS.getp(set_, "ability")
		if ((not (self.forceMonotype)) and ((JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) >= limitFactor))):
			continue
		var itemData = self.dex.items.get_(JS.getp(set_, "item"))
		if JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(itemData, "id"))):
			continue
		pokemon.append(set_)
		var _it6 = types
		var _i7 = 0
		while _i7 < _it6.size():
			var type_2 = _it6[_i7]
			_i7 += 1
			if JS.has_key(JS.getp(teamData, "typeCount"), type_2):
				JS.setp(JS.getp(teamData, "typeCount"), type_2, JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type_2)) + 1)
			else:
				JS.setp(JS.getp(teamData, "typeCount"), type_2, 1)
		if JS.has_key(JS.getp(teamData, "typeComboCount"), typeCombo):
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) + 1)
		else:
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, 1)
		JS.setp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"), 1)
		JS.setp(JS.getp(teamData, "has"), JS.getp(itemData, "id"), 1)
		var abilityState = self.dex.abilities.get_(JS.getp(set_, "ability"))
		if JS.has_key(weatherAbilitiesSet, JS.getp(abilityState, "id")):
			JS.setp(teamData, "weather", JS.getp(weatherAbilitiesSet, JS.getp(abilityState, "id")))
		var _it8 = JS.getp(set_, "moves")
		var _i9 = 0
		while _i9 < _it8.size():
			var move = _it8[_i9]
			_i9 += 1
			var moveId = JS.invoke(PSDexMod.toID, [move])
			if JS.has_key(JS.getp(teamData, "has"), moveId):
				JS.setp(JS.getp(teamData, "has"), moveId, JS.to_num(JS.getp(JS.getp(teamData, "has"), moveId)) + 1)
			else:
				JS.setp(JS.getp(teamData, "has"), moveId, 1)
		var _it10 = self.dex.types.names()
		var _i11 = 0
		while _i11 < _it10.size():
			var typeName = _it10[_i11]
			_i11 += 1
			if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName)) >= 1):
				continue
			if (((null if JS.nullish(JS.getp(resistanceAbilities, JS.getp(abilityState, "id"))) else JS.includes(JS.getp(resistanceAbilities, JS.getp(abilityState, "id")), typeName))) or (not (self.dex.getImmunity(typeName, types)))):
				JS.setp(JS.getp(teamData, "resistances"), typeName, (((JS.getp(JS.getp(teamData, "resistances"), typeName) if JS.truthy(JS.getp(JS.getp(teamData, "resistances"), typeName)) else 0)) + 1))
				if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName)) >= 1):
					JS.setp(JS.getp(teamData, "weaknesses"), typeName, 0)
				continue
			var typeMod = self.dex.getEffectiveness(typeName, types)
			if (typeMod < 0):
				JS.setp(JS.getp(teamData, "resistances"), typeName, (((JS.getp(JS.getp(teamData, "resistances"), typeName) if JS.truthy(JS.getp(JS.getp(teamData, "resistances"), typeName)) else 0)) + 1))
				if (JS.to_num(JS.getp(JS.getp(teamData, "resistances"), typeName)) >= 1):
					JS.setp(JS.getp(teamData, "weaknesses"), typeName, 0)
			elif (typeMod > 0):
				JS.setp(JS.getp(teamData, "weaknesses"), typeName, (((JS.getp(JS.getp(teamData, "weaknesses"), typeName) if JS.truthy(JS.getp(JS.getp(teamData, "weaknesses"), typeName)) else 0)) + 1))
	if ((not (JS.getp(teamData, "forceResult"))) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		depth = depth + 1
		return self.randomBSSFactoryTeam(side, depth)
	if ((not (JS.getp(teamData, "forceResult"))) and (not (self.forceMonotype))):
		for _k12 in JS.keys(JS.getp(teamData, "weaknesses")):
			var type_3 = _k12
			if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), type_3)) >= (3 * limitFactor)):
				depth = depth + 1
				return self.randomBSSFactoryTeam(side, depth)
	return pokemon

