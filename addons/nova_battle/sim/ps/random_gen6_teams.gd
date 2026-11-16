class_name PSRandomGen6Teams
extends PSRandomGen7Teams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen6/teams.ts (RandomGen6Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomGen6Teams = {"cachedStatusMoves": true, "moveEnforcementCheckers": true, "noStab": true, "priorityPokemon": true, "randomOldGenFactorySets": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen6/sets.json")
	self.randomOldGenFactorySets = JS.require("data/random-battles/gen6/factory-sets.json")
	self.noStab = PSRandomBattlesGen6TeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesGen6TeamsMod.PRIORITY_POKEMON
	var _f2 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		var _f1 = func(m = null):
			return JS.includes(movePool, m)
		return (((JS.some(["megahorn", "pinmissile"], _f1)) or (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) and (JS.includes(abilities, "Tinted Lens"))))))
	var _t20 = _f2
	var _f3 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t21 = _f3
	var _f4 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Dragon"])))
	var _t22 = _f4
	var _f5 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Electric"])))
	var _t23 = _f5
	var _f6 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fairy"])))
	var _t24 = _f6
	var _f7 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Fighting"])))
	var _t25 = _f7
	var _f8 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Fire"])))
	var _t26 = _f8
	var _f9 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null, species = null):
		return (((((not (JS.truthy(JS.call_method(counter_8, "get", ["Flying"])))) and (not (JS.includes(["aerodactyl", "aerodactylmega", "mantine", "murkrow"], JS.getp(species, "id")))))) and (not (JS.includes(movePool_8, "hiddenpowerflying")))))
	var _t27 = _f9
	var _f10 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return (not JS.truthy(JS.call_method(counter_9, "get", ["Ghost"])))
	var _t28 = _f10
	var _f11 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_10, "get", ["Grass"])))) and ((((JS.to_num(JS.getp(JS.getp(species_2, "baseStats"), "atk")) >= 100)) or (JS.includes(movePool_10, "leafstorm"))))))
	var _t29 = _f11
	var _f12 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Ground"])))
	var _t30 = _f12
	var _f13 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null):
		return (((((not (JS.truthy(JS.call_method(counter_12, "get", ["Ice"])))) or (((moves_12.has("icebeam")) and (JS.includes(movePool_12, "freezedry")))))) or (((JS.includes(abilities_12, "Refrigerate")) and (((JS.includes(movePool_12, "return")) or (JS.includes(movePool_12, "hypervoice"))))))))
	var _t31 = _f13
	var _f14 = func(movePool_13 = null):
		return JS.includes(movePool_13, "boomburst")
	var _t32 = _f14
	var _f15 = func(movePool_14 = null, moves_13 = null, abilities_13 = null, types_13 = null, counter_13 = null):
		return (not JS.truthy(JS.call_method(counter_13, "get", ["Poison"])))
	var _t33 = _f15
	var _f16 = func(movePool_15 = null, moves_14 = null, abilities_14 = null, types_14 = null, counter_14 = null):
		return (((not (JS.truthy(JS.call_method(counter_14, "get", ["Psychic"])))) and (((((types_14.has("Fighting")) or (types_14.has("Fairy")))) or (JS.includes(movePool_15, "calmmind"))))))
	var _t34 = _f16
	var _f17 = func(movePool_16 = null, moves_15 = null, abilities_15 = null, types_15 = null, counter_15 = null, species_3 = null):
		return (((not (JS.truthy(JS.call_method(counter_15, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_3, "baseStats"), "atk")) >= 80))))
	var _t35 = _f17
	var _f18 = func(movePool_17 = null, moves_16 = null, abilities_16 = null, types_16 = null, counter_16 = null, species_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_16, "get", ["Steel"])))) and ((JS.to_num(JS.getp(JS.getp(species_4, "baseStats"), "atk")) >= 100))))
	var _t36 = _f18
	var _f19 = func(movePool_18 = null, moves_17 = null, abilities_17 = null, types_17 = null, counter_17 = null):
		return (not JS.truthy(JS.call_method(counter_17, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Bug": _t20, "Dark": _t21, "Dragon": _t22, "Electric": _t23, "Fairy": _t24, "Fighting": _t25, "Fire": _t26, "Flying": _t27, "Ghost": _t28, "Grass": _t29, "Ground": _t30, "Ice": _t31, "Normal": _t32, "Poison": _t33, "Psychic": _t34, "Rock": _t35, "Steel": _t36, "Water": _f19}
	var _f37 = func(move = null):
		return (JS.getp(move, "category") == "Status")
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
		var _it5 = PSRandomBattlesGen6TeamsMod.MOVE_PAIRS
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
		var _it7 = PSRandomBattlesGen6TeamsMod.MOVE_PAIRS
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
	var badWithSetup = ["defog", "dragontail", "haze", "healbell", "nuzzle", "pursuit", "rapidspin", "toxic"]
	var statusMoves = self.cachedStatusMoves
	var incompatiblePairs = [[statusMoves, ["healingwish", "memento", "switcheroo", "trick"]], [PSRandomBattlesGen6TeamsMod.SETUP, PSRandomBattlesGen6TeamsMod.PIVOT_MOVES], [PSRandomBattlesGen6TeamsMod.SETUP, PSRandomBattlesGen6TeamsMod.HAZARDS], [PSRandomBattlesGen6TeamsMod.SETUP, badWithSetup], [PSRandomBattlesGen6TeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen6TeamsMod.PHYSICAL_SETUP], [PSRandomBattlesGen6TeamsMod.SPEED_SETUP, "quickattack"], ["defog", PSRandomBattlesGen6TeamsMod.HAZARDS], [["fakeout", "uturn"], ["switcheroo", "trick"]], ["substitute", PSRandomBattlesGen6TeamsMod.PIVOT_MOVES], ["leechseed", "dragontail"], ["rest", "substitute"], [PSRandomBattlesGen6TeamsMod.PHYSICAL_SETUP, "dracometeor"], [PSRandomBattlesGen6TeamsMod.SPECIAL_SETUP, "knockoff"], ["psychic", "psyshock"], ["scald", ["hydropump", "originpulse", "waterpulse"]], ["return", ["bodyslam", "doubleedge"]], [["fierydance", "lavaplume"], ["fireblast", "magmastorm"]], [["flamethrower", "flareblitz"], ["fireblast", "overheat"]], ["hornleech", "woodhammer"], [["gigadrain", "leafstorm"], ["leafstorm", "petaldance", "powerwhip"]], ["wildcharge", "thunderbolt"], [["gunkshot", "sludgewave"], "poisonjab"], [["drainpunch", "focusblast"], ["closecombat", "highjumpkick", "superpower"]], ["stoneedge", "headsmash"], ["dracometeor", "dragonpulse"], ["dragonclaw", "outrage"], ["knockoff", ["darkpulse", "foulplay"]], ["toxic", "toxicspikes"], ["taunt", "disable"], ["defog", ["leechseed", "substitute"]], ["moonlight", "rockpolish"], ["nuzzle", "whirlwind"], ["copycat", "uturn"], ["switcheroo", "suckerpunch"], ["bodyslam", "healingwish"], [["roar", "protect"], ["metalburst", "protect"]]]
	var _it9 = incompatiblePairs
	var _i10 = 0
	while _i10 < _it9.size():
		var pair_3 = _it9[_i10]
		_i10 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	if ((not (types.has("Dark"))) and ((not (preferredType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", ["pursuit", "suckerpunch"])
	var statusInflictingMoves = ["nuzzle", "thunderwave", "toxic", "willowisp", "yawn"]
	if ((not (JS.includes(abilities, "Prankster"))) and ((not (role == "Staller")))):
		self.incompatibleMoves(moves, movePool, statusInflictingMoves, statusInflictingMoves)
	if JS.includes(abilities, "Guts"):
		self.incompatibleMoves(moves, movePool, "protect", "swordsdance")
	if JS.seq(JS.getp(species, "id"), "beedrillmega"):
		self.incompatibleMoves(moves, movePool, "drillrun", "knockoff")
	if not (JS.truthy(JS.getp(teamDetails, "stealthRock"))):
		if ((JS.seq(JS.getp(species, "id"), "registeel")) and ((role == "Staller"))):
			if JS.includes(movePool, "thunderwave"):
				self.fastPop(movePool, JS.index_of(movePool, "thunderwave"))
			if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
				return null
		if (((JS.getp(species, "baseSpecies") == "Wormadam")) and ((role == "Staller"))):
			if JS.includes(movePool, "infestation"):
				self.fastPop(movePool, JS.index_of(movePool, "infestation"))
			if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
				return null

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
	var _it2 = ["blizzard", "seismictoss", "spore", "stickyweb"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it4 = ["encore", "thunderwave"]
	var _i5 = 0
	while _i5 < _it4.size():
		var moveid_3 = _it4[_i5]
		_i5 += 1
		if ((JS.includes(movePool, moveid_3)) and (JS.includes(abilities, "Prankster"))):
			counter[0] = self.addMove(moveid_3, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(movePool, "shadowsneak")) and (JS.seq(JS.getp(species, "id"), "kecleon"))):
		counter[0] = self.addMove("shadowsneak", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(movePool, "destinybond")) and (JS.seq(JS.getp(species, "id"), "banettemega"))):
		counter[0] = self.addMove("destinybond", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (((((role == "Bulky Support")) and (not (JS.truthy(JS.getp(teamDetails, "defog")))))) and (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))):
		if JS.includes(movePool, "rapidspin"):
			counter[0] = self.addMove("rapidspin", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		if JS.includes(movePool, "defog"):
			counter[0] = self.addMove("defog", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((JS.includes(["Bulky Attacker", "Bulky Setup", "Wallbreaker"], role)) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it6 = movePool
		var _i7 = 0
		while _i7 < _it6.size():
			var moveid_4 = _it6[_i7]
			_i7 += 1
			var move_2 = self.dex.moves.get_(moveid_4)
			var moveType = self.getMoveType(move_2, species, abilities, preferredType)
			if ((((types.has(moveType)) and ((JS.to_num(JS.getp(move_2, "priority")) > 0)))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_4)
		if JS.truthy(priorityMoves.size()):
			var moveid_5 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_5, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var _it8 = JS.iter(types)
	var _i9 = 0
	while _i9 < _it8.size():
		var type = _it8[_i9]
		_i9 += 1
		var stabMoves = []
		var _it10 = movePool
		var _i11 = 0
		while _i11 < _it10.size():
			var moveid_6 = _it10[_i11]
			_i11 += 1
			var move_3 = self.dex.moves.get_(moveid_6)
			var moveType_2 = self.getMoveType(move_3, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_6))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_6)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_7 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_7, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(JS.call_method(counter[0], "get", [preferredType]))):
		var stabMoves_2 = []
		var _it12 = movePool
		var _i13 = 0
		while _i13 < _it12.size():
			var moveid_8 = _it12[_i13]
			_i13 += 1
			var move_4 = self.dex.moves.get_(moveid_8)
			var moveType_3 = self.getMoveType(move_4, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_8))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(preferredType, moveType_3))):
				stabMoves_2.append(moveid_8)
		if JS.truthy(stabMoves_2.size()):
			var moveid_9 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_9, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it14 = movePool
		var _i15 = 0
		while _i15 < _it14.size():
			var moveid_10 = _it14[_i15]
			_i15 += 1
			var move_5 = self.dex.moves.get_(moveid_10)
			var moveType_4 = self.getMoveType(move_5, species, abilities, preferredType)
			if ((((not (JS.includes(self.noStab, moveid_10))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_10)
		if JS.truthy(stabMoves_3.size()):
			var moveid_11 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_11, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		else:
			if ((JS.includes(movePool, "uturn")) and (types.has("Bug"))):
				counter[0] = self.addMove("uturn", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup", "Staller"], role):
		var _f16 = func(moveid_12 = null):
			return JS.includes(PSRandomBattlesGen6TeamsMod.RECOVERY_MOVES, moveid_12)
		var recoveryMoves = JS.filter(movePool, _f16)
		if JS.truthy(recoveryMoves.size()):
			var moveid_13 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_13, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Staller"):
		var enforcedMoves = ([] + JS.iter(PSRandomBattlesGen6TeamsMod.PROTECT_MOVES) + ["toxic"])
		var _it17 = enforcedMoves
		var _i18 = 0
		while _i18 < _it17.size():
			var move_6 = _it17[_i18]
			_i18 += 1
			if JS.includes(movePool, move_6):
				counter[0] = self.addMove(move_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if role.contains("Setup"):
		var _f19 = func(moveid_14 = null):
			return JS.includes(PSRandomBattlesGen6TeamsMod.SETUP, moveid_14)
		var setupMoves = JS.filter(movePool, _f19)
		if JS.truthy(setupMoves.size()):
			var moveid_15 = self.sample(setupMoves)
			counter[0] = self.addMove(moveid_15, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((not (JS.truthy(counter[0].damagingMoves.size))) and (not (((moves.has("uturn")) and (types.has("Bug")))))):
		var attackingMoves = []
		var _it20 = movePool
		var _i21 = 0
		while _i21 < _it20.size():
			var moveid_16 = _it20[_i21]
			_i21 += 1
			var move_7 = self.dex.moves.get_(moveid_16)
			if ((not (JS.includes(self.noStab, moveid_16))) and ((not (JS.getp(move_7, "category") == "Status")))):
				attackingMoves.append(moveid_16)
		if JS.truthy(attackingMoves.size()):
			var moveid_17 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Fast Attacker", "Setup Sweeper", "Bulky Attacker", "Wallbreaker"], role):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it22 = movePool
			var _i23 = 0
			while _i23 < _it22.size():
				var moveid_18 = _it22[_i23]
				_i23 += 1
				var move_8 = self.dex.moves.get_(moveid_18)
				var moveType_5 = self.getMoveType(move_8, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_18))) and (((JS.truthy(JS.getp(move_8, "basePower"))) or (JS.truthy(JS.getp(move_8, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_5)):
						coverageMoves.append(moveid_18)
			if JS.truthy(coverageMoves.size()):
				var moveid_19 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_19, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_20 = self.sample(movePool)
		counter[0] = self.addMove(moveid_20, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var _it24 = PSRandomBattlesGen6TeamsMod.MOVE_PAIRS
		var _i25 = 0
		while _i25 < _it24.size():
			var pair = _it24[_i25]
			_i25 += 1
			if ((JS.seq(moveid_20, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
			if ((JS.seq(moveid_20, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Chlorophyll") or JS.seq(_sw1, "Solar Power"):
		return (not JS.truthy(JS.getp(teamDetails, "sun")))
	elif JS.seq(_sw1, "Hydration") or JS.seq(_sw1, "Swift Swim"):
		return (not JS.truthy(JS.getp(teamDetails, "rain")))
	elif JS.seq(_sw1, "Iron Fist") or JS.seq(_sw1, "Sheer Force") or JS.seq(_sw1, "Technician"):
		return (not JS.truthy(JS.call_method(counter, "get", [JS.invoke(PSDexMod.toID, [ability])])))
	elif JS.seq(_sw1, "Overgrow"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Grass"])))
	elif JS.seq(_sw1, "Prankster"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Status"])))
	elif JS.seq(_sw1, "Rock Head"):
		return (not JS.truthy(JS.call_method(counter, "get", ["recoil"])))
	elif JS.seq(_sw1, "Sand Force") or JS.seq(_sw1, "Sand Rush"):
		return (not JS.truthy(JS.getp(teamDetails, "sand")))
	elif JS.seq(_sw1, "Swarm"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Bug"])))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null, _unused4 = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if ((JS.seq(JS.getp(species, "id"), "pangoro")) and (JS.truthy(JS.call_method(counter, "get", ["ironfist"])))):
		return "Iron Fist"
	if ((JS.seq(JS.getp(species, "id"), "tornadus")) and (JS.truthy(JS.call_method(counter, "get", ["Status"])))):
		return "Prankster"
	if ((JS.seq(JS.getp(species, "id"), "marowak")) and (JS.truthy(JS.call_method(counter, "get", ["recoil"])))):
		return "Rock Head"
	if ((JS.seq(JS.getp(species, "id"), "kingler")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))):
		return "Sheer Force"
	if ((JS.seq(JS.getp(species, "id"), "golduck")) and (JS.truthy(JS.getp(teamDetails, "rain")))):
		return "Swift Swim"
	if ((JS.seq(JS.getp(species, "id"), "roserade")) and (JS.truthy(JS.call_method(counter, "get", ["technician"])))):
		return "Technician"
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
			return JS.includes(["Chlorophyll", "Hydration", "Sand Force", "Sand Rush", "Solar Power", "Swift Swim"], a)
		var weatherAbilities = JS.filter(abilities, _f3)
		if JS.truthy(weatherAbilities.size()):
			return self.sample(weatherAbilities)
	return self.sample(abilities)

func getPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null, _unused1 = null):
	if JS.truthy(JS.getp(species, "requiredItems")):
		return self.sample(JS.getp(species, "requiredItems"))
	if (role == "AV Pivot"):
		return "Assault Vest"
	if (JS.getp(species, "name") == "Farfetch’d"):
		return "Stick"
	if (((JS.getp(species, "name") == "Latias")) or ((JS.getp(species, "name") == "Latios"))):
		return "Soul Dew"
	if (JS.getp(species, "name") == "Marowak"):
		return "Thick Club"
	if (JS.getp(species, "name") == "Pikachu"):
		return "Light Ball"
	if (((JS.getp(species, "name") == "Shedinja")) or ((JS.getp(species, "name") == "Smeargle"))):
		return "Focus Sash"
	if (JS.getp(species, "name") == "Talonflame"):
		return "Sharp Beak"
	if (((JS.getp(species, "name") == "Unfezant")) or (moves.has("focusenergy"))):
		return "Scope Lens"
	if (JS.getp(species, "name") == "Wobbuffet"):
		return "Custap Berry"
	if (JS.getp(species, "name") == "Shuckle"):
		return "Mental Herb"
	if (JS.getp(species, "name") == "Honchkrow"):
		return "Life Orb"
	if (((ability == "Harvest")) or ((ability == "Cheek Pouch"))):
		return "Sitrus Berry"
	if (JS.getp(species, "name") == "Ditto"):
		return "Choice Scarf"
	if (ability == "Poison Heal"):
		return "Toxic Orb"
	if (ability == "Speed Boost"):
		return "Life Orb"
	if JS.getp(species, "nfe"):
		return ("Choice Band" if (((JS.getp(species, "name") == "Scyther")) and ((role == "Fast Attacker"))) else "Eviolite")
	var _f1 = func(m = null):
		return moves.has(m)
	if JS.some(["healingwish", "memento", "switcheroo", "trick"], _f1):
		if (((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (role == "Wallbreaker")))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if moves.has("bellydrum"):
		return "Sitrus Berry"
	if moves.has("waterspout"):
		return "Choice Scarf"
	if ((moves.has("geomancy")) or (moves.has("skyattack"))):
		return "Power Herb"
	if moves.has("shellsmash"):
		return ("Weakness Policy" if (((ability == "Solid Rock")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) else "White Herb")
	if moves.has("psychoshift"):
		return "Flame Orb"
	if (((((((ability == "Guts")) or (moves.has("facade")))) and (not (moves.has("sleeptalk"))))) and ((not JS.seq(JS.getp(species, "id"), "stoutland")))):
		return ("Flame Orb" if (JS.getp(species, "name") == "Conkeldurr") else "Toxic Orb")
	if (ability == "Magic Guard"):
		return ("Focus Sash" if moves.has("counter") else "Life Orb")
	if ((JS.seq(JS.getp(species, "id"), "rampardos")) and ((role == "Fast Attacker"))):
		return "Choice Scarf"
	if (((ability == "Sheer Force")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))):
		return "Life Orb"
	if (ability == "Unburden"):
		return ("White Herb" if JS.seq(JS.getp(species, "id"), "hitmonlee") else "Sitrus Berry")
	if moves.has("acrobatics"):
		return ""
	if ((moves.has("lightscreen")) and (moves.has("reflect"))):
		return "Light Clay"
	if ((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and (not (JS.includes(["Hydration", "Natural Cure", "Shed Skin"], ability)))):
		return "Chesto Berry"
	if (role == "Staller"):
		return "Leftovers"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	var defensiveStatTotal = ((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))
	var scarfReqs = ((((((((((not (role == "Wallbreaker"))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) and (not (moves.has("pursuit")))))
	if ((((((moves.has("pursuit")) and (moves.has("suckerpunch")))) and (JS.truthy(JS.call_method(counter, "get", ["Dark"]))))) and (not (JS.includes(self.priorityPokemon, JS.getp(species, "id"))))):
		return "Black Glasses"
	if JS.seq(JS.call_method(counter, "get", ["Special"]), 4):
		return ("Choice Scarf" if ((((scarfReqs) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) >= 90)))) and (self.randomChance(1, 2))) else "Choice Specs")
	if ((JS.seq(JS.call_method(counter, "get", ["Special"]), 3)) and (moves.has("uturn"))):
		return "Choice Specs"
	var _f1 = func(m = null):
		return (not moves.has(m))
	if ((((JS.seq(JS.call_method(counter, "get", ["Physical"]), 4)) and ((not JS.seq(JS.getp(species, "id"), "jirachi"))))) and (JS.every(["dragontail", "fakeout", "flamecharge", "nuzzle", "rapidspin"], _f1))):
		return ("Choice Scarf" if ((((scarfReqs) and ((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)) or ((ability == "Pure Power")))) or ((ability == "Huge Power")))))) and (self.randomChance(1, 2))) else "Choice Band")
	if (((((ability == "Sturdy")) and (moves.has("explosion")))) and (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))):
		return "Custap Berry"
	if ((((types.has("Normal")) and (moves.has("fakeout")))) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Normal"])))))):
		return "Silk Scarf"
	if (((((role == "Bulky Setup")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) and (not (moves.has("swordsdance")))):
		return "Weakness Policy"
	if JS.seq(JS.getp(species, "id"), "palkia"):
		return "Lustrous Orb"
	if JS.seq(JS.getp(species, "id"), "archeops"):
		return "Expert Belt"
	var _f2 = func(m_2 = null):
		return JS.seq(role, m_2)
	if ((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) and (((JS.some(["Fast Support", "Bulky Support", "Bulky Attacker"], _f2)) or (moves.has("rapidspin"))))):
		return "Assault Vest"
	if ((moves.has("outrage")) and (JS.truthy(JS.call_method(counter, "get", ["setup"])))):
		return "Lum Berry"
	if (((((ability == "Rough Skin")) or ((((((((not JS.seq(JS.getp(species, "id"), "hooh"))) and ((ability == "Regenerator")))) and (((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) >= 180)))) and (self.randomChance(1, 2)))))) or ((((((((((((not (ability == "Regenerator"))) and (not (JS.truthy(JS.call_method(counter, "get", ["setup"])))))) and (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))) and ((self.dex.getEffectiveness("Fighting", species) < 1)))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) > 200)))) and (self.randomChance(1, 2))))):
		return "Rocky Helmet"
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if JS.some(["kingsshield", "protect", "spikyshield", "substitute"], _f3):
		return "Leftovers"
	if (((((((((((((role == "Fast Support")) or (moves.has("stickyweb")))) and (isLead))) and ((defensiveStatTotal < 255)))) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (((JS.truthy(JS.call_method(counter, "get", ["hazards"]))) or (JS.truthy(JS.call_method(counter, "get", ["setup"]))))))) and (((not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))) or ((ability == "Rock Head"))))):
		return "Focus Sash"
	if (role == "Fast Support"):
		var _f4 = func(m_4 = null):
			return (not moves.has(m_4))
		return ("Life Orb" if ((((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) >= 3)) and (JS.every(["nuzzle", "rapidspin", "uturn", "voltswitch"], _f4)))) and ((self.dex.getEffectiveness("Rock", species) < 2))) else "Leftovers")
	if not (JS.truthy(JS.call_method(counter, "get", ["Status"]))):
		return ("Expert Belt" if ((((((moves.has("uturn")) or (moves.has("voltswitch")))) and (not (JS.truthy(JS.call_method(counter, "get", ["Dragon"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["Normal"]))))) else "Life Orb")
	var _f5 = func(m_5 = null):
		return JS.seq(role, m_5)
	if ((((JS.some(["Fast Attacker", "Setup Sweeper", "Wallbreaker"], _f5)) and ((self.dex.getEffectiveness("Rock", species) < 2)))) and ((not (ability == "Sturdy")))):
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
	var baseAbilities = JS.getp(set__2, "abilities")
	var abilities = (JS.values(JS.getp(species, "abilities")) if ((JS.truthy(JS.getp(species, "battleOnly"))) and (not (JS.getp(species, "requiredAbility")))) else baseAbilities)
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	ability = self.getAbility(JSSet.new(types), moves, baseAbilities, counter, teamDetails, species)
	item = self.getPriorityItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (item == null):
		item = self.getItem(ability, types, moves, counter, teamDetails, species, isLead, preferredType, role)
	if (((item == "Leftovers")) and (types.has("Poison"))):
		item = "Black Sludge"
	var level = self.getLevel(species)
	if ((((((((not (JS.truthy(JS.call_method(counter, "get", ["Physical"])))) or ((((JS.call_method(counter, "get", ["Physical"]) <= 1)) and (((moves.has("foulplay")) or (moves.has("rapidspin")))))))) and (not (moves.has("copycat"))))) and (not (moves.has("transform"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	var hasHiddenPower = false
	var _it4 = JS.iter(moves)
	var _i5 = 0
	while _i5 < _it4.size():
		var move = _it4[_i5]
		_i5 += 1
		if move.begins_with("hiddenpower"):
			hasHiddenPower = true
	if ((hasHiddenPower) or (JS.seq(JS.getp(species, "id"), "ditto"))):
		var hpType = null
		var _it6 = JS.iter(moves)
		var _i7 = 0
		while _i7 < _it6.size():
			var move_2 = _it6[_i7]
			_i7 += 1
			if move_2.begins_with("hiddenpower"):
				hpType = JS.substr(move_2, 11)
		if JS.seq(JS.getp(species, "id"), "ditto"):
			hpType = "ice"
		if not (hpType):
			JS.throw_error(JS.error("hasHiddenPower is true, but no Hidden Power move was found.", "Error"))
			return null
		var HPivs = (JS.getp(PSRandomBattlesGen7TeamsMod.ZeroAttackHPIVs, hpType) if JS.seq(JS.getp(ivs, "atk"), 0) else JS.getp(self.dex.types.get_(hpType), "HPivs"))
		var iv = null
		for _k8 in JS.keys(HPivs):
			iv = _k8
			JS.setp(ivs, iv, JS.getp(HPivs, iv))
	var srImmunity = (ability == "Magic Guard")
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species))
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((moves.has("substitute")) and (not (JS.includes(["Black Sludge", "Leftovers"], item)))):
			if (item == "Sitrus Berry"):
				if JS.seq(JS.mod(hp, 4), 0):
					break
			else:
				if (JS.mod(hp, 4) > 0):
					break
		elif ((moves.has("bellydrum")) and ((item == "Sitrus Berry"))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		else:
			var _f9 = func(m_2 = null):
				return moves.has(m_2)
			if JS.some(["highjumpkick", "jumpkick"], _f9):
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
	var _f10 = func(m_3 = null):
		return moves.has(m_3)
	if JS.some(["gyroball", "metalburst", "trickroom"], _f10):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", ((JS.getp(ivs, "spe") - 30) if ((hasHiddenPower) and ((level < 100))) else 0))
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "role": role}

func randomFactorySet(species = null, teamData = null, tier = null):
	var id = JS.invoke(PSDexMod.toID, [JS.getp(species, "name")])
	var setList = JS.getp(JS.getp(JS.getp(self.randomOldGenFactorySets, tier), id), "sets")
	var itemsMax = {"choicespecs": 1, "choiceband": 1, "choicescarf": 1}
	var movesMax = {"rapidspin": 1, "batonpass": 1, "stealthrock": 1, "defog": 1, "spikes": 1, "toxicspikes": 1}
	var requiredMoves = {"stealthrock": "hazardSet", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var weatherAbilitiesRequire = {"hydration": "raindance", "swiftswim": "raindance", "leafguard": "sunnyday", "solarpower": "sunnyday", "chlorophyll": "sunnyday", "sandforce": "sandstorm", "sandrush": "sandstorm", "sandveil": "sandstorm", "snowcloak": "hail"}
	var weatherAbilities = ["drizzle", "drought", "snowwarning", "sandstream"]
	var effectivePool = []
	var priorityPool = []
	var _it1 = setList
	var _i2 = 0
	while _i2 < _it1.size():
		var curSet = _it1[_i2]
		_i2 += 1
		if ((self.forceMonotype) and (not (JS.includes(JS.getp(species, "types"), self.forceMonotype)))):
			continue
		var itemData = self.dex.items.get_(JS.getp(curSet, "item"))
		if ((((JS.truthy(JS.getp(teamData, "megaCount"))) and ((JS.to_num(JS.getp(teamData, "megaCount")) > 0)))) and (JS.truthy(JS.getp(itemData, "megaStone")))):
			continue
		if ((JS.truthy(JS.getp(itemsMax, JS.getp(itemData, "id")))) and ((JS.to_num(JS.getp(JS.getp(teamData, "has"), JS.getp(itemData, "id"))) >= JS.to_num(JS.getp(itemsMax, JS.getp(itemData, "id")))))):
			continue
		var abilityState = self.dex.abilities.get_(JS.getp(curSet, "ability"))
		if ((JS.getp(weatherAbilitiesRequire, JS.getp(abilityState, "id"))) and ((not JS.seq(JS.getp(teamData, "weather"), JS.getp(weatherAbilitiesRequire, JS.getp(abilityState, "id")))))):
			continue
		if ((JS.getp(teamData, "weather")) and (JS.includes(weatherAbilities, JS.getp(abilityState, "id")))):
			continue
		var reject = false
		var hasRequiredMove = false
		var curSetVariants = []
		var _it3 = JS.getp(curSet, "moves")
		var _i4 = 0
		while _i4 < _it3.size():
			var move = _it3[_i4]
			_i4 += 1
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
		effectivePool.append({"set": curSet, "moveVariants": curSetVariants})
		if hasRequiredMove:
			priorityPool.append({"set": curSet, "moveVariants": curSetVariants})
	if JS.truthy(priorityPool.size()):
		effectivePool = priorityPool
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it5 = setList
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
	var _t11 = (JS.getp(JS.getp(setData, "set"), "name") if JS.truthy(JS.getp(JS.getp(setData, "set"), "name")) else JS.getp(species, "baseSpecies"))
	var _t10 = (JS.getp(JS.getp(setData, "set"), "gender") if JS.truthy(JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	return {"name": _t11, "species": JS.getp(JS.getp(setData, "set"), "species"), "gender": (_t10 if JS.truthy(_t10) else (("M" if self.randomChance(1, 2) else "F"))), "item": (JS.getp(JS.getp(setData, "set"), "item") if JS.truthy(JS.getp(JS.getp(setData, "set"), "item")) else ""), "ability": (JS.getp(JS.getp(setData, "set"), "ability") if JS.truthy(JS.getp(JS.getp(setData, "set"), "ability")) else JS.getp(JS.getp(species, "abilities"), "0")), "shiny": (self.randomChance(1, 1024) if (JS.type_of(JS.getp(JS.getp(setData, "set"), "shiny")) == "undefined") else JS.getp(JS.getp(setData, "set"), "shiny")), "level": (self.adjustLevel if JS.truthy(self.adjustLevel) else 100), "happiness": (255 if (JS.type_of(JS.getp(JS.getp(setData, "set"), "happiness")) == "undefined") else JS.getp(JS.getp(setData, "set"), "happiness")), "evs": (JS.getp(JS.getp(setData, "set"), "evs") if JS.truthy(JS.getp(JS.getp(setData, "set"), "evs")) else {"hp": 84, "atk": 84, "def": 84, "spa": 84, "spd": 84, "spe": 84}), "ivs": (JS.getp(JS.getp(setData, "set"), "ivs") if JS.truthy(JS.getp(JS.getp(setData, "set"), "ivs")) else {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}), "nature": (JS.getp(JS.getp(setData, "set"), "nature") if JS.truthy(JS.getp(JS.getp(setData, "set"), "nature")) else "Serious"), "moves": moves}

func randomFactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = ((depth >= 12))
	if not (self.factoryTier):
		self.factoryTier = self.sample(["Uber", "OU", "UU", "RU", "NU", "PU"])
	var chosenTier = self.factoryTier
	var pokemon = []
	var pokemonPool = JS.keys(JS.getp(self.randomOldGenFactorySets, chosenTier))
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "megaCount": 0, "has": {}, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var requiredMoveFamilies = ["hazardSet", "hazardClear"]
	var requiredMoves = {"stealthrock": "hazardSet", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var weatherAbilitiesSet = {"drizzle": "raindance", "drought": "sunnyday", "snowwarning": "hail", "sandstream": "sandstorm"}
	var resistanceAbilities = {"dryskin": ["Water"], "waterabsorb": ["Water"], "stormdrain": ["Water"], "flashfire": ["Fire"], "heatproof": ["Fire"], "lightningrod": ["Electric"], "motordrive": ["Electric"], "voltabsorb": ["Electric"], "sapsipper": ["Grass"], "thickfat": ["Ice", "Fire"], "levitate": ["Ground"]}
	while ((JS.truthy(pokemonPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(self.sampleNoReplace(pokemonPool))
		if not (JS.getp(species, "exists")):
			continue
		var speciesFlags = JS.getp(JS.getp(JS.getp(self.randomOldGenFactorySets, chosenTier), JS.getp(species, "id")), "flags")
		if JS.truthy(JS.getp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"))):
			continue
		if not (JS.truthy(JS.getp(teamData, "megaCount"))):
			JS.setp(teamData, "megaCount", 0)
		if (((JS.to_num(JS.getp(teamData, "megaCount")) >= 1)) and (JS.truthy(JS.getp(speciesFlags, "megaOnly")))):
			continue
		var _t1 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t1 if JS.truthy(_t1) else 1)
		var types = JS.getp(species, "types")
		var skip = false
		var _it2 = types
		var _i3 = 0
		while _i3 < _it2.size():
			var type = _it2[_i3]
			_i3 += 1
			if (((JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type)) >= (2 * limitFactor))) and (self.randomChance(4, 5))):
				skip = true
				break
		if skip:
			continue
		var set_ = self.randomFactorySet(species, teamData, chosenTier)
		if not (JS.truthy(set_)):
			continue
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		if (((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Drizzle"))):
			typeCombo = JS.getp(set_, "ability")
		if (JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) >= limitFactor):
			continue
		pokemon.append(set_)
		var _it4 = types
		var _i5 = 0
		while _i5 < _it4.size():
			var type_2 = _it4[_i5]
			_i5 += 1
			if JS.has_key(JS.getp(teamData, "typeCount"), type_2):
				JS.setp(JS.getp(teamData, "typeCount"), type_2, JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type_2)) + 1)
			else:
				JS.setp(JS.getp(teamData, "typeCount"), type_2, 1)
		var _t6 = (JS.add(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo), 1))
		JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, (_t6 if JS.truthy(_t6) else 1))
		JS.setp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"), 1)
		var itemData = self.dex.items.get_(JS.getp(set_, "item"))
		if JS.truthy(JS.getp(itemData, "megaStone")):
			JS.setp(teamData, "megaCount", JS.to_num(JS.getp(teamData, "megaCount")) + 1)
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
			var typeName = _it9[_i10]
			_i10 += 1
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
			var type_3 = _k13
			if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), type_3)) >= 3):
				depth = depth + 1
				return self.randomFactoryTeam(side, depth)
	return pokemon

