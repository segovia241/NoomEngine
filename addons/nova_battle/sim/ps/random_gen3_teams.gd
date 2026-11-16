class_name PSRandomGen3Teams
extends PSRandomGen4Teams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen3/teams.ts (RandomGen3Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var battleHasDitto = null
var battleHasWobbuffet = null
const _CTOR_FIELDS_PSRandomGen3Teams = {"battleHasDitto": true, "battleHasWobbuffet": true, "moveEnforcementCheckers": true, "noStab": true, "randomSets": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	super(format, prng)
	self.randomSets = JS.require("data/random-battles/gen3/sets.json")
	self.noStab = PSRandomBattlesGen3TeamsMod.NO_STAB
	self.battleHasDitto = false
	self.battleHasWobbuffet = false
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null, species = null):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) and (JS.includes(["armaldo", "heracross", "parasect"], JS.getp(species, "id")))))
	var _t16 = _f1
	var _f2 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null):
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t17 = _f2
	var _f3 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Electric"])))
	var _t18 = _f3
	var _f4 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Fighting"])))
	var _t19 = _f4
	var _f5 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fire"])))
	var _t20 = _f5
	var _f6 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null, species_2 = null):
		return (((not (JS.truthy(JS.call_method(counter_6, "get", ["Flying"])))) and ((not JS.seq(JS.getp(species_2, "id"), "crobat")))))
	var _t21 = _f6
	var _f7 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Ghost"])))
	var _t22 = _f7
	var _f8 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Ground"])))
	var _t23 = _f8
	var _f9 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return (not JS.truthy(JS.call_method(counter_9, "get", ["Ice"])))
	var _t24 = _f9
	var _f10 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_3 = null):
		return (not JS.truthy(JS.call_method(counter_10, "get", ["Normal"])))
	var _t25 = _f10
	var _f11 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Poison"])))
	var _t26 = _f11
	var _f12 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null, species_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_12, "get", ["Psychic"])))) and ((JS.to_num(JS.getp(JS.getp(species_4, "baseStats"), "spa")) >= 100))))
	var _t27 = _f12
	var _f13 = func(movePool_13 = null, moves_13 = null, abilities_13 = null, types_13 = null, counter_13 = null, species_5 = null):
		return (not JS.truthy(JS.call_method(counter_13, "get", ["Rock"])))
	var _t28 = _f13
	var _f14 = func(movePool_14 = null, moves_14 = null, abilities_14 = null, types_14 = null, counter_14 = null, species_6 = null):
		return (((not (JS.truthy(JS.call_method(counter_14, "get", ["Steel"])))) and ((not JS.seq(JS.getp(species_6, "id"), "forretress")))))
	var _t29 = _f14
	var _f15 = func(movePool_15 = null, moves_15 = null, abilities_15 = null, types_15 = null, counter_15 = null, species_7 = null):
		return (not JS.truthy(JS.call_method(counter_15, "get", ["Water"])))
	self.moveEnforcementCheckers = {"Bug": _t16, "Dark": _t17, "Electric": _t18, "Fighting": _t19, "Fire": _t20, "Flying": _t21, "Ghost": _t22, "Ground": _t23, "Ice": _t24, "Normal": _t25, "Poison": _t26, "Psychic": _t27, "Rock": _t28, "Steel": _t29, "Water": _f15}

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
		var _it5 = PSRandomBattlesGen3TeamsMod.MOVE_PAIRS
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
		var _it7 = PSRandomBattlesGen3TeamsMod.MOVE_PAIRS
		var _i8 = 0
		while _i8 < _it7.size():
			var pair_2 = _it7[_i8]
			_i8 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	if JS.truthy(JS.getp(teamDetails, "rapidSpin")):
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
		if JS.includes(movePool, "aromatherapy"):
			self.fastPop(movePool, JS.index_of(movePool, "aromatherapy"))
		if JS.includes(movePool, "healbell"):
			self.fastPop(movePool, JS.index_of(movePool, "healbell"))
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			return null
	var badWithSetup = ["knockoff", "rapidspin", "toxic"]
	var statusMoves = self.cachedStatusMoves
	var incompatiblePairs = [[statusMoves, "trick"], [PSRandomBattlesGen3TeamsMod.SETUP, badWithSetup], ["rest", ["protect", "substitute"]], [["selfdestruct", "explosion"], ["destinybond", "painsplit", "rest"]], ["surf", "hydropump"], [["bodyslam", "return"], ["bodyslam", "doubleedge"]], ["fireblast", "flamethrower"], ["bulkup", "overheat"], ["endure", "substitute"]]
	var _it9 = incompatiblePairs
	var _i10 = 0
	while _i10 < _it9.size():
		var pair_3 = _it9[_i10]
		_i10 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
	var statusInflictingMoves = ["stunspore", "thunderwave", "toxic", "willowisp", "yawn"]
	if (not (role == "Staller")):
		self.incompatibleMoves(moves, movePool, statusInflictingMoves, statusInflictingMoves)

func randomMoveset(types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, preferredType = null, role = null, _unused1 = null):
	var preferredTypes = (JS.split(preferredType, ",") if preferredType else [])
	var moves = JSSet.new()
	var counter = [self.queryMoves(moves, species, preferredType, abilities)]
	self.cullMovePool(types, moves, abilities, counter[0], movePool, teamDetails, species, isLead, preferredType, role)
	if (((movePool.size() <= JS.to_num(self.maxMoveCount))) or (JS.seq(JS.getp(species, "id"), "unown"))):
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
	var _it2 = ["seismictoss", "spikes", "spore"]
	var _i3 = 0
	while _i3 < _it2.size():
		var moveid_2 = _it2[_i3]
		_i3 += 1
		if JS.includes(movePool, moveid_2):
			counter[0] = self.addMove(moveid_2, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (role.contains("Setup")):
		if ((JS.includes(movePool, "batonpass")) and (JS.includes(movePool, "substitute"))):
			counter[0] = self.addMove("substitute", moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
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
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup", "Staller"], role):
		var _f14 = func(moveid_9 = null):
			return JS.includes(PSRandomBattlesGen3TeamsMod.RECOVERY_MOVES, moveid_9)
		var recoveryMoves = JS.filter(movePool, _f14)
		if JS.truthy(recoveryMoves.size()):
			var moveid_10 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_10, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Staller"):
		var enforcedMoves = ["protect", "toxic", "wish"]
		var _it15 = enforcedMoves
		var _i16 = 0
		while _i16 < _it15.size():
			var move_5 = _it15[_i16]
			_i16 += 1
			if JS.includes(movePool, move_5):
				counter[0] = self.addMove(move_5, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if ((role.contains("Setup")) or ((role == "Berry Sweeper"))):
		var _f17 = func(moveid_11 = null):
			return JS.includes(PSRandomBattlesGen3TeamsMod.SETUP, moveid_11)
		var setupMoves = JS.filter(movePool, _f17)
		if JS.truthy(setupMoves.size()):
			var moveid_12 = self.sample(setupMoves)
			counter[0] = self.addMove(moveid_12, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if (role == "Berry Sweeper"):
		var _it18 = ["flail", "reversal"]
		var _i19 = 0
		while _i19 < _it18.size():
			var move_6 = _it18[_i19]
			_i19 += 1
			if JS.includes(movePool, move_6):
				counter[0] = self.addMove(move_6, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var hpControlMoves = []
		var _it20 = movePool
		var _i21 = 0
		while _i21 < _it20.size():
			var moveid_13 = _it20[_i21]
			_i21 += 1
			if JS.includes(["endure", "substitute"], moveid_13):
				hpControlMoves.append(moveid_13)
		if JS.truthy(hpControlMoves.size()):
			var moveid_14 = self.sample(hpControlMoves)
			counter[0] = self.addMove(moveid_14, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it22 = movePool
		var _i23 = 0
		while _i23 < _it22.size():
			var moveid_15 = _it22[_i23]
			_i23 += 1
			var move_7 = self.dex.moves.get_(moveid_15)
			if ((not (JS.includes(self.noStab, moveid_15))) and ((not (JS.getp(move_7, "category") == "Status")))):
				attackingMoves.append(moveid_15)
		if JS.truthy(attackingMoves.size()):
			var moveid_16 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_16, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	if JS.includes(["Fast Attacker", "Setup Sweeper", "Bulky Attacker", "Wallbreaker", "Berry Sweeper"], role):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it24 = movePool
			var _i25 = 0
			while _i25 < _it24.size():
				var moveid_17 = _it24[_i25]
				_i25 += 1
				var move_8 = self.dex.moves.get_(moveid_17)
				var moveType_4 = self.getMoveType(move_8, species, abilities, preferredType)
				if ((not (JS.includes(self.noStab, moveid_17))) and (((JS.truthy(JS.getp(move_8, "basePower"))) or (JS.truthy(JS.getp(move_8, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_4)):
						coverageMoves.append(moveid_17)
			if JS.truthy(coverageMoves.size()):
				var moveid_18 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_18, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		var moveid_19 = self.sample(movePool)
		counter[0] = self.addMove(moveid_19, moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
		var _it26 = PSRandomBattlesGen3TeamsMod.MOVE_PAIRS
		var _i27 = 0
		while _i27 < _it26.size():
			var pair = _it26[_i27]
			_i27 += 1
			if ((JS.seq(moveid_19, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
			if ((JS.seq(moveid_19, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	return moves

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var _sw1 = ability
	if JS.seq(_sw1, "Chlorophyll"):
		return (not JS.truthy(JS.getp(teamDetails, "sun")))
	elif JS.seq(_sw1, "Rock Head"):
		return (not JS.truthy(JS.call_method(counter, "get", ["recoil"])))
	elif JS.seq(_sw1, "Swift Swim"):
		return (not JS.truthy(JS.getp(teamDetails, "rain")))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, _unused1 = null, _unused2 = null, _unused3 = null, _unused4 = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if JS.seq(JS.getp(species, "id"), "yanma"):
		return ("Compound Eyes" if JS.truthy(JS.call_method(counter, "get", ["inaccurate"])) else "Speed Boost")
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
			return JS.includes(["Chlorophyll", "Swift Swim"], a)
		var weatherAbilities = JS.filter(abilities, _f3)
		if JS.truthy(weatherAbilities.size()):
			return self.sample(weatherAbilities)
	return self.sample(abilities)

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, preferredType = null, role = null):
	if ((JS.seq(JS.getp(species, "id"), "latias")) or (JS.seq(JS.getp(species, "id"), "latios"))):
		return "Soul Dew"
	if ((JS.seq(JS.getp(species, "id"), "linoone")) and ((role == "Setup Sweeper"))):
		return "Silk Scarf"
	if JS.seq(JS.getp(species, "id"), "marowak"):
		return "Thick Club"
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if JS.seq(JS.getp(species, "id"), "unown"):
		return ("Choice Band" if JS.truthy(JS.call_method(counter, "get", ["Physical"])) else "Twisted Spoon")
	if ((JS.seq(JS.getp(species, "id"), "deoxys")) or (JS.seq(JS.getp(species, "id"), "deoxysattack"))):
		return "White Herb"
	if moves.has("trick"):
		return "Choice Band"
	if (JS.call_method(counter, "get", ["Physical"]) >= 4):
		return "Choice Band"
	if (((JS.call_method(counter, "get", ["Physical"]) >= 3)) and (((moves.has("batonpass")) or ((((role == "Wallbreaker")) and (JS.truthy(JS.call_method(counter, "get", ["Special"])))))))):
		return "Choice Band"
	if JS.seq(JS.getp(species, "id"), "shedinja"):
		return "Lum Berry"
	if ((((((moves.has("dragondance")) and ((not (ability == "Natural Cure"))))) and (not (moves.has("healbell"))))) and (not (moves.has("substitute")))):
		return "Lum Berry"
	if moves.has("bellydrum"):
		return ("Salac Berry" if moves.has("substitute") else "Lum Berry")
	if ((moves.has("raindance")) and ((JS.call_method(counter, "get", ["Special"]) >= 3))):
		return "Petaya Berry"
	if (role == "Berry Sweeper"):
		if moves.has("endure"):
			return "Salac Berry"
		if ((moves.has("flail")) or (moves.has("reversal"))):
			return ("Liechi Berry" if (JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 90) else "Salac Berry")
		if ((moves.has("substitute")) and ((JS.call_method(counter, "get", ["Physical"]) >= 3))):
			return "Liechi Berry"
		if ((moves.has("substitute")) and ((JS.call_method(counter, "get", ["Special"]) >= 3))):
			return "Petaya Berry"
	if JS.seq(JS.getp(species, "id"), "farfetchd"):
		return "Stick"
	var salacReqs = (((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 100)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))
	if ((((moves.has("swordsdance")) and (moves.has("substitute")))) and (JS.seq(JS.call_method(counter, "get", ["Status"]), 2))):
		if salacReqs:
			return "Salac Berry"
		if (((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) > 100)) and ((JS.call_method(counter, "get", ["Physical"]) >= 2))):
			return "Liechi Berry"
	if ((moves.has("swordsdance")) and (JS.seq(JS.call_method(counter, "get", ["Status"]), 1))):
		if salacReqs:
			return "Salac Berry"
		if (JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) > 100):
			return ("Liechi Berry" if (((JS.call_method(counter, "get", ["Physical"]) >= 3)) and (self.randomChance(1, 2))) else "Lum Berry")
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
	var set_ = self.sampleIfArray(sets)
	var role = JS.getp(set_, "role")
	var movePool = JS.array_from(JS.getp(set_, "movepool"))
	var preferredTypes = JS.getp(set_, "preferredTypes")
	var preferredType = (JS.join(preferredTypes) if JS.truthy(preferredTypes) else "")
	var ability = ""
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities = JS.getp(set_, "abilities")
	var moves = self.randomMoveset(types, abilities, teamDetails, species, isLead, movePool, preferredType, role)
	var counter = self.queryMoves(moves, species, preferredType, abilities)
	ability = self.getAbility(JSSet.new(types), moves, abilities, counter, teamDetails, species)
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
		var HPivs = JS.getp(self.dex.types.get_(hpType), "HPivs")
		var iv = null
		for _k5 in JS.keys(HPivs):
			iv = _k5
			JS.setp(ivs, iv, JS.getp(HPivs, iv))
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		var _f6 = func(m = null):
			return moves.has(m)
		if ((moves.has("substitute")) and (JS.some(["flail", "reversal"], _f6))):
			if (JS.mod(hp, 4) > 0):
				break
		elif ((moves.has("substitute")) and ((((((item == "Salac Berry")) or ((item == "Petaya Berry")))) or ((item == "Liechi Berry"))))):
			if JS.seq(JS.mod(hp, 4), 0):
				break
		elif moves.has("bellydrum"):
			if (JS.mod(hp, 2) > 0):
				break
		else:
			break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	if ((((not (JS.truthy(JS.call_method(counter, "get", ["Physical"])))) and (not (moves.has("transform"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", ((((JS.getp(ivs, "atk") if JS.truthy(JS.getp(ivs, "atk")) else 31)) - 28) if hasHiddenPower else 0))
	var hp_2 = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
	var _f7 = func(m_2 = null):
		return moves.has(m_2)
	if ((moves.has("substitute")) and (JS.some(["endeavor", "flail", "reversal"], _f7))):
		if JS.seq(JS.mod(hp_2, 4), 0):
			JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	elif ((moves.has("substitute")) and ((((((item == "Salac Berry")) or ((item == "Petaya Berry")))) or ((item == "Liechi Berry"))))):
		while (JS.mod(hp_2, 4) > 0):
			JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
			hp_2 = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": JS.getp(species, "gender"), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item, "role": role}

func getPokemonCompatibility(species = null, pokemon = null, _unused1 = null):
	var reversalUsers = ["raticate", "primeape", "hitmonlee", "furret", "yanma", "heracross", "blaziken", "medicham"]
	var flailUsers = ["dodrio", "farfetchd"]
	var incompatibilityList = [["shedinja", "tyranitar"], [([] + JS.iter(flailUsers) + JS.iter(reversalUsers)), "tyranitar"]]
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
	var typePool = self.dex.types.names()
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var baseFormes = {}
	var typeCount = {}
	var typeWeaknesses = {}
	var typeDoubleWeaknesses = {}
	var teamDetails = {}
	var numMaxLevelPokemon = 0
	var pokemonList = JS.keys(self.randomSets)
	var _t1 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t1, 0)
	var baseSpeciesPool = JS.getp(_t1, 1)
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
		if (((JS.getp(species, "name") == "Wobbuffet")) and (self.battleHasWobbuffet)):
			continue
		if (((((JS.to_num(self.dex.gen) < 3)) and ((JS.getp(species, "name") == "Ditto")))) and (self.battleHasDitto)):
			continue
		var types = JS.getp(species, "types")
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var _t2 = JS.round_(JS.div(self.maxTeamSize, 6))
			var limitFactor = (_t2 if JS.truthy(_t2) else 1)
			var skip = false
			var _it3 = types
			var _i4 = 0
			while _i4 < _it3.size():
				var typeName = _it3[_i4]
				_i4 += 1
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				continue
			var _it5 = self.dex.types.names()
			var _i6 = 0
			while _i6 < _it5.size():
				var typeName_2 = _it5[_i6]
				_i6 += 1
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
			if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
				continue
			if not (self.getPokemonCompatibility(species, pokemon)):
				continue
		var set_ = null
		if JS.truthy(leadsRemaining):
			if JS.includes(PSRandomBattlesGen3TeamsMod.NO_LEAD_POKEMON, JS.getp(species, "id")):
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
		var _it7 = types
		var _i8 = 0
		while _i8 < _it7.size():
			var typeName_3 = _it7[_i8]
			_i8 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		var _it9 = self.dex.types.names()
		var _i10 = 0
		while _i10 < _it9.size():
			var typeName_4 = _it9[_i10]
			_i10 += 1
			if (self.dex.getEffectiveness(typeName_4, species) > 0):
				JS.setp(typeWeaknesses, typeName_4, JS.to_num(JS.getp(typeWeaknesses, typeName_4)) + 1)
			if (self.dex.getEffectiveness(typeName_4, species) > 1):
				JS.setp(typeDoubleWeaknesses, typeName_4, JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_4)) + 1)
		if JS.seq(JS.getp(set_, "level"), 100):
			numMaxLevelPokemon = numMaxLevelPokemon + 1
		if (((JS.getp(set_, "ability") == "Drizzle")) or (JS.includes(JS.getp(set_, "moves"), "raindance"))):
			JS.setp(teamDetails, "rain", 1)
		if (((JS.getp(set_, "ability") == "Drought")) or (JS.includes(JS.getp(set_, "moves"), "sunnyday"))):
			JS.setp(teamDetails, "sun", 1)
		if (JS.getp(set_, "ability") == "Sand Stream"):
			JS.setp(teamDetails, "sand", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "aromatherapy")) or (JS.includes(JS.getp(set_, "moves"), "healbell"))):
			JS.setp(teamDetails, "statusCure", 1)
		if JS.includes(JS.getp(set_, "moves"), "spikes"):
			JS.setp(teamDetails, "spikes", 1)
		if JS.includes(JS.getp(set_, "moves"), "rapidspin"):
			JS.setp(teamDetails, "rapidSpin", 1)
		if JS.seq(JS.getp(species, "id"), "wobbuffet"):
			self.battleHasWobbuffet = true
		if JS.seq(JS.getp(species, "id"), "ditto"):
			self.battleHasDitto = true
	if (((((((pokemon.size() < JS.to_num(self.maxTeamSize))) and (not (isMonotype)))) and (not (self.forceMonotype)))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

