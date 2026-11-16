class_name PSRandomTeams
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen9/teams.ts (RandomTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var dex = null
var gen = null
var factoryTier = null
var format = null
var prng = null
var noStab = null
var priorityPokemon = null
var maxTeamSize = null
var adjustLevel = null
var maxMoveCount = null
var forceMonotype = null
var forceTeraType = null
var moveEnforcementCheckers = null
var poolsCacheKey = null
var cachedPool = null
var cachedSpeciesPool = null
var cachedStatusMoves = null
var randomSets = null
var randomDoublesSets = null
var randomFactorySets = null
var randomBSSFactorySets = null
var randomDraftFactoryMatchups = null
var rdfMatchupIndex = null
var rdfMatchupSide = null
var random1v1FactorySets = null
const _CTOR_FIELDS_PSRandomTeams = {"adjustLevel": true, "cachedPool": true, "cachedSpeciesPool": true, "cachedStatusMoves": true, "dex": true, "factoryTier": true, "forceMonotype": true, "forceTeraType": true, "format": true, "gen": true, "maxMoveCount": true, "maxTeamSize": true, "moveEnforcementCheckers": true, "noStab": true, "poolsCacheKey": true, "priorityPokemon": true, "prng": true, "random1v1FactorySets": true, "randomBSSFactorySets": true, "randomDoublesSets": true, "randomDraftFactoryMatchups": true, "randomFactorySets": true, "randomSets": true, "rdfMatchupIndex": true, "rdfMatchupSide": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	self.randomSets = JS.require("data/random-battles/gen9/sets.json")
	self.randomDoublesSets = JS.require("data/random-battles/gen9/doubles-sets.json")
	self.randomFactorySets = JS.require("data/random-battles/gen9/factory-sets.json")
	self.randomBSSFactorySets = JS.require("data/random-battles/gen9/bss-factory-sets.json")
	self.randomDraftFactoryMatchups = JS.getp(JS.require("data/random-battles/gen9/draft-factory-matchups.json"), "matchups")
	self.rdfMatchupIndex = -1
	self.rdfMatchupSide = -1
	self.random1v1FactorySets = JS.require("data/random-battles/gen9/1v1-factory-sets.json")
	format = PSDexMod.Dex.formats.get_(format)
	self.dex = PSDexMod.Dex.forFormat(format)
	self.gen = self.dex.gen
	self.noStab = PSRandomBattlesGen9TeamsMod.NO_STAB
	self.priorityPokemon = PSRandomBattlesGen9TeamsMod.PRIORITY_POKEMON
	var ruleTable = PSDexMod.Dex.formats.getRuleTable(format)
	self.maxTeamSize = ruleTable.maxTeamSize
	self.adjustLevel = ruleTable.adjustLevel
	self.maxMoveCount = ruleTable.maxMoveCount
	var forceMonotype = ruleTable.valueRules.get_("forcemonotype")
	self.forceMonotype = (JS.getp(self.dex.types.get_(forceMonotype), "name") if ((forceMonotype) and (JS.getp(self.dex.types.get_(forceMonotype), "exists"))) else null)
	var forceTeraType = ruleTable.valueRules.get_("forceteratype")
	self.forceTeraType = (JS.getp(self.dex.types.get_(forceTeraType), "name") if ((forceTeraType) and (JS.getp(self.dex.types.get_(forceTeraType), "exists"))) else null)
	self.factoryTier = ""
	self.format = format
	self.prng = PSPRNG.get_(prng)
	var _f2 = func(movePool = null, moves = null, abilities = null, types = null, counter = null):
		var _f1 = func(m = null):
			return JS.includes(movePool, m)
		return (((JS.some(["megahorn", "xscissor"], _f1)) or (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) and (((types.has("Electric")) or (types.has("Psychic"))))))))
	var _t21 = _f2
	var _f3 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null, species = null, teamDetails = null, isLead = null, isDoubles = null, teraType = null, role = null):
		if (((((JS.call_method(counter_2, "get", ["Dark"]) < 2)) and (JS.includes(self.priorityPokemon, JS.getp(species, "id"))))) and ((role == "Wallbreaker"))):
			return true
		return (not JS.truthy(JS.call_method(counter_2, "get", ["Dark"])))
	var _t22 = _f3
	var _f4 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null):
		return (not JS.truthy(JS.call_method(counter_3, "get", ["Dragon"])))
	var _t23 = _f4
	var _f5 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (not JS.truthy(JS.call_method(counter_4, "get", ["Electric"])))
	var _t24 = _f5
	var _f6 = func(movePool_5 = null, moves_5 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		return (not JS.truthy(JS.call_method(counter_5, "get", ["Fairy"])))
	var _t25 = _f6
	var _f7 = func(movePool_6 = null, moves_6 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (not JS.truthy(JS.call_method(counter_6, "get", ["Fighting"])))
	var _t26 = _f7
	var _f8 = func(movePool_7 = null, moves_7 = null, abilities_7 = null, types_7 = null, counter_7 = null, species_2 = null):
		return (not JS.truthy(JS.call_method(counter_7, "get", ["Fire"])))
	var _t27 = _f8
	var _f9 = func(movePool_8 = null, moves_8 = null, abilities_8 = null, types_8 = null, counter_8 = null):
		return (not JS.truthy(JS.call_method(counter_8, "get", ["Flying"])))
	var _t28 = _f9
	var _f10 = func(movePool_9 = null, moves_9 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return (not JS.truthy(JS.call_method(counter_9, "get", ["Ghost"])))
	var _t29 = _f10
	var _f11 = func(movePool_10 = null, moves_10 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_3 = null):
		return (((not (JS.truthy(JS.call_method(counter_10, "get", ["Grass"])))) and (((((((JS.includes(movePool_10, "leafstorm")) or ((JS.to_num(JS.getp(JS.getp(species_3, "baseStats"), "atk")) >= 100)))) or (types_10.has("Electric")))) or (JS.includes(abilities_10, "Seed Sower"))))))
	var _t30 = _f11
	var _f12 = func(movePool_11 = null, moves_11 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		return (not JS.truthy(JS.call_method(counter_11, "get", ["Ground"])))
	var _t31 = _f12
	var _f13 = func(movePool_12 = null, moves_12 = null, abilities_12 = null, types_12 = null, counter_12 = null):
		return (((((JS.includes(movePool_12, "freezedry")) or (JS.includes(movePool_12, "blizzard")))) or (not (JS.truthy(JS.call_method(counter_12, "get", ["Ice"]))))))
	var _t32 = _f13
	var _f14 = func(movePool_13 = null, moves_13 = null, types_13 = null, counter_13 = null):
		return (((JS.includes(movePool_13, "boomburst")) or (JS.includes(movePool_13, "hypervoice"))))
	var _t33 = _f14
	var _f15 = func(movePool_14 = null, moves_14 = null, abilities_13 = null, types_14 = null, counter_14 = null):
		if types_14.has("Ground"):
			return false
		return (not JS.truthy(JS.call_method(counter_14, "get", ["Poison"])))
	var _t34 = _f15
	var _f17 = func(movePool_15 = null, moves_15 = null, abilities_14 = null, types_15 = null, counter_15 = null, species_4 = null, teamDetails_2 = null, isLead_2 = null, isDoubles_2 = null):
		if ((((isDoubles_2) or (JS.seq(JS.getp(species_4, "id"), "bruxish")))) and (JS.includes(movePool_15, "psychicfangs"))):
			return true
		if ((JS.seq(JS.getp(species_4, "id"), "hoopaunbound")) and (JS.includes(movePool_15, "psychic"))):
			return true
		var _f16 = func(m_2 = null):
			return types_15.has(m_2)
		if JS.some(["Dark", "Steel", "Water"], _f16):
			return false
		return (not JS.truthy(JS.call_method(counter_15, "get", ["Psychic"])))
	var _t35 = _f17
	var _f18 = func(movePool_16 = null, moves_16 = null, abilities_15 = null, types_16 = null, counter_16 = null, species_5 = null):
		return ((not (JS.truthy(JS.call_method(counter_16, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_5, "baseStats"), "atk")) >= 80)))
	var _t36 = _f18
	var _f19 = func(movePool_17 = null, moves_17 = null, abilities_16 = null, types_17 = null, counter_17 = null, species_6 = null, teamDetails_3 = null, isLead_3 = null, isDoubles_3 = null):
		return (((not (JS.truthy(JS.call_method(counter_17, "get", ["Steel"])))) and (((((((isDoubles_3) or ((JS.to_num(JS.getp(JS.getp(species_6, "baseStats"), "atk")) >= 90)))) or (JS.includes(movePool_17, "gigatonhammer")))) or (JS.includes(movePool_17, "makeitrain"))))))
	var _t37 = _f19
	var _f20 = func(movePool_18 = null, moves_18 = null, abilities_17 = null, types_18 = null, counter_18 = null, species_7 = null, teamDetails_4 = null, isLead_4 = null, isDoubles_4 = null):
		return (((not (JS.truthy(JS.call_method(counter_18, "get", ["Water"])))) and (((not (types_18.has("Ground"))) or (isDoubles_4)))))
	self.moveEnforcementCheckers = {"Bug": _t21, "Dark": _t22, "Dragon": _t23, "Electric": _t24, "Fairy": _t25, "Fighting": _t26, "Fire": _t27, "Flying": _t28, "Ghost": _t29, "Grass": _t30, "Ground": _t31, "Ice": _t32, "Normal": _t33, "Poison": _t34, "Psychic": _t35, "Rock": _t36, "Steel": _t37, "Water": _f20}
	self.poolsCacheKey = null
	self.cachedPool = null
	self.cachedSpeciesPool = null
	var _f38 = func(move = null):
		return (JS.getp(move, "category") == "Status")
	var _f39 = func(move_2 = null):
		return JS.getp(move_2, "id")
	self.cachedStatusMoves = JS.map(JS.filter(self.dex.moves.all(), _f38), _f39)

func setSeed(prng = null):
	self.prng = PSPRNG.get_(prng)

func getTeam(options = null):
	if options == null:
		options = JS.NULL
	var generatorName = ((JS.getp(self.format, "team") + "Team") if (((JS.type_of(JS.getp(self.format, "team")) == "string")) and (JS.getp(self.format, "team").begins_with("random"))) else "")
	return JS.call_method(self, JS.key((generatorName if (generatorName) else "randomTeam")), [options])

func randomChance(numerator = null, denominator = null):
	return JS.call_method(self.prng, "randomChance", [numerator, denominator])

func sample(items = null):
	return JS.call_method(self.prng, "sample", [items])

func sampleIfArray(item = null):
	if (item is Array):
		return self.sample(item)
	return item

func random(m = null, n = null):
	return JS.call_method(self.prng, "random", [m, n])

func fastPop(list = null, index = null):
	var length = list.size()
	if (((index < 0)) or ((index >= list.size()))):
		JS.throw_error(JS.error(("Index " + JS.string(index) + " out of bounds for given array"), "Error"))
		return null
	var element = JS.getp(list, index)
	JS.setp(list, index, JS.getp(list, (length - 1)))
	list.pop_back()
	return element

func sampleNoReplace(list = null):
	var length = list.size()
	if JS.seq(length, 0):
		return JS.NULL
	var index = self.random(length)
	return self.fastPop(list, index)

func multipleSamplesNoReplace(list = null, n = null):
	var samples = []
	while (((samples.size() < n)) and (JS.truthy(list.size()))):
		samples.append(self.sampleNoReplace(list))
	return samples

func hasDirectCustomBanlistChanges():
	if (null if JS.nullish(JS.getp(self.format, "ruleTable")) else JS.call_method(JS.getp(self.format, "ruleTable"), "has", ["+tag:cap"])):
		return false
	if JS.truthy(JS.getp(self.format, "banlist").size()):
		if (((not (JS.getp(JS.getp(self.format, "banlist"), 0) == "Nonexistent"))) or ((JS.getp(self.format, "banlist").size() > 1))):
			return true
	if ((JS.truthy(JS.getp(self.format, "restricted").size())) or (JS.truthy(JS.getp(self.format, "unbanlist").size()))):
		return true
	if not (JS.truthy(JS.getp(self.format, "customRules"))):
		return false
	var _it1 = JS.getp(self.format, "customRules")
	var _i2 = 0
	while _i2 < _it1.size():
		var rule = _it1[_i2]
		_i2 += 1
		var _it3 = ["-", "+", "*"]
		var _i4 = 0
		while _i4 < _it3.size():
			var banlistOperator = _it3[_i4]
			_i4 += 1
			if rule.begins_with(banlistOperator):
				return true
	return false

func enforceNoDirectCustomBanlistChanges():
	if self.hasDirectCustomBanlistChanges():
		JS.throw_error(JS.error(("Custom bans are not currently supported in " + JS.getp(self.format, "name") + "."), "Error"))
		return null

func enforceNoDirectComplexBans():
	if not (JS.truthy(JS.getp(self.format, "customRules"))):
		return false
	var _it1 = JS.getp(self.format, "customRules")
	var _i2 = 0
	while _i2 < _it1.size():
		var rule = _it1[_i2]
		_i2 += 1
		if ((rule.contains("+")) and (not (rule.begins_with("+")))):
			JS.throw_error(JS.error(("Complex bans are not currently supported in " + JS.getp(self.format, "name") + "."), "Error"))
			return null

func enforceCustomPoolSizeNoComplexBans(effectTypeName = null, basicEffectPool = null, requiredCount = null, requiredCountExplanation = null):
	if (basicEffectPool.size() >= requiredCount):
		return null
	JS.throw_error(JS.error(("Legal " + effectTypeName + " count is insufficient to support " + requiredCountExplanation + " (" + JS.string(basicEffectPool.size()) + " / " + JS.string(requiredCount) + ")."), "Error"))
	return null

func queryMoves(moves = null, species = null, teraType = null, abilities = null):
	var counter = PSMoveCounter.new()
	var types = JSSet.new(JS.getp(species, "types"))
	if not (JS.truthy((null if JS.nullish(moves) else moves.size))):
		return counter
	var categories = {"Physical": 0, "Special": 0, "Status": 0}
	var _it1 = JS.iter(moves)
	var _i2 = 0
	while _i2 < _it1.size():
		var moveid = _it1[_i2]
		_i2 += 1
		var move = self.dex.moves.get_(moveid)
		if ((JS.seq(self.gen, 5)) and ((moveid == "naturepower"))):
			move = self.dex.moves.get_("earthquake")
		if (((JS.to_num(self.gen) > 5)) and ((moveid == "naturepower"))):
			move = self.dex.moves.get_("triattack")
		var moveType = self.getMoveType(move, species, abilities, teraType)
		if ((JS.truthy(JS.getp(move, "damage"))) or (JS.truthy(JS.getp(move, "damageCallback")))):
			JS.call_method(counter, "add", ["damage"])
			counter.damagingMoves.add(move)
		else:
			JS.setp(categories, JS.getp(move, "category"), JS.to_num(JS.getp(categories, JS.getp(move, "category"))) + 1)
		if (((moveid == "lowkick")) or (((((JS.truthy(JS.getp(move, "basePower"))) and ((JS.to_num(JS.getp(move, "basePower")) <= 60)))) and (not (JS.includes(["nuzzle", "rapidspin"], moveid)))))):
			JS.call_method(counter, "add", ["technician"])
		if ((((JS.truthy(JS.getp(move, "multihit"))) and ((JS.getp(move, "multihit") is Array)))) and (JS.seq(JS.getp(JS.getp(move, "multihit"), 1), 5))):
			JS.call_method(counter, "add", ["skilllink"])
		if ((JS.truthy(JS.getp(move, "recoil"))) or (JS.getp(move, "hasCrashDamage"))):
			JS.call_method(counter, "add", ["recoil"])
		if JS.truthy(JS.getp(move, "drain")):
			JS.call_method(counter, "add", ["drain"])
		if ((JS.truthy(JS.getp(move, "basePower"))) or (JS.truthy(JS.getp(move, "basePowerCallback")))):
			counter.basePowerMoves.add(move)
			if ((not (JS.includes(self.noStab, moveid))) or (((JS.includes(self.priorityPokemon, JS.getp(species, "id"))) and ((JS.to_num(JS.getp(move, "priority")) > 0))))):
				JS.call_method(counter, "add", [moveType])
				if types.has(moveType):
					JS.call_method(counter, "add", ["stab"])
				if JS.seq(teraType, moveType):
					JS.call_method(counter, "add", ["stabtera"])
				counter.damagingMoves.add(move)
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "bite")):
				JS.call_method(counter, "add", ["strongjaw"])
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
				JS.call_method(counter, "add", ["ironfist"])
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
				JS.call_method(counter, "add", ["sound"])
			if (((JS.to_num(JS.getp(move, "priority")) > 0)) or ((((moveid == "grassyglide")) and (JS.includes(abilities, "Grassy Surge"))))):
				JS.call_method(counter, "add", ["priority"])
		if ((JS.truthy(JS.getp(move, "secondary"))) or (JS.getp(move, "hasSheerForceBoost"))):
			JS.call_method(counter, "add", ["sheerforce"])
		if ((((JS.truthy(JS.getp(move, "accuracy"))) and ((not JS.seq(JS.getp(move, "accuracy"), true))))) and ((JS.to_num(JS.getp(move, "accuracy")) < 90))):
			JS.call_method(counter, "add", ["inaccurate"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.RECOVERY_MOVES, moveid):
			JS.call_method(counter, "add", ["recovery"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.CONTRARY_MOVES, moveid):
			JS.call_method(counter, "add", ["contrary"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.PHYSICAL_SETUP, moveid):
			JS.call_method(counter, "add", ["physicalsetup"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.SPECIAL_SETUP, moveid):
			JS.call_method(counter, "add", ["specialsetup"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.MIXED_SETUP, moveid):
			JS.call_method(counter, "add", ["mixedsetup"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.SPEED_SETUP, moveid):
			JS.call_method(counter, "add", ["speedsetup"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.SPEED_CONTROL, moveid):
			JS.call_method(counter, "add", ["speedcontrol"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.SETUP, moveid):
			JS.call_method(counter, "add", ["setup"])
		if JS.includes(PSRandomBattlesGen9TeamsMod.HAZARDS, moveid):
			JS.call_method(counter, "add", ["hazards"])
	JS.call_method(counter, "set", ["Physical", JS.floor_(JS.getp(categories, "Physical"))])
	JS.call_method(counter, "set", ["Special", JS.floor_(JS.getp(categories, "Special"))])
	JS.call_method(counter, "set", ["Status", JS.getp(categories, "Status")])
	return counter

func cullMovePool(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null, isDoubles = null):
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	if JS.seq(moves.size, (self.maxMoveCount - 2)):
		var unpairedMoves = ([] + JS.iter(movePool))
		var _it1 = PSRandomBattlesGen9TeamsMod.MOVE_PAIRS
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
		var _it3 = PSRandomBattlesGen9TeamsMod.MOVE_PAIRS
		var _i4 = 0
		while _i4 < _it3.size():
			var pair_2 = _it3[_i4]
			_i4 += 1
			if ((JS.includes(movePool, JS.getp(pair_2, 0))) and (JS.includes(movePool, JS.getp(pair_2, 1)))):
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 0)))
				self.fastPop(movePool, JS.index_of(movePool, JS.getp(pair_2, 1)))
	var statusMoves = self.cachedStatusMoves
	if JS.truthy(JS.getp(teamDetails, "screens")):
		if ((JS.includes(movePool, "auroraveil")) and (not (isDoubles))):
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
		var doublesIncompatiblePairs = [[PSRandomBattlesGen9TeamsMod.SPEED_CONTROL, PSRandomBattlesGen9TeamsMod.SPEED_CONTROL], [PSRandomBattlesGen9TeamsMod.HAZARDS, PSRandomBattlesGen9TeamsMod.HAZARDS], ["rockslide", "stoneedge"], [PSRandomBattlesGen9TeamsMod.SETUP, ["fakeout", "helpinghand"]], [PSRandomBattlesGen9TeamsMod.PROTECT_MOVES, "wideguard"], [["fierydance", "fireblast"], "heatwave"], ["dazzlinggleam", ["fleurcannon", "moonblast"]], ["poisongas", ["toxicspikes", "willowisp"]], [PSRandomBattlesGen9TeamsMod.RECOVERY_MOVES, ["healpulse", "lifedew"]], ["healpulse", "lifedew"], ["haze", "icywind"], [["hydropump", "muddywater"], ["muddywater", "scald", "weatherball"]], ["disable", "encore"], ["freezedry", "icebeam"], ["energyball", "leafstorm"], ["earthpower", "sandsearstorm"], [PSRandomBattlesGen9TeamsMod.PROTECT_MOVES, PSRandomBattlesGen9TeamsMod.PROTECT_MOVES], ["coaching", ["helpinghand", "howl", "pollenpuff"]]]
		var _it5 = doublesIncompatiblePairs
		var _i6 = 0
		while _i6 < _it5.size():
			var pair_3 = _it5[_i6]
			_i6 += 1
			self.incompatibleMoves(moves, movePool, JS.getp(pair_3, 0), JS.getp(pair_3, 1))
		if (not (role == "Offensive Protect")):
			self.incompatibleMoves(moves, movePool, PSRandomBattlesGen9TeamsMod.PROTECT_MOVES, ["flipturn", "uturn"])
	var incompatiblePairs = [[statusMoves, ["healingwish", "switcheroo", "trick"]], [PSRandomBattlesGen9TeamsMod.SETUP, PSRandomBattlesGen9TeamsMod.PIVOT_MOVES], [PSRandomBattlesGen9TeamsMod.SETUP, PSRandomBattlesGen9TeamsMod.HAZARDS], [PSRandomBattlesGen9TeamsMod.SETUP, ["defog", "nuzzle", "toxic", "yawn", "haze"]], [PSRandomBattlesGen9TeamsMod.PHYSICAL_SETUP, PSRandomBattlesGen9TeamsMod.PHYSICAL_SETUP], ["substitute", PSRandomBattlesGen9TeamsMod.PIVOT_MOVES], [PSRandomBattlesGen9TeamsMod.SPEED_SETUP, ["aquajet", "rest", "trickroom"]], ["curse", ["irondefense", "rapidspin"]], ["dragondance", "dracometeor"], ["yawn", "roar"], ["trick", "uturn"], [["psychic", "psychicnoise"], ["psyshock", "psychicnoise"]], ["surf", "hydropump"], ["liquidation", "wavecrash"], ["aquajet", "flipturn"], ["gigadrain", "leafstorm"], ["powerwhip", "hornleech"], ["airslash", "hurricane"], ["knockoff", "foulplay"], ["throatchop", ["crunch", "lashout"]], ["doubleedge", ["bodyslam", "headbutt"]], [["fireblast", "magmastorm"], ["fierydance", "flamethrower", "lavaplume"]], ["thunderpunch", "wildcharge"], ["thunderbolt", "discharge"], ["gunkshot", ["direclaw", "poisonjab", "sludgebomb"]], ["aurasphere", "focusblast"], ["closecombat", "drainpunch"], [["dragonpulse", "spacialrend"], "dracometeor"], ["dragonclaw", "outrage"], ["heavyslam", "flashcannon"], ["alluringvoice", "dazzlinggleam"], ["taunt", "disable"], [["thunderwave", "toxic"], ["thunderwave", "willowisp"]], [["thunderwave", "toxic", "willowisp"], "toxicspikes"], ["nastyplot", ["rockslide", "knockoff"]], ["switcheroo", "fakeout"], ["toxic", "clearsmog"], ["healbell", "stealthrock"], ["mirrorcoat", ["hydropump", "bodypress"]]]
	var _it7 = incompatiblePairs
	var _i8 = 0
	while _i8 < _it7.size():
		var pair_4 = _it7[_i8]
		_i8 += 1
		self.incompatibleMoves(moves, movePool, JS.getp(pair_4, 0), JS.getp(pair_4, 1))
	if not (types.has("Ice")):
		self.incompatibleMoves(moves, movePool, "icebeam", "icywind")
	if not (isDoubles):
		self.incompatibleMoves(moves, movePool, "taunt", "encore")
	if ((not (types.has("Dark"))) and ((not (teraType == "Dark")))):
		self.incompatibleMoves(moves, movePool, "knockoff", "suckerpunch")
	if not (JS.includes(abilities, "Prankster")):
		self.incompatibleMoves(moves, movePool, "thunderwave", "yawn")
	if JS.seq(JS.getp(species, "id"), "barraskewda"):
		self.incompatibleMoves(moves, movePool, ["psychicfangs", "throatchop"], ["poisonjab", "throatchop"])
	if JS.seq(JS.getp(species, "id"), "quagsire"):
		self.incompatibleMoves(moves, movePool, "spikes", "icebeam")
	if JS.seq(JS.getp(species, "id"), "cyclizar"):
		self.incompatibleMoves(moves, movePool, "taunt", "knockoff")
	if JS.seq(JS.getp(species, "id"), "coalossal"):
		self.incompatibleMoves(moves, movePool, "flamethrower", "overheat")

func incompatibleMoves(moves = null, movePool = null, movesA = null, movesB = null):
	var moveArrayA = (movesA if (movesA is Array) else [movesA])
	var moveArrayB = (movesB if (movesB is Array) else [movesB])
	if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
		return null
	var _it1 = JS.iter(moves)
	var _i2 = 0
	while _i2 < _it1.size():
		var moveid1 = _it1[_i2]
		_i2 += 1
		if JS.includes(moveArrayB, moveid1):
			var _it3 = moveArrayA
			var _i4 = 0
			while _i4 < _it3.size():
				var moveid2 = _it3[_i4]
				_i4 += 1
				if (((not JS.seq(moveid1, moveid2))) and (JS.includes(movePool, moveid2))):
					self.fastPop(movePool, JS.index_of(movePool, moveid2))
					if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
						return null
		if JS.includes(moveArrayA, moveid1):
			var _it5 = moveArrayB
			var _i6 = 0
			while _i6 < _it5.size():
				var moveid2_2 = _it5[_i6]
				_i6 += 1
				if (((not JS.seq(moveid1, moveid2_2))) and (JS.includes(movePool, moveid2_2))):
					self.fastPop(movePool, JS.index_of(movePool, moveid2_2))
					if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
						return null

func addMove(move = null, moves = null, types = null, abilities = null, teamDetails = null, species = null, isLead = null, movePool = null, teraType = null, role = null, isDoubles = null):
	if isDoubles == null:
		isDoubles = false
	moves.add(move)
	self.fastPop(movePool, JS.index_of(movePool, move))
	var counter = self.queryMoves(moves, species, teraType, abilities)
	self.cullMovePool(types, moves, abilities, counter, movePool, teamDetails, species, isLead, teraType, role, isDoubles)
	return counter

func getMoveType(move = null, species = null, abilities = null, teraType = null):
	if JS.seq(JS.getp(move, "id"), "terablast"):
		return teraType
	if JS.includes(["judgment", "multiattack", "revelationdance"], JS.getp(move, "id")):
		return JS.getp(JS.getp(species, "types"), 0)
	if (((JS.getp(move, "name") == "Raging Bull")) and (JS.getp(species, "name").begins_with("Tauros-Paldea"))):
		if JS.getp(species, "name").ends_with("Combat"):
			return "Fighting"
		if JS.getp(species, "name").ends_with("Blaze"):
			return "Fire"
		if JS.getp(species, "name").ends_with("Aqua"):
			return "Water"
	if (((JS.getp(move, "name") == "Ivy Cudgel")) and (JS.getp(species, "name").begins_with("Ogerpon"))):
		if JS.getp(species, "name").ends_with("Wellspring"):
			return "Water"
		if JS.getp(species, "name").ends_with("Hearthflame"):
			return "Fire"
		if JS.getp(species, "name").ends_with("Cornerstone"):
			return "Rock"
	if (JS.getp(move, "name") == "Terrain Pulse"):
		if ((JS.includes(abilities, "Grassy Surge")) or (JS.includes(abilities, "Seed Sower"))):
			return "Grass"
		if JS.includes(abilities, "Psychic Surge"):
			return "Psychic"
		if JS.includes(abilities, "Electric Surge"):
			return "Electric"
	var sunAbilities = ["Chlorophyll", "Drought", "Mega Sol", "Orichalcum Pulse"]
	if (JS.getp(move, "name") == "Weather Ball"):
		var _f1 = func(a = null):
			return JS.includes(sunAbilities, a)
		var _f2 = func(a_2 = null):
			return JS.includes(sunAbilities, a_2)
		if ((JS.some(abilities, _f1)) or (((JS.getp(species, "isMega")) and (JS.some(JS.values(JS.getp(species, "abilities")), _f2))))):
			return "Fire"
		if JS.includes(abilities, "Drizzle"):
			return "Water"
	var moveType = JS.getp(move, "type")
	if (moveType == "Normal"):
		if JS.includes(abilities, "Aerilate"):
			return "Flying"
		if JS.includes(abilities, "Galvanize"):
			return "Electric"
		if JS.includes(abilities, "Pixilate"):
			return "Fairy"
		if JS.includes(abilities, "Refrigerate"):
			return "Ice"
	return moveType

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
	var _f6 = func(m = null):
		return JS.includes(movePool, m)
	if ((JS.some(["dragontail", "roar", "whirlwind"], _f6)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 60))):
		if ((JS.includes(movePool, "stealthrock")) and (not (JS.truthy(JS.getp(teamDetails, "stealthRock"))))):
			counter[0] = self.addMove("stealthrock", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((not (JS.truthy(JS.getp(teamDetails, "screens")))) and (JS.includes(movePool, "auroraveil"))):
		counter[0] = self.addMove("auroraveil", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((((not (isDoubles)) and (JS.seq(types.size, 1)))) and (((types.has("Normal")) or (types.has("Fighting"))))):
		if JS.includes(movePool, "knockoff"):
			counter[0] = self.addMove("knockoff", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.seq(JS.getp(species, "id"), "smeargle"):
		if JS.includes(movePool, "spore"):
			counter[0] = self.addMove("spore", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if isDoubles:
		var doublesEnforcedMoves = ["mortalspin", "spore"]
		var _it7 = doublesEnforcedMoves
		var _i8 = 0
		while _i8 < _it7.size():
			var moveid_3 = _it7[_i8]
			_i8 += 1
			if JS.includes(movePool, moveid_3):
				counter[0] = self.addMove(moveid_3, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if ((JS.includes(movePool, "fakeout")) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 50))):
			counter[0] = self.addMove("fakeout", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		if ((JS.includes(movePool, "tailwind")) and (((JS.includes(abilities, "Prankster")) or (JS.includes(abilities, "Gale Wings"))))):
			counter[0] = self.addMove("tailwind", moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((JS.includes(["Bulky Attacker", "Bulky Setup", "Wallbreaker", "Doubles Wallbreaker"], role)) or (JS.includes(self.priorityPokemon, JS.getp(species, "id")))):
		var priorityMoves = []
		var _it9 = movePool
		var _i10 = 0
		while _i10 < _it9.size():
			var moveid_4 = _it9[_i10]
			_i10 += 1
			var move_2 = self.dex.moves.get_(moveid_4)
			var moveType = self.getMoveType(move_2, species, abilities, teraType)
			if ((((types.has(moveType)) and ((((JS.to_num(JS.getp(move_2, "priority")) > 0)) or ((((moveid_4 == "grassyglide")) and (JS.includes(abilities, "Grassy Surge")))))))) and (((JS.truthy(JS.getp(move_2, "basePower"))) or (JS.truthy(JS.getp(move_2, "basePowerCallback")))))):
				priorityMoves.append(moveid_4)
		if JS.truthy(priorityMoves.size()):
			var moveid_5 = self.sample(priorityMoves)
			counter[0] = self.addMove(moveid_5, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var _it11 = JS.iter(types)
	var _i12 = 0
	while _i12 < _it11.size():
		var type = _it11[_i12]
		_i12 += 1
		var stabMoves = []
		var _it13 = movePool
		var _i14 = 0
		while _i14 < _it13.size():
			var moveid_6 = _it13[_i14]
			_i14 += 1
			var move_3 = self.dex.moves.get_(moveid_6)
			var moveType_2 = self.getMoveType(move_3, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_6))) and (((JS.truthy(JS.getp(move_3, "basePower"))) or (JS.truthy(JS.getp(move_3, "basePowerCallback"))))))) and (JS.seq(type, moveType_2))):
				stabMoves.append(moveid_6)
		while JS.invoke(runEnforcementChecker, [type]):
			if not (JS.truthy(stabMoves.size())):
				break
			var moveid_7 = self.sampleNoReplace(stabMoves)
			counter[0] = self.addMove(moveid_7, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((not (JS.truthy(JS.call_method(counter[0], "get", ["stabtera"])))) and (not (JS.includes(["Bulky Support", "Doubles Support"], role)))):
		var stabMoves_2 = []
		var _it15 = movePool
		var _i16 = 0
		while _i16 < _it15.size():
			var moveid_8 = _it15[_i16]
			_i16 += 1
			var move_4 = self.dex.moves.get_(moveid_8)
			var moveType_3 = self.getMoveType(move_4, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_8))) and (((JS.truthy(JS.getp(move_4, "basePower"))) or (JS.truthy(JS.getp(move_4, "basePowerCallback"))))))) and (JS.seq(teraType, moveType_3))):
				stabMoves_2.append(moveid_8)
		if JS.truthy(stabMoves_2.size()):
			var moveid_9 = self.sample(stabMoves_2)
			counter[0] = self.addMove(moveid_9, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.truthy(JS.call_method(counter[0], "get", ["stab"]))):
		var stabMoves_3 = []
		var _it17 = movePool
		var _i18 = 0
		while _i18 < _it17.size():
			var moveid_10 = _it17[_i18]
			_i18 += 1
			var move_5 = self.dex.moves.get_(moveid_10)
			var moveType_4 = self.getMoveType(move_5, species, abilities, teraType)
			if ((((not (JS.includes(self.noStab, moveid_10))) and (((JS.truthy(JS.getp(move_5, "basePower"))) or (JS.truthy(JS.getp(move_5, "basePowerCallback"))))))) and (types.has(moveType_4))):
				stabMoves_3.append(moveid_10)
		if JS.truthy(stabMoves_3.size()):
			var moveid_11 = self.sample(stabMoves_3)
			counter[0] = self.addMove(moveid_11, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if JS.includes(["Bulky Support", "Bulky Attacker", "Bulky Setup"], role):
		var _f19 = func(moveid_12 = null):
			return JS.includes(PSRandomBattlesGen9TeamsMod.RECOVERY_MOVES, moveid_12)
		var recoveryMoves = JS.filter(movePool, _f19)
		if JS.truthy(recoveryMoves.size()):
			var moveid_13 = self.sample(recoveryMoves)
			counter[0] = self.addMove(moveid_13, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if (role == "AV Pivot"):
		var _f20 = func(moveid_14 = null):
			return JS.includes(["uturn", "voltswitch"], moveid_14)
		var pivotMoves = JS.filter(movePool, _f20)
		if JS.truthy(pivotMoves.size()):
			var moveid_15 = self.sample(pivotMoves)
			counter[0] = self.addMove(moveid_15, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if ((role.contains("Setup")) or ((role == "Tera Blast user"))):
		var _f21 = func(moveid_16 = null):
			return ((JS.includes(PSRandomBattlesGen9TeamsMod.SETUP, moveid_16)) and (not (JS.includes(PSRandomBattlesGen9TeamsMod.SPEED_SETUP, moveid_16))))
		var nonSpeedSetupMoves = JS.filter(movePool, _f21)
		if JS.truthy(nonSpeedSetupMoves.size()):
			var moveid_17 = self.sample(nonSpeedSetupMoves)
			counter[0] = self.addMove(moveid_17, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		else:
			var _f22 = func(moveid_18 = null):
				return JS.includes(PSRandomBattlesGen9TeamsMod.SETUP, moveid_18)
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
		var _f25 = func(moveid_21 = null):
			return JS.includes(PSRandomBattlesGen9TeamsMod.SPEED_CONTROL, moveid_21)
		var speedControl = JS.filter(movePool, _f25)
		if JS.truthy(speedControl.size()):
			var moveid_22 = self.sample(speedControl)
			counter[0] = self.addMove(moveid_22, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if role.contains("Protect"):
		var _f26 = func(moveid_23 = null):
			return JS.includes(PSRandomBattlesGen9TeamsMod.PROTECT_MOVES, moveid_23)
		var protectMoves = JS.filter(movePool, _f26)
		if JS.truthy(protectMoves.size()):
			var moveid_24 = self.sample(protectMoves)
			counter[0] = self.addMove(moveid_24, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.truthy(counter[0].damagingMoves.size)):
		var attackingMoves = []
		var _it27 = movePool
		var _i28 = 0
		while _i28 < _it27.size():
			var moveid_25 = _it27[_i28]
			_i28 += 1
			var move_6 = self.dex.moves.get_(moveid_25)
			if ((not (JS.includes(self.noStab, moveid_25))) and ((not (JS.getp(move_6, "category") == "Status")))):
				attackingMoves.append(moveid_25)
		if JS.truthy(attackingMoves.size()):
			var moveid_26 = self.sample(attackingMoves)
			counter[0] = self.addMove(moveid_26, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	if not (JS.includes(["AV Pivot", "Fast Support", "Bulky Support", "Bulky Protect", "Doubles Support"], role)):
		if JS.seq(counter[0].damagingMoves.size, 1):
			var currentAttackType = JS.getp(JS.getp(JS.call_method(counter[0].damagingMoves.values(), "next", []), "value"), "type")
			var coverageMoves = []
			var _it29 = movePool
			var _i30 = 0
			while _i30 < _it29.size():
				var moveid_27 = _it29[_i30]
				_i30 += 1
				var move_7 = self.dex.moves.get_(moveid_27)
				var moveType_5 = self.getMoveType(move_7, species, abilities, teraType)
				if ((not (JS.includes(self.noStab, moveid_27))) and (((JS.truthy(JS.getp(move_7, "basePower"))) or (JS.truthy(JS.getp(move_7, "basePowerCallback")))))):
					if (not JS.seq(currentAttackType, moveType_5)):
						coverageMoves.append(moveid_27)
			if JS.truthy(coverageMoves.size()):
				var moveid_28 = self.sample(coverageMoves)
				counter[0] = self.addMove(moveid_28, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		if ((moves.size + movePool.size()) <= JS.to_num(self.maxMoveCount)):
			var _it31 = movePool
			var _i32 = 0
			while _i32 < _it31.size():
				var moveid_29 = _it31[_i32]
				_i32 += 1
				moves.add(moveid_29)
			break
		var moveid_30 = self.sample(movePool)
		counter[0] = self.addMove(moveid_30, moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
		var _it33 = PSRandomBattlesGen9TeamsMod.MOVE_PAIRS
		var _i34 = 0
		while _i34 < _it33.size():
			var pair = _it33[_i34]
			_i34 += 1
			if ((JS.seq(moveid_30, JS.getp(pair, 0))) and (JS.includes(movePool, JS.getp(pair, 1)))):
				counter[0] = self.addMove(JS.getp(pair, 1), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
			if ((JS.seq(moveid_30, JS.getp(pair, 1))) and (JS.includes(movePool, JS.getp(pair, 0)))):
				counter[0] = self.addMove(JS.getp(pair, 0), moves, types, abilities, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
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
		return (not JS.truthy(JS.call_method(counter, "get", [JS.invoke(PSDexMod.toID, [ability])])))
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
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, isLead = null, isDoubles = null, teraType = null, role = null):
	if (abilities.size() <= 1):
		return JS.getp(abilities, 0)
	if JS.seq(JS.getp(species, "id"), "drifblim"):
		return ("Aftermath" if moves.has("defog") else "Unburden")
	if ((JS.includes(abilities, "Flash Fire")) and ((self.dex.getEffectiveness("Fire", teraType) >= 1))):
		return "Flash Fire"
	if ((((JS.seq(JS.getp(species, "id"), "thundurus")) or (JS.seq(JS.getp(species, "id"), "tornadus")))) and (not (JS.truthy(JS.call_method(counter, "get", ["Physical"]))))):
		return "Prankster"
	if ((JS.seq(JS.getp(species, "id"), "swampert")) and (((JS.truthy(JS.call_method(counter, "get", ["Water"]))) or (moves.has("flipturn"))))):
		return "Torrent"
	if ((JS.seq(JS.getp(species, "id"), "toucannon")) and (JS.truthy(JS.call_method(counter, "get", ["skilllink"])))):
		return "Skill Link"
	if ((JS.includes(abilities, "Slush Rush")) and (moves.has("snowscape"))):
		return "Slush Rush"
	if ((JS.seq(JS.getp(species, "id"), "golduck")) and (JS.truthy(JS.getp(teamDetails, "rain")))):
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
	if not (isDoubles):
		if (((role == "Fast Bulky Setup")) and ((((ability == "Quark Drive")) or ((ability == "Protosynthesis"))))):
			return "Booster Energy"
		if JS.seq(JS.getp(species, "id"), "lokix"):
			return ("Silver Powder" if (role == "Fast Attacker") else "Life Orb")
	if JS.truthy(JS.getp(species, "requiredItems")):
		if (JS.getp(species, "baseSpecies") == "Arceus"):
			return JS.getp(JS.getp(species, "requiredItems"), 0)
		return self.sample(JS.getp(species, "requiredItems"))
	if JS.seq(JS.getp(species, "id"), "pikachu"):
		return "Light Ball"
	if (role == "AV Pivot"):
		return "Assault Vest"
	if JS.seq(JS.getp(species, "id"), "regieleki"):
		return "Magnet"
	if ((((types.has("Normal")) and (moves.has("doubleedge")))) and (moves.has("fakeout"))):
		return "Silk Scarf"
	if ((((JS.seq(JS.getp(species, "id"), "froslass")) or (moves.has("populationbomb")))) or ((((((((ability == "Hustle")) and (JS.truthy(JS.call_method(counter, "get", ["setup"]))))) and (not (isDoubles)))) and (self.randomChance(1, 2))))):
		return "Wide Lens"
	if JS.seq(JS.getp(species, "id"), "smeargle"):
		return "Focus Sash"
	if ((moves.has("clangoroussoul")) or (((JS.seq(JS.getp(species, "id"), "toxtricity")) and (moves.has("shiftgear"))))):
		return "Throat Spray"
	if (((((JS.getp(species, "baseSpecies") == "Magearna")) and ((role == "Tera Blast user")))) or (((((JS.seq(JS.getp(species, "id"), "calyrexice")) or (JS.seq(JS.getp(species, "id"), "necrozmaduskmane")))) and (isDoubles)))):
		return "Weakness Policy"
	var _f1 = func(m = null):
		return moves.has(m)
	if JS.some(["dragonenergy", "lastrespects", "waterspout"], _f1):
		return "Choice Scarf"
	if ((not (isDoubles)) and ((((ability == "Imposter")) or (((JS.seq(JS.getp(species, "id"), "magnezone")) and ((role == "Fast Attacker"))))))):
		return "Choice Scarf"
	if ((JS.seq(JS.getp(species, "id"), "rampardos")) and ((((role == "Fast Attacker")) or (isDoubles)))):
		return "Choice Scarf"
	if ((JS.seq(JS.getp(species, "id"), "palkia")) and (JS.truthy(JS.call_method(counter, "get", ["Status"])))):
		return "Lustrous Orb"
	if ((moves.has("courtchange")) or (((not (isDoubles)) and (((JS.seq(JS.getp(species, "id"), "luvdisc")) or (((JS.seq(JS.getp(species, "id"), "terapagos")) and (not (moves.has("rest")))))))))):
		return "Heavy-Duty Boots"
	var _f2 = func(m_2 = null):
		return JS.seq(ability, m_2)
	if ((((JS.some(["Cheek Pouch", "Cud Chew", "Harvest", "Ripen"], _f2)) or (moves.has("bellydrum")))) or (moves.has("filletaway"))):
		return "Sitrus Berry"
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if JS.some(["healingwish", "switcheroo", "trick"], _f3):
		if (((((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (role == "Wallbreaker"))))) and ((not (role == "Doubles Wallbreaker"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if ((JS.truthy(JS.call_method(counter, "get", ["Status"]))) and ((((JS.getp(species, "name") == "Latias")) or ((JS.getp(species, "name") == "Latios"))))):
		return "Soul Dew"
	if ((JS.seq(JS.getp(species, "id"), "scyther")) and (not (isDoubles))):
		return ("Eviolite" if ((isLead) and (not (moves.has("uturn")))) else "Heavy-Duty Boots")
	if (((ability == "Poison Heal")) or ((ability == "Quick Feet"))):
		return "Toxic Orb"
	if JS.getp(species, "nfe"):
		return "Eviolite"
	if (((((ability == "Guts")) or (moves.has("facade")))) and (not (moves.has("sleeptalk")))):
		return ("Toxic Orb" if ((types.has("Fire")) or ((ability == "Toxic Boost"))) else "Flame Orb")
	if (((ability == "Magic Guard")) or ((((ability == "Sheer Force")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))))):
		return "Life Orb"
	if (ability == "Anger Shell"):
		return self.sample(["Expert Belt", "Lum Berry", "Scope Lens", "Sitrus Berry"])
	if ((moves.has("dragondance")) and (isDoubles)):
		return "Clear Amulet"
	if ((((JS.truthy(JS.call_method(counter, "get", ["skilllink"]))) and ((not (ability == "Skill Link"))))) and ((not JS.seq(JS.getp(species, "id"), "breloom")))):
		return "Loaded Dice"
	if (ability == "Unburden"):
		return ("White Herb" if ((moves.has("closecombat")) or (moves.has("leafstorm"))) else "Sitrus Berry")
	if ((moves.has("shellsmash")) and ((not (ability == "Weak Armor")))):
		return "White Herb"
	if ((moves.has("meteorbeam")) or (((moves.has("electroshot")) and (not (JS.truthy(JS.getp(teamDetails, "rain"))))))):
		return "Power Herb"
	if ((moves.has("acrobatics")) and ((not (ability == "Protosynthesis")))):
		return ""
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	if (ability == "Gluttony"):
		return (self.sample(["Aguav", "Figy", "Iapapa", "Mago", "Wiki"]) + " Berry")
	if ((((((JS.seq(JS.getp(species, "id"), "giratina")) and (not (isDoubles)))) and (moves.has("rest")))) and (not (moves.has("sleeptalk")))):
		return "Leftovers"
	if ((((((moves.has("rest")) and (not (moves.has("sleeptalk"))))) and ((not (ability == "Natural Cure"))))) and ((not (ability == "Shed Skin")))):
		return "Chesto Berry"
	if (((((not JS.seq(JS.getp(species, "id"), "yanmega"))) and ((self.dex.getEffectiveness("Rock", species) >= 2)))) and (((not (types.has("Flying"))) or (not (isDoubles))))):
		return "Heavy-Duty Boots"

func getDoublesItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null):
	var scarfReqs = (((((((((((not (JS.truthy(JS.call_method(counter, "get", ["priority"])))) and ((not (ability == "Speed Boost"))))) and ((not (role == "Doubles Wallbreaker"))))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and (self.randomChance(1, 2))))
	var _f1 = func(m = null):
		return JS.seq(role, m)
	var offensiveRole = (JS.some(["Doubles Fast Attacker", "Doubles Wallbreaker", "Doubles Setup Sweeper", "Offensive Protect"], _f1))
	if ((JS.seq(JS.getp(species, "id"), "ursalunabloodmoon")) and (moves.has("protect"))):
		return "Silk Scarf"
	if ((((moves.has("flipturn")) and (moves.has("protect")))) and (((moves.has("aquajet")) or (moves.has("jetpunch"))))):
		return "Mystic Water"
	if ((JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))) and ((role == "Doubles Bulky Setup"))):
		return "Weakness Policy"
	if ((((moves.has("blizzard")) and ((not (ability == "Snow Warning"))))) and (not (JS.truthy(JS.getp(teamDetails, "snow"))))):
		return "Blunder Policy"
	if (role == "Choice Item user"):
		if ((((scarfReqs) or (moves.has("finalgambit")))) or (JS.seq(JS.getp(species, "id"), "jirachi"))):
			return "Choice Scarf"
		return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	var _f2 = func(m_2 = null):
		return (not moves.has(m_2))
	if (((((JS.call_method(counter, "get", ["Physical"]) >= JS.to_num(moves.size))) and (JS.every(["fakeout", "feint", "firstimpression", "rapidspin", "suckerpunch"], _f2)))) and (((((moves.has("flipturn")) or (moves.has("uturn")))) or ((role == "Doubles Wallbreaker"))))):
		return ("Choice Scarf" if scarfReqs else "Choice Band")
	if (((((((JS.call_method(counter, "get", ["Special"]) >= JS.to_num(moves.size))) and (((moves.has("voltswitch")) or ((role == "Doubles Wallbreaker")))))) or ((((JS.call_method(counter, "get", ["Special"]) >= (moves.size - 1))) and (((moves.has("uturn")) or (moves.has("flipturn")))))))) and (not (moves.has("electroweb")))):
		return ("Choice Scarf" if scarfReqs else "Choice Specs")
	if (((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 70)) and (((moves.has("ragepowder")) or (moves.has("followme"))))):
		return "Rocky Helmet"
	if (((((ability == "Intimidate")) and ((self.dex.getEffectiveness("Rock", species) >= 1)))) and (((not (types.has("Flying"))) or ((self.dex.getEffectiveness("Rock", species) >= 2))))):
		return "Heavy-Duty Boots"
	if (((((((role == "Doubles Support")) and ((ability == "Prankster")))) and (moves.has("tailwind")))) and (self.randomChance(1, 4))):
		return "Covert Cloak"
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	var _f4 = func(m_4 = null):
		return moves.has(m_4)
	if (((((((((((role == "Bulky Protect")) and (JS.truthy(JS.call_method(counter, "get", ["setup"]))))) or (JS.some(["irondefense", "coil", "acidarmor", "wish"], _f3)))) or (((((((JS.truthy(JS.call_method(counter, "get", ["recovery"]))) and (not (moves.has("strengthsap"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["speedcontrol"])))))) and (not (offensiveRole)))))) or (((JS.some(PSRandomBattlesGen9TeamsMod.PROTECT_MOVES, _f4)) and (moves.has("leechseed")))))) or (JS.seq(JS.getp(species, "id"), "regigigas"))):
		return "Leftovers"
	if ((moves.has("hypervoice")) and (not (types.has("Normal")))):
		return "Throat Spray"
	if (((((role == "Doubles Fast Attacker")) and (not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd")) <= 230))):
		return "Focus Sash"
	if ((((((((offensiveRole) or ((((role == "Tera Blast user")) and ((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 80)) or (moves.has("trickroom")))))))) and (not (moves.has("fakeout"))))) and (((((not (moves.has("uturn"))) or (types.has("Bug")))) or ((ability == "Libero")))))) and (((((not (moves.has("icywind"))) and (not (moves.has("electroweb"))))) or (JS.seq(JS.getp(species, "id"), "ironbundle"))))):
		var _f5 = func(m_5 = null):
			return (not moves.has(m_5))
		return ("Booster Energy" if (((((((((ability == "Quark Drive")) or ((ability == "Protosynthesis")))) and (not (isLead)))) and ((not JS.seq(JS.getp(species, "id"), "ironvaliant"))))) and (JS.every(["dracometeor", "firstimpression", "uturn", "voltswitch"], _f5))) else "Life Orb")
	if ((isLead) and (((JS.seq(JS.getp(species, "id"), "glimmora")) or (((JS.includes(["Doubles Wallbreaker", "Offensive Protect"], role)) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd")) <= 230))))))):
		return "Focus Sash"
	if ((JS.includes(["Doubles Fast Attacker", "Doubles Wallbreaker", "Offensive Protect"], role)) and (moves.has("fakeout"))):
		return ("Heavy-Duty Boots" if (self.dex.getEffectiveness("Rock", species) >= 1) else "Clear Amulet")
	if not (JS.truthy(JS.call_method(counter, "get", ["Status"]))):
		return "Assault Vest"
	return "Sitrus Berry"

func getItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null, teraType = null, role = null):
	var _f1 = func(m = null):
		return (not moves.has(m))
	var lifeOrbReqs = JS.every(["flamecharge", "nuzzle", "rapidspin"], _f1)
	var _f2 = func(m_2 = null):
		return (not moves.has(m_2))
	if (((((not JS.seq(JS.getp(species, "id"), "jirachi"))) and ((JS.call_method(counter, "get", ["Physical"]) >= JS.to_num(moves.size))))) and (JS.every(["dragontail", "fakeout", "firstimpression", "flamecharge", "rapidspin", "trailblaze"], _f2))):
		var scarfReqs = ((((((((((((not (role == "Wallbreaker"))) and ((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)) or ((ability == "Huge Power")))) or ((ability == "Pure Power")))))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (ability == "Speed Boost"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))))
		return ("Choice Scarf" if ((scarfReqs) and (self.randomChance(1, 2))) else "Choice Band")
	var _f3 = func(m_3 = null):
		return moves.has(m_3)
	if (((JS.call_method(counter, "get", ["Special"]) >= JS.to_num(moves.size))) or ((((JS.call_method(counter, "get", ["Special"]) >= (moves.size - 1))) and (JS.some(["flipturn", "uturn"], _f3))))):
		var scarfReqs_2 = ((((((((((((((((not (role == "Wallbreaker"))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) >= 100)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (ability == "Speed Boost"))))) and ((not (ability == "Tinted Lens"))))) and (not (moves.has("uturn"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))))
		return ("Choice Scarf" if ((scarfReqs_2) and (self.randomChance(1, 2))) else "Choice Specs")
	if ((((JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))) and (not (JS.truthy(JS.call_method(counter, "get", ["physicalsetup"])))))) and ((role == "Bulky Setup"))):
		return "Weakness Policy"
	if ((not (JS.truthy(JS.call_method(counter, "get", ["Status"])))) and (not (JS.includes(["Fast Attacker", "Wallbreaker", "Tera Blast user"], role)))):
		return "Assault Vest"
	if JS.seq(JS.getp(species, "id"), "golem"):
		return ("Weakness Policy" if JS.truthy(JS.call_method(counter, "get", ["speedsetup"])) else "Custap Berry")
	if moves.has("substitute"):
		return "Leftovers"
	if ((((moves.has("stickyweb")) and (isLead))) and (((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))) <= 235))):
		return "Focus Sash"
	if (self.dex.getEffectiveness("Rock", species) >= 1):
		return "Heavy-Duty Boots"
	var _f4 = func(m_4 = null):
		return moves.has(m_4)
	if ((moves.has("chillyreception")) or ((((((((role == "Fast Support")) and (JS.some(([] + JS.iter(PSRandomBattlesGen9TeamsMod.PIVOT_MOVES) + ["defog"] + ["mortalspin"] + ["rapidspin"]), _f4)))) and (not (types.has("Flying"))))) and ((not (ability == "Levitate")))))):
		return "Heavy-Duty Boots"
	if ((moves.has("dragondance")) and ((role == "Bulky Setup"))):
		return "Weakness Policy"
	if (((((ability == "Rough Skin")) or ((((((((ability == "Regenerator")) and ((((role == "Bulky Support")) or ((role == "Bulky Attacker")))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) >= 180)))) and (self.randomChance(1, 2)))))) or ((((((((((((not (ability == "Regenerator"))) and (not (JS.truthy(JS.call_method(counter, "get", ["setup"])))))) and (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))) and ((self.dex.getEffectiveness("Fighting", species) < 1)))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) > 200)))) and (self.randomChance(1, 2))))):
		return "Rocky Helmet"
	if ((moves.has("outrage")) and (JS.truthy(JS.call_method(counter, "get", ["setup"])))):
		return "Lum Berry"
	if ((moves.has("protect")) and ((not (ability == "Speed Boost")))):
		return "Leftovers"
	if (((((((((((role == "Fast Support")) and (isLead))) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))))) and (((JS.truthy(JS.call_method(counter, "get", ["hazards"]))) or (JS.truthy(JS.call_method(counter, "get", ["setup"]))))))) and (((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))) < 258))):
		return "Focus Sash"
	if ((((not (JS.truthy(JS.call_method(counter, "get", ["setup"])))) and ((not (ability == "Levitate"))))) and ((self.dex.getEffectiveness("Ground", species) >= 2))):
		return "Air Balloon"
	var _f5 = func(m_5 = null):
		return JS.seq(role, (m_5))
	if JS.some(["Bulky Attacker", "Bulky Support", "Bulky Setup"], _f5):
		return "Leftovers"
	if ((JS.seq(JS.getp(species, "id"), "pawmot")) and (moves.has("nuzzle"))):
		return "Leppa Berry"
	if (((role == "Fast Support")) or ((role == "Fast Bulky Setup"))):
		return ("Life Orb" if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) > JS.call_method(counter, "get", ["Status"]))) and (lifeOrbReqs)) else "Leftovers")
	if (((role == "Tera Blast user")) and (JS.includes(PSRandomBattlesGen9TeamsMod.DEFENSIVE_TERA_BLAST_USERS, JS.getp(species, "id")))):
		return "Leftovers"
	var _f6 = func(m_6 = null):
		return JS.seq(role, (m_6))
	if ((lifeOrbReqs) and (JS.some(["Fast Attacker", "Setup Sweeper", "Tera Blast user", "Wallbreaker"], _f6))):
		return "Life Orb"
	return "Leftovers"

func getLevel(species = null, isDoubles = null):
	if isDoubles == null:
		isDoubles = false
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	if ((isDoubles) and (JS.truthy(JS.getp(JS.getp(self.randomDoublesSets, JS.getp(species, "id")), "level")))):
		return JS.getp(JS.getp(self.randomDoublesSets, JS.getp(species, "id")), "level")
	if ((not (isDoubles)) and (JS.truthy(JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "level")))):
		return JS.getp(JS.getp(self.randomSets, JS.getp(species, "id")), "level")
	if JS.seq(self.gen, 2):
		var levelScale = {"ZU": 81, "ZUBL": 79, "PU": 77, "PUBL": 75, "NU": 73, "NUBL": 71, "UU": 69, "UUBL": 67, "(OU)": 67, "OU": 65, "Uber": 61}
		if JS.truthy(JS.getp(levelScale, JS.getp(species, "tier"))):
			return JS.getp(levelScale, JS.getp(species, "tier"))
	return 80

func getForme(species = null):
	if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
		return JS.getp(species, "battleOnly")
	if JS.truthy(JS.getp(species, "cosmeticFormes")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "cosmeticFormes")]))
	if JS.getp(species, "name").ends_with("-Gmax"):
		return JS.str_slice(JS.getp(species, "name"), 0, -5)
	if JS.includes(["Dudunsparce", "Maushold", "Polteageist", "Sinistcha", "Zarude"], JS.getp(species, "baseSpecies")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "otherFormes")]))
	if (JS.getp(species, "baseSpecies") == "Basculin"):
		return ("Basculin" + self.sample(["", "-Blue-Striped"]))
	if (JS.getp(species, "baseSpecies") == "Magearna"):
		return ("Magearna" + self.sample(["", "-Original"]))
	if (((JS.getp(species, "baseSpecies") == "Squawkabilly")) and (((JS.getp(self.format, "mod").begins_with("champions")) or ((not (JS.getp(self.format, "gameType") == "singles")))))):
		return ("Squawkabilly" + self.sample(["", "-Blue", "-White", "-Yellow"]))
	if (((JS.getp(species, "baseSpecies") == "Keldeo")) and ((JS.to_num(self.gen) <= 7))):
		return ("Keldeo" + self.sample(["", "-Resolute"]))
	if (((((JS.getp(species, "baseSpecies") == "Pikachu")) and ((JS.to_num(self.gen) >= 8)))) and (not (JS.getp(self.format, "mod").begins_with("champions")))):
		return ("Pikachu" + self.sample(["", "-Original", "-Hoenn", "-Sinnoh", "-Unova", "-Kalos", "-Alola", "-Partner", "-World"]))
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
	var sets = JS.getp(JS.getp(JS.getp(self, ("random" + ("Doubles" if isDoubles else "") + "Sets")), JS.getp(species, "id")), "sets")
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
	var ability = [""]
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities_2 = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities_2, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var counter = self.queryMoves(moves, species, teraType, abilities_2)
	ability[0] = self.getAbility(types, moves, abilities_2, counter, teamDetails, species, isLead, isDoubles, teraType, role)
	item = self.getPriorityItem(ability[0], types, moves, counter, teamDetails, species, isLead, teraType, role, isDoubles)
	if (item == null):
		if isDoubles:
			item = self.getDoublesItem(ability[0], types, moves, counter, teamDetails, species, isLead, teraType, role)
		else:
			item = self.getItem(ability[0], types, moves, counter, teamDetails, species, isLead, teraType, role)
	var level = self.getLevel(species, isDoubles)
	var srImmunity = (((ability[0] == "Magic Guard")) or ((item == "Heavy-Duty Boots")))
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species))
	var _f5 = func(m = null):
		return moves.has(m)
	if JS.some(["axekick", "highjumpkick", "jumpkick", "supercellslam"], _f5):
		srWeakness = 2
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		if ((((moves.has("substitute")) and (JS.includes(["Sitrus Berry"], item)))) or (JS.seq(JS.getp(species, "id"), "minior"))):
			if JS.seq(JS.mod(hp, 4), 0):
				break
		elif ((((((moves.has("bellydrum")) or (moves.has("filletaway")))) or (moves.has("shedtail")))) and ((((item == "Sitrus Berry")) or ((ability[0] == "Gluttony"))))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		elif ((moves.has("substitute")) and (moves.has("endeavor"))):
			if (JS.mod(hp, 4) > 0):
				break
		else:
			if isDoubles:
				break
			if (((((srWeakness <= 0)) or ((ability[0] == "Regenerator")))) or (JS.includes(["Leftovers", "Life Orb"], item))):
				break
			if (((not (item == "Sitrus Berry"))) and ((JS.mod(hp, (JS.div(4, srWeakness))) > 0))):
				break
			if (((item == "Sitrus Berry")) and (JS.seq(JS.mod(hp, (JS.div(4, srWeakness))), 0))):
				break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	var _f6 = func(m_2 = null):
		var move = self.dex.moves.get_(m_2)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		if JS.seq(JS.getp(move, "id"), "shellsidearm"):
			return false
		if ((JS.seq(JS.getp(move, "id"), "terablast")) and (((((((JS.seq(JS.getp(species, "id"), "porygon2")) or (JS.includes(["Contrary", "Defiant"], ability[0])))) or (moves.has("shiftgear")))) or ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) > JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa"))))))):
			return false
		return (((((not (JS.getp(move, "category") == "Physical"))) or (JS.seq(JS.getp(move, "id"), "bodypress")))) or (JS.seq(JS.getp(move, "id"), "foulplay")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f6)
	if ((((((noAttackStatMoves) and (not (moves.has("transform"))))) and ((not (JS.getp(self.format, "mod") == "partnersincrime"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	if ((moves.has("gyroball")) or (moves.has("trickroom"))):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", 0)
	if self.forceTeraType:
		teraType = self.forceTeraType
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": ("M" if (JS.getp(species, "baseSpecies") == "Greninja") else ((JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))))), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability[0], "evs": evs, "ivs": ivs, "item": item, "teraType": teraType, "role": role}

func getPokemonPool(type = null, pokemonToExclude = null, isMonotype = null, pokemonList = null):
	if pokemonToExclude == null:
		pokemonToExclude = []
	if isMonotype == null:
		isMonotype = false
	var _f1 = func(p = null):
		return JS.invoke(PSDexMod.toID, [JS.getp(p, "species")])
	var exclude = JS.map(pokemonToExclude, _f1)
	var pokemonPool = {}
	var baseSpeciesPool = []
	var _it2 = pokemonList
	var _i3 = 0
	while _i3 < _it2.size():
		var pokemon = _it2[_i3]
		_i3 += 1
		var species = self.dex.species.get_(pokemon)
		if JS.includes(exclude, JS.getp(species, "id")):
			continue
		if isMonotype:
			if not (JS.includes(JS.getp(species, "types"), type)):
				continue
			if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
				species = self.dex.species.get_(JS.getp(species, "battleOnly"))
				if not (JS.includes(JS.getp(species, "types"), type)):
					continue
		if JS.has_key(pokemonPool, JS.getp(species, "baseSpecies")):
			JS.getp(pokemonPool, JS.getp(species, "baseSpecies")).append(pokemon)
		else:
			JS.setp(pokemonPool, JS.getp(species, "baseSpecies"), [pokemon])
	var _it4 = JS.keys(pokemonPool)
	var _i5 = 0
	while _i5 < _it4.size():
		var baseSpecies = _it4[_i5]
		_i5 += 1
		var weight = (1 if (baseSpecies == "Squawkabilly") else JS.min_(JS.ceil_(JS.div(JS.getp(pokemonPool, baseSpecies).size(), 3)), 3))
		var i = 0
		while (i < weight):
			baseSpeciesPool.append(baseSpecies)
			i = i + 1
	return [pokemonPool, baseSpeciesPool]

func getPokemonCompatibility(species = null, pokemon = null, isDoubles = null):
	if isDoubles == null:
		isDoubles = false
	var webSetters = ["ariados", "smeargle", "masquerain", "kricketune", "leavanny", "galvantula", "vikavolt", "ribombee", "araquanid", "spidops"]
	var screenSetters = ["meowstic", "grimmsnarl", "ninetalesalola", "abomasnow"]
	var doublesWebSetters = ["ariados", "kricketune", "leavanny", "galvantula", "vikavolt", "araquanid", "spidops"]
	var doublesScreenSetters = ["meowstic", "klefki", "grimmsnarl", "ninetalesalola", "abomasnow"]
	var sunSetters = ["ninetales", "torkoal", "groudon", "koraidon"]
	var rainSetters = ["politoed", "pelipper", "kyogre"]
	var sandSetters = ["tyranitar", "hippowdon"]
	var snowSetters = ["ninetalesalola", "abomasnow"]
	var incompatiblePokemon = [["blissey", "chansey"], ["illumise", "volbeat"], [webSetters, webSetters], [screenSetters, screenSetters], ["toxicroak", sunSetters]]
	var doublesIncompatiblePokemon = [["illumise", "volbeat"], [["minun", "plusle", "pachirisu", "raichu"], ["minun", "plusle", "pachirisu", "raichu"]], [doublesWebSetters, doublesWebSetters], [doublesScreenSetters, doublesScreenSetters], ["toxicroak", sunSetters], [sunSetters, ([] + JS.iter(rainSetters) + JS.iter(sandSetters) + JS.iter(snowSetters))], [rainSetters, ([] + JS.iter(sandSetters) + JS.iter(snowSetters))], [sandSetters, snowSetters], [["pincurchin", "miraidon"], ["indeedee", "indeedeef", "rillaboom", "arboliva"]], [["rillaboom", "arboliva"], ["indeedee", "indeedeef"]]]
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
	var is9for9 = JS.seq(JS.getp(self.format, "id"), "gen99for9randombattle")
	var gensUsed = JSSet.new()
	var _f2 = func(s = null):
		return ((6 if (JS.getp(s, "baseSpecies") == "Greninja") else JS.getp(s, "gen")))
	var getGen = _f2
	var _t3 = JS.call_method(ruleTable, "has", ["potd"])
	var _t4 = (((null if JS.nullish(JS.getp(JS.global_obj, "Config")) else JS.getp(JS.getp(JS.global_obj, "Config"), "potd")) if (_t3) else _t3))
	var potdName = (_t4 if JS.truthy(_t4) else JS.NULL)
	var potd = (self.dex.species.get_(potdName) if JS.truthy(potdName) else JS.NULL)
	var baseFormes = {}
	var typeCount = {}
	var typeComboCount = {}
	var typeWeaknesses = {}
	var typeDoubleWeaknesses = {}
	var teamDetails = {}
	var numMaxLevelPokemon = 0
	var pokemonList = (JS.keys(self.randomDoublesSets) if isDoubles else JS.keys(self.randomSets))
	var _t5 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t5, 0)
	var baseSpeciesPool = JS.getp(_t5, 1)
	var leadsRemaining = (2 if (JS.getp(self.format, "gameType") == "doubles") else 1)
	if ((JS.call_method(ruleTable, "has", ["pickedteamsize"])) or (JS.call_method(ruleTable, "has", ["teampreview"]))):
		leadsRemaining = 0
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var formes = JS.getp(pokemonPool, baseSpecies)
		if is9for9:
			var _f6 = func(forme = null):
				return (not gensUsed.has(JS.invoke(getGen, [self.dex.species.get_(forme)])))
			formes = JS.filter(formes, _f6)
			if not (JS.truthy(formes.size())):
				continue
		var species = self.dex.species.get_(self.sample(formes))
		if not (JS.getp(species, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species, "baseSpecies"))):
			continue
		if ((JS.includes(["ogerpon", "ogerponhearthflame", "terapagos"], JS.getp(species, "id"))) and (JS.truthy(JS.getp(teamDetails, "teraBlast")))):
			continue
		if (((JS.getp(species, "baseSpecies") == "Zoroark")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		var types = JS.getp(species, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species) > 0)) or ((((self.dex.getEffectiveness("Ice", species) > -2)) and (JS.includes(types, "Water"))))))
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
			var _f12 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f12).size()))):
				if not (JS.truthy(JS.getp(typeWeaknesses, "Fire"))):
					JS.setp(typeWeaknesses, "Fire", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Fire")) >= (3 * limitFactor)):
					continue
			if weakToFreezeDry:
				if not (JS.truthy(JS.getp(typeWeaknesses, "Freeze-Dry"))):
					JS.setp(typeWeaknesses, "Freeze-Dry", 0)
				if (JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) >= (4 * limitFactor)):
					continue
			if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species, isDoubles), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
				continue
			if not (self.getPokemonCompatibility(species, pokemon, isDoubles)):
				continue
		if ((((not (self.forceMonotype)) and (isMonotype))) and ((JS.to_num(JS.getp(typeComboCount, typeCombo)) >= (3 * limitFactor)))):
			continue
		if (((null if JS.nullish(potd) else JS.getp(potd, "exists"))) and (((JS.seq(pokemon.size(), 1)) or (JS.seq(self.maxTeamSize, 1))))):
			species = potd
		var set_ = null
		if JS.truthy(leadsRemaining):
			if ((((isDoubles) and (JS.includes(PSRandomBattlesGen9TeamsMod.DOUBLES_NO_LEAD_POKEMON, JS.getp(species, "id"))))) or (((not (isDoubles)) and (JS.includes(PSRandomBattlesGen9TeamsMod.NO_LEAD_POKEMON, JS.getp(species, "id")))))):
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
		gensUsed.add(JS.invoke(getGen, [species]))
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
		if ((JS.seq(JS.getp(set_, "role"), "Tera Blast user")) or (JS.includes(["ogerpon", "ogerponhearthflame", "terapagos"], JS.getp(species, "id")))):
			JS.setp(teamDetails, "teraBlast", 1)
	if ((((not (is9for9)) and ((pokemon.size() < JS.to_num(self.maxTeamSize))))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

func randomCCTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var dex = self.dex
	var team = []
	var natures = self.dex.natures.all()
	var items = self.dex.items.all()
	var isMonotype = ((not (not (self.forceMonotype))) or (JS.call_method(self.dex.formats.getRuleTable(self.format), "has", ["sametypeclause"])))
	var _f1 = func(name_ = null):
		return (not (name_ == "Stellar"))
	var typePool = JS.filter(self.dex.types.names(), _f1)
	var type = ((self.forceMonotype if (self.forceMonotype) else self.sample(typePool)) if isMonotype else null)
	var randomN = self.randomNPokemon(self.maxTeamSize, type, null, null, true)
	var _it2 = randomN
	var _i3 = 0
	while _i3 < _it2.size():
		var forme = _it2[_i3]
		_i3 += 1
		var species = dex.species.get_(forme)
		if JS.getp(species, "isNonstandard"):
			species = dex.species.get_(JS.getp(species, "baseSpecies"))
		var item = [""]
		var isIllegalItem = null
		var isBadItem = null
		if (JS.to_num(self.gen) >= 2):
			while true:
				item[0] = JS.getp(self.sample(items), "name")
				var _t4 = (JS.to_num(JS.getp(self.dex.items.get_(item[0]), "gen")) > JS.to_num(self.gen))
				isIllegalItem = (_t4 if (_t4) else JS.getp(self.dex.items.get_(item[0]), "isNonstandard"))
				isBadItem = ((item[0].begins_with("TR")) or (JS.getp(self.dex.items.get_(item[0]), "isPokeball")))
				if not (((isIllegalItem) or (((isBadItem) and (self.randomChance(19, 20)))))):
					break
			if ((isMonotype) and (JS.truthy(JS.getp(species, "requiredItems")))):
				if not (JS.getp(species, "changesFrom")):
					JS.throw_error(JS.error((JS.getp(species, "name") + " needs a changesFrom value"), "Error"))
					return null
				if not (JS.includes(JS.getp(dex.species.get_(JS.getp(species, "changesFrom")), "types"), type)):
					var _f5 = func(i = null):
						return ((((JS.to_num(JS.getp(dex.items.get_(i), "gen")) <= JS.to_num(self.gen))) and (not (JS.getp(dex.items.get_(i), "isNonstandard")))))
					var legalRequiredItems = JS.filter(JS.getp(species, "requiredItems"), _f5)
					if not (JS.truthy(legalRequiredItems.size())):
						JS.throw_error(JS.error((JS.getp(species, "name") + " has no legal required items"), "Error"))
						return null
					item[0] = self.sample(legalRequiredItems)
		if JS.truthy(JS.getp(species, "battleOnly")):
			if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
				species = dex.species.get_(JS.getp(species, "battleOnly"))
			else:
				species = dex.species.get_(self.sample(JS.getp(species, "battleOnly")))
			forme = JS.getp(species, "name")
		var _f6 = func(req = null):
			return (not JS.seq(JS.invoke(PSDexMod.toID, [req]), JS.invoke(PSDexMod.toID, [item[0]])))
		if (null if JS.nullish(JS.getp(species, "requiredItems")) else JS.call_method(JS.getp(species, "requiredItems"), "every", [_f6])):
			if not (JS.getp(species, "changesFrom")):
				JS.throw_error(JS.error((JS.getp(species, "name") + " needs a changesFrom value"), "Error"))
				return null
			species = dex.species.get_(JS.getp(species, "changesFrom"))
			forme = JS.getp(species, "name")
		var itemData = self.dex.items.get_(item[0])
		if ((JS.getp(itemData, "forcedForme")) and (JS.seq(forme, JS.getp(self.dex.species.get_(JS.getp(itemData, "forcedForme")), "baseSpecies")))):
			while true:
				itemData = self.sample(items)
				item[0] = JS.getp(itemData, "name")
				if not ((((((JS.to_num(JS.getp(itemData, "gen")) > JS.to_num(self.gen))) or (JS.getp(itemData, "isNonstandard")))) or (((JS.getp(itemData, "forcedForme")) and (JS.seq(forme, JS.getp(self.dex.species.get_(JS.getp(itemData, "forcedForme")), "baseSpecies"))))))):
					break
		var _f7 = func(a = null):
			return (JS.to_num(JS.getp(self.dex.abilities.get_(a), "gen")) <= JS.to_num(self.gen))
		var abilities = JS.filter(JS.values(JS.getp(species, "abilities")), _f7)
		var ability = ("No Ability" if (JS.to_num(self.gen) <= 2) else self.sample(abilities))
		var pool = ["struggle"]
		if (forme == "Smeargle"):
			var _f8 = func(move = null):
				return (not ((((((JS.getp(move, "isNonstandard")) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax")))) or (JS.getp(move, "placeholderFor"))))
			var _f9 = func(m = null):
				return JS.getp(m, "id")
			pool = JS.map(JS.filter(self.dex.moves.all(), _f8), _f9)
		else:
			pool = ([] + JS.iter(self.dex.species.getMovePool(JS.getp(species, "id"))))
		var moves = self.multipleSamplesNoReplace(pool, self.maxMoveCount)
		var evs = {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}
		var s = ["hp", "atk", "def", "spa", "spd", "spe"]
		var evpool = 510
		while true:
			var x = self.sample(s)
			var y = self.random(JS.min_((256 - JS.to_num(JS.getp(evs, x))), (evpool + 1)))
			JS.setp(evs, x, JS.getp(evs, x) + y)
			evpool = evpool - y
			if not ((evpool > 0)):
				break
		var ivs = {"hp": self.random(32), "atk": self.random(32), "def": self.random(32), "spa": self.random(32), "spd": self.random(32), "spe": self.random(32)}
		var nature = JS.getp(self.sample(natures), "name")
		var mbstmin = 1307
		var stats = JS.getp(species, "baseStats")
		if (JS.getp(species, "baseSpecies") == "Wishiwashi"):
			stats = JS.getp(PSDexMod.Dex.species.get_("wishiwashischool"), "baseStats")
		if (JS.getp(species, "baseSpecies") == "Terapagos"):
			stats = JS.getp(PSDexMod.Dex.species.get_("terapagosterastal"), "baseStats")
		var mbst = ((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 31) + 21) + 100)) + 10)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "def")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 31) + 21) + 100)) + 5)
		var level = null
		if JS.truthy(self.adjustLevel):
			level = self.adjustLevel
		else:
			level = JS.floor_(JS.div((100 * mbstmin), mbst))
			while (level < 100):
				mbst = JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 31) + 21) + 100)) * level), 100) + 10))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 31) + 21) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "def")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 31) + 21) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				if (mbst >= mbstmin):
					break
				level = level + 1
		var happiness = self.random(256)
		var shiny = self.randomChance(1, 1024)
		var set_ = {"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "item": item[0], "ability": ability, "moves": moves, "evs": evs, "ivs": ivs, "nature": nature, "level": level, "happiness": happiness, "shiny": shiny}
		if JS.seq(self.gen, 9):
			var _t10 = (JS.getp(species, "requiredTeraType") if (JS.getp(species, "requiredTeraType")) else self.forceTeraType)
			JS.setp(set_, "teraType", (_t10 if (_t10) else self.sample(self.dex.types.names())))
		team.append(set_)
	return team

func getPools(requiredType = null, minSourceGen = null, ruleTable = null, requireMoves = null):
	if requireMoves == null:
		requireMoves = false
	var isNotCustom = (not ruleTable)
	var pool = []
	var speciesPool = []
	var ck = self.poolsCacheKey
	if ((((((((((((JS.truthy(ck)) and (JS.truthy(self.cachedPool)))) and (JS.truthy(self.cachedSpeciesPool)))) and (JS.seq(JS.getp(ck, 0), requiredType)))) and (JS.seq(JS.getp(ck, 1), minSourceGen)))) and (JS.seq(JS.getp(ck, 2), ruleTable)))) and (JS.seq(JS.getp(ck, 3), requireMoves))):
		speciesPool = JS.arr_slice(self.cachedSpeciesPool)
		pool = JS.arr_slice(self.cachedPool)
	elif isNotCustom:
		speciesPool = ([] + JS.iter(self.dex.species.all()))
		var _it1 = speciesPool
		var _i2 = 0
		while _i2 < _it1.size():
			var species = _it1[_i2]
			_i2 += 1
			if ((JS.getp(species, "isNonstandard")) and ((not (JS.getp(species, "isNonstandard") == "Unobtainable")))):
				continue
			if requireMoves:
				var hasMovesInCurrentGen = self.dex.species.getMovePool(JS.getp(species, "id")).size
				if not (JS.truthy(hasMovesInCurrentGen)):
					continue
			if ((requiredType) and (not (JS.includes(JS.getp(species, "types"), requiredType)))):
				continue
			if ((JS.truthy(minSourceGen)) and ((JS.to_num(JS.getp(species, "gen")) < minSourceGen))):
				continue
			var num = JS.getp(species, "num")
			if (((num <= 0)) or (JS.includes(pool, num))):
				continue
			pool.append(num)
		self.poolsCacheKey = [requiredType, minSourceGen, ruleTable, requireMoves]
		self.cachedPool = JS.arr_slice(pool)
		self.cachedSpeciesPool = JS.arr_slice(speciesPool)
	else:
		var _it3 = self.dex.species.all()
		var _i4 = 0
		while _i4 < _it3.size():
			var species_2 = _it3[_i4]
			_i4 += 1
			if ((requiredType) and (not (JS.includes(JS.getp(species_2, "types"), requiredType)))):
				continue
			if ruleTable.isBannedSpecies(species_2, self.dex.species.get_(JS.getp(species_2, "baseSpecies"))):
				continue
			speciesPool.append(species_2)
			var num_2 = JS.getp(species_2, "num")
			if JS.includes(pool, num_2):
				continue
			pool.append(num_2)
		self.poolsCacheKey = [requiredType, minSourceGen, ruleTable, requireMoves]
		self.cachedPool = JS.arr_slice(pool)
		self.cachedSpeciesPool = JS.arr_slice(speciesPool)
	return {"pool": pool, "speciesPool": speciesPool}

func randomNPokemon(n = null, requiredType = null, minSourceGen = null, ruleTable = null, requireMoves = null):
	if requireMoves == null:
		requireMoves = false
	if ((requiredType) and (not (JS.getp(self.dex.types.get_(requiredType), "exists")))):
		JS.throw_error(JS.error(("\"" + requiredType + "\" is not a valid type."), "Error"))
		return null
	var _t1 = self.getPools(requiredType, minSourceGen, ruleTable, requireMoves)
	var pool = JS.getp(_t1, "pool")
	var speciesPool = JS.getp(_t1, "speciesPool")
	var isNotCustom = (not ruleTable)
	var hasDexNumber = {}
	var i = 0
	while (i < n):
		var num = self.sampleNoReplace(pool)
		JS.setp(hasDexNumber, num, i)
		i = i + 1
	var formes = []
	var _it2 = speciesPool
	var _i3 = 0
	while _i3 < _it2.size():
		var species = _it2[_i3]
		_i3 += 1
		if not (JS.has_key(hasDexNumber, JS.getp(species, "num"))):
			continue
		if ((isNotCustom) and ((((JS.to_num(JS.getp(species, "gen")) > JS.to_num(self.gen))) or (((JS.getp(species, "isNonstandard")) and ((not (JS.getp(species, "isNonstandard") == "Unobtainable")))))))):
			continue
		if ((requiredType) and (not (JS.includes(JS.getp(species, "types"), requiredType)))):
			continue
		if not (JS.truthy(JS.getp(formes, JS.getp(hasDexNumber, JS.getp(species, "num"))))):
			JS.setp(formes, JS.getp(hasDexNumber, JS.getp(species, "num")), [])
		JS.getp(formes, JS.getp(hasDexNumber, JS.getp(species, "num"))).append(JS.getp(species, "name"))
	if (formes.size() < n):
		JS.throw_error(JS.error(("Legal Pokemon forme count insufficient to support Max Team Size: (" + JS.string(formes.size()) + " / " + JS.string(n) + ")."), "Error"))
		return null
	var nPokemon = []
	var i_2 = 0
	while (i_2 < n):
		if not (JS.truthy(JS.getp(formes, i_2).size())):
			JS.throw_error(JS.error(("Invalid pokemon gen " + JS.string(self.gen) + ": " + JS.json_stringify(formes) + " numbers " + JS.json_stringify(hasDexNumber)), "Error"))
			return null
		nPokemon.append(self.sample(JS.getp(formes, i_2)))
		i_2 = i_2 + 1
	return nPokemon

func randomHCTeam():
	var hasCustomBans = self.hasDirectCustomBanlistChanges()
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var hasNonexistentBan = (ruleTable.check("nonexistent") if (hasCustomBans) else hasCustomBans)
	var hasNonexistentWhitelist = ((hasCustomBans) and (JS.seq(hasNonexistentBan, "")))
	if hasCustomBans:
		self.enforceNoDirectComplexBans()
	var doItemsExist = (JS.to_num(self.gen) > 1)
	var itemPool = []
	if doItemsExist:
		if not (hasCustomBans):
			var _f1 = func(item = null):
				return ((((JS.to_num(JS.getp(item, "gen")) <= JS.to_num(self.gen))) and (not (JS.getp(item, "isNonstandard")))))
			itemPool = JS.filter(([] + JS.iter(self.dex.items.all())), _f1)
		else:
			var hasAllItemsBan = ruleTable.check("tag:allitems")
			var _it2 = self.dex.items.all()
			var _i3 = 0
			while _i3 < _it2.size():
				var item_2 = _it2[_i3]
				_i3 += 1
				var banReason = ruleTable.check(("item:" + JS.string(JS.getp(item_2, "id"))))
				if banReason:
					continue
				if (((not JS.seq(banReason, ""))) and (JS.truthy(JS.getp(item_2, "id")))):
					if hasAllItemsBan:
						continue
					if JS.getp(item_2, "isNonstandard"):
						banReason = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(item_2, "isNonstandard")]))))
						if banReason:
							continue
						if (((not JS.seq(banReason, ""))) and ((not (JS.getp(item_2, "isNonstandard") == "Unobtainable")))):
							if hasNonexistentBan:
								continue
							if not (hasNonexistentWhitelist):
								continue
				itemPool.append(item_2)
			if ruleTable.check("item:noitem"):
				self.enforceCustomPoolSizeNoComplexBans("item", itemPool, self.maxTeamSize, "Max Team Size")
	var doAbilitiesExist = (((JS.to_num(self.gen) > 2)) and ((not (self.dex.currentMod == "gen7letsgo"))))
	var abilityPool = []
	if doAbilitiesExist:
		if not (hasCustomBans):
			var _f4 = func(ability = null):
				return ((((JS.to_num(JS.getp(ability, "gen")) <= JS.to_num(self.gen))) and (not (JS.getp(ability, "isNonstandard")))))
			abilityPool = JS.filter(([] + JS.iter(self.dex.abilities.all())), _f4)
		else:
			var hasAllAbilitiesBan = ruleTable.check("tag:allabilities")
			var _it5 = self.dex.abilities.all()
			var _i6 = 0
			while _i6 < _it5.size():
				var ability_2 = _it5[_i6]
				_i6 += 1
				var banReason_2 = ruleTable.check(("ability:" + JS.string(JS.getp(ability_2, "id"))))
				if banReason_2:
					continue
				if (not JS.seq(banReason_2, "")):
					if hasAllAbilitiesBan:
						continue
					if JS.getp(ability_2, "isNonstandard"):
						banReason_2 = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(ability_2, "isNonstandard")]))))
						if banReason_2:
							continue
						if (not JS.seq(banReason_2, "")):
							if hasNonexistentBan:
								continue
							if not (hasNonexistentWhitelist):
								continue
				abilityPool.append(ability_2)
			if ruleTable.check("ability:noability"):
				self.enforceCustomPoolSizeNoComplexBans("ability", abilityPool, self.maxTeamSize, "Max Team Size")
	var setMoveCount = ruleTable.maxMoveCount
	var movePool = []
	if not (hasCustomBans):
		var _f7 = func(move = null):
			return ((((((JS.to_num(JS.getp(move, "gen")) <= JS.to_num(self.gen))) and (not (JS.getp(move, "isNonstandard"))))) and (not (JS.getp(move, "name").begins_with("Hidden Power ")))))
		movePool = JS.filter(([] + JS.iter(self.dex.moves.all())), _f7)
	else:
		var hasAllMovesBan = ruleTable.check("tag:allmoves")
		var _it8 = self.dex.moves.all()
		var _i9 = 0
		while _i9 < _it8.size():
			var move_2 = _it8[_i9]
			_i9 += 1
			if JS.getp(move_2, "name").begins_with("Hidden Power "):
				continue
			var banReason_3 = ruleTable.check(("move:" + JS.string(JS.getp(move_2, "id"))))
			if banReason_3:
				continue
			if (not JS.seq(banReason_3, "")):
				if hasAllMovesBan:
					continue
				if JS.getp(move_2, "isNonstandard"):
					banReason_3 = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(move_2, "isNonstandard")]))))
					if banReason_3:
						continue
					if (((not JS.seq(banReason_3, ""))) and ((not (JS.getp(move_2, "isNonstandard") == "Unobtainable")))):
						if hasNonexistentBan:
							continue
						if not (hasNonexistentWhitelist):
							continue
			movePool.append(move_2)
		self.enforceCustomPoolSizeNoComplexBans("move", movePool, (self.maxTeamSize * setMoveCount), "Max Team Size * Max Move Count")
	var doNaturesExist = (JS.to_num(self.gen) > 2)
	var naturePool = []
	if doNaturesExist:
		if not (hasCustomBans):
			naturePool = ([] + JS.iter(self.dex.natures.all()))
		else:
			var hasAllNaturesBan = ruleTable.check("tag:allnatures")
			var _it10 = self.dex.natures.all()
			var _i11 = 0
			while _i11 < _it10.size():
				var nature = _it10[_i11]
				_i11 += 1
				var banReason_4 = ruleTable.check(("nature:" + JS.string(JS.getp(nature, "id"))))
				if banReason_4:
					continue
				if (((not JS.seq(banReason_4, ""))) and (JS.truthy(JS.getp(nature, "id")))):
					if hasAllNaturesBan:
						continue
					if JS.getp(nature, "isNonstandard"):
						banReason_4 = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(nature, "isNonstandard")]))))
						if banReason_4:
							continue
						if (((not JS.seq(banReason_4, ""))) and ((not (JS.getp(nature, "isNonstandard") == "Unobtainable")))):
							if hasNonexistentBan:
								continue
							if not (hasNonexistentWhitelist):
								continue
				naturePool.append(nature)
	var randomN = self.randomNPokemon(self.maxTeamSize, self.forceMonotype, null, (ruleTable if hasCustomBans else null))
	var team = []
	var _it12 = randomN
	var _i13 = 0
	while _i13 < _it12.size():
		var forme = _it12[_i13]
		_i13 += 1
		var species = self.dex.species.get_(forme)
		var item_3 = ""
		var itemData = null
		var isBadItem = null
		if doItemsExist:
			while true:
				itemData = self.sampleNoReplace(itemPool)
				item_3 = (null if JS.nullish(itemData) else JS.getp(itemData, "name"))
				var _t14 = item_3.begins_with("TR")
				isBadItem = (_t14 if (_t14) else JS.getp(itemData, "isPokeball"))
				if not (((((JS.truthy(isBadItem)) and (self.randomChance(19, 20)))) and ((itemPool.size() > JS.to_num(self.maxTeamSize))))):
					break
		var ability_3 = "No Ability"
		var abilityData = null
		if doAbilitiesExist:
			abilityData = self.sampleNoReplace(abilityPool)
			ability_3 = (null if JS.nullish(abilityData) else JS.getp(abilityData, "name"))
		var m = []
		while true:
			var move_3 = self.sampleNoReplace(movePool)
			m.append(JS.getp(move_3, "id"))
			if not ((m.size() < setMoveCount)):
				break
		var evs = {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}
		if JS.seq(self.gen, 6):
			var evpool = 510
			while true:
				var x = self.sample(PSDexMod.Dex.stats.ids())
				var y = self.random(JS.min_((256 - JS.to_num(JS.getp(evs, x))), (evpool + 1)))
				JS.setp(evs, x, JS.getp(evs, x) + y)
				evpool = evpool - y
				if not ((evpool > 0)):
					break
		else:
			var _it15 = PSDexMod.Dex.stats.ids()
			var _i16 = 0
			while _i16 < _it15.size():
				var x_2 = _it15[_i16]
				_i16 += 1
				JS.setp(evs, x_2, self.random(256))
		var ivs = {"hp": self.random(32), "atk": self.random(32), "def": self.random(32), "spa": self.random(32), "spd": self.random(32), "spe": self.random(32)}
		var nature_2 = ""
		if ((doNaturesExist) and ((naturePool.size() > 0))):
			nature_2 = JS.getp(self.sample(naturePool), "name")
		var mbstmin = 1307
		var stats = JS.getp(species, "baseStats")
		var mbst = ((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 31) + 21) + 100)) + 10)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "def")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 31) + 21) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 31) + 21) + 100)) + 5)
		var level = null
		if JS.truthy(self.adjustLevel):
			level = self.adjustLevel
		else:
			level = JS.floor_(JS.div((100 * mbstmin), mbst))
			while (level < 100):
				mbst = JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 31) + 21) + 100)) * level), 100) + 10))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 31) + 21) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "def")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 31) + 21) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 31) + 21) + 100)) * level), 100) + 5))
				if (mbst >= mbstmin):
					break
				level = level + 1
		var happiness = self.random(256)
		var shiny = self.randomChance(1, 1024)
		var set_ = {"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "gender": (JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "item": item_3, "ability": ability_3, "moves": m, "evs": evs, "ivs": ivs, "nature": nature_2, "level": level, "happiness": happiness, "shiny": shiny}
		if JS.seq(self.gen, 9):
			if self.forceTeraType:
				JS.setp(set_, "teraType", self.forceTeraType)
			else:
				JS.setp(set_, "teraType", self.sample(self.dex.types.names()))
		team.append(set_)
	return team

func randomFactorySet(species = null, teamData = null, tier = null):
	var id = JS.invoke(PSDexMod.toID, [JS.getp(species, "name")])
	var setList = JS.getp(JS.getp(JS.getp(self.randomFactorySets, tier), id), "sets")
	var itemsLimited = ["choicespecs", "choiceband", "choicescarf"]
	var movesLimited = {"stealthrock": "stealthRock", "stoneaxe": "stealthRock", "spikes": "spikes", "ceaselessedge": "spikes", "toxicspikes": "toxicSpikes", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var abilitiesLimited = {"toxicdebris": "toxicSpikes"}
	var effectivePool = []
	var _it1 = setList
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var reject = false
		if ((JS.getp(set_, "wantsTera")) and (JS.truthy(JS.getp(teamData, "wantsTeraCount")))):
			continue
		var allowedItems = []
		var _it3 = JS.getp(set_, "item")
		var _i4 = 0
		while _i4 < _it3.size():
			var itemString = _it3[_i4]
			_i4 += 1
			var itemId = JS.invoke(PSDexMod.toID, [itemString])
			if ((JS.includes(itemsLimited, itemId)) and (JS.truthy(JS.getp(JS.getp(teamData, "has"), itemId)))):
				continue
			allowedItems.append(itemString)
		if not (JS.truthy(allowedItems.size())):
			continue
		var item = self.sample(allowedItems)
		var abilityId = JS.invoke(PSDexMod.toID, [self.sample(JS.getp(set_, "ability"))])
		if ((JS.getp(abilitiesLimited, abilityId)) and (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(abilitiesLimited, abilityId))))):
			continue
		var moves = []
		var _it5 = JS.getp(set_, "moves")
		var _i6 = 0
		while _i6 < _it5.size():
			var move = _it5[_i6]
			_i6 += 1
			var allowedMoves = []
			var _it7 = move
			var _i8 = 0
			while _i8 < _it7.size():
				var m = _it7[_i8]
				_i8 += 1
				var moveId = JS.invoke(PSDexMod.toID, [m])
				if ((JS.getp(movesLimited, moveId)) and (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(movesLimited, moveId))))):
					continue
				allowedMoves.append(m)
			if not (JS.truthy(allowedMoves.size())):
				reject = true
				break
			moves.append(self.sample(allowedMoves))
		if reject:
			continue
		effectivePool.append({"set": set_, "moves": moves, "item": item})
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it9 = setList
		var _i10 = 0
		while _i10 < _it9.size():
			var set__2 = _it9[_i10]
			_i10 += 1
			effectivePool.append({"set": set__2})
	var setData = self.sample(effectivePool)
	var _f11 = func(a = null, b = null):
		return (a + JS.getp(JS.getp(b, "set"), "weight"))
	var total = JS.reduce(effectivePool, _f11, 0)
	var setRand = self.random(total)
	var cur = 0
	var _it12 = effectivePool
	var _i13 = 0
	while _i13 < _it12.size():
		var set__3 = _it12[_i13]
		_i13 += 1
		cur = cur + JS.getp(JS.getp(set__3, "set"), "weight")
		if (cur > setRand):
			setData = set__3
			break
	var moves_2 = []
	var _it14 = JS.iter(JS.entries_of(JS.getp(JS.getp(setData, "set"), "moves")))
	var _i15 = 0
	while _i15 < _it14.size():
		var _t16 = _it14[_i15]
		var i = JS.getp(_t16, 0)
		var moveSlot = JS.getp(_t16, 1)
		_i15 += 1
		moves_2.append((JS.getp(JS.getp(setData, "moves"), i) if JS.truthy(JS.getp(setData, "moves")) else self.sample(moveSlot)))
	var item_2 = (JS.getp(setData, "item") if (JS.getp(setData, "item")) else self.sample(JS.getp(JS.getp(setData, "set"), "item")))
	var _t19 = (JS.getp(species, "battleOnly") if (JS.type_of(JS.getp(species, "battleOnly")) == "string") else JS.getp(species, "name"))
	var _t20 = self.sample(JS.getp(JS.getp(setData, "set"), "teraType"))
	var _t17 = (JS.getp(JS.getp(setData, "set"), "gender") if (JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	var _t21 = (_t17 if (_t17) else (("F" if (tier == "OU") else "")))
	var _t22 = self.sample(JS.getp(JS.getp(setData, "set"), "ability"))
	var _t23 = (JS.getp(JS.getp(setData, "set"), "shiny") if (JS.getp(JS.getp(setData, "set"), "shiny")) else self.randomChance(1, 1024))
	var _t24 = (self.adjustLevel if JS.truthy(self.adjustLevel) else ((5 if (tier == "LC") else 100)))
	var _t25 = JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(JS.getp(setData, "set"), "evs")])
	var _t26 = JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(JS.getp(setData, "set"), "ivs")])
	var _t18 = self.sample(JS.getp(JS.getp(setData, "set"), "nature"))
	return {"name": JS.getp(species, "baseSpecies"), "species": _t19, "teraType": _t20, "gender": _t21, "item": item_2, "ability": _t22, "shiny": _t23, "level": _t24, "happiness": 255, "evs": _t25, "ivs": _t26, "nature": (_t18 if (_t18) else "Serious"), "moves": moves_2, "wantsTera": JS.getp(JS.getp(setData, "set"), "wantsTera")}

func randomFactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = (depth >= 12)
	if not (self.factoryTier):
		self.factoryTier = self.sample(["Uber", "OU", "UU", "RU", "NU", "PU"])
	var tierValues = {"Uber": 5, "OU": 4, "UUBL": 4, "UU": 3, "RUBL": 3, "RU": 2, "NUBL": 2, "NU": 1, "PUBL": 1, "PU": 0}
	var pokemon = []
	var pokemonPool = JS.keys(JS.getp(self.randomFactorySets, self.factoryTier))
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "has": {}, "wantsTeraCount": 0, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var resistanceAbilities = {"dryskin": ["Water"], "waterabsorb": ["Water"], "stormdrain": ["Water"], "flashfire": ["Fire"], "heatproof": ["Fire"], "waterbubble": ["Fire"], "wellbakedbody": ["Fire"], "lightningrod": ["Electric"], "motordrive": ["Electric"], "voltabsorb": ["Electric"], "sapsipper": ["Grass"], "thickfat": ["Ice", "Fire"], "eartheater": ["Ground"], "levitate": ["Ground"]}
	var movesLimited = {"stealthrock": "stealthRock", "stoneaxe": "stealthRock", "spikes": "spikes", "ceaselessedge": "spikes", "toxicspikes": "toxicSpikes", "rapidspin": "hazardClear", "defog": "hazardClear"}
	var abilitiesLimited = {"toxicdebris": "toxicSpikes"}
	var limitFactor = JS.ceil_(JS.div(self.maxTeamSize, 6))
	var shuffledSpecies = []
	var _it1 = pokemonPool
	var _i2 = 0
	while _i2 < _it1.size():
		var speciesName = _it1[_i2]
		_i2 += 1
		var sortObject = {"speciesName": speciesName, "score": JS.num(pow(JS.call_method(self.prng, "random", []), (JS.div(1, JS.getp(JS.getp(JS.getp(self.randomFactorySets, self.factoryTier), speciesName), "weight")))))}
		shuffledSpecies.append(sortObject)
	var _f3 = func(a = null, b = null):
		return (JS.getp(a, "score") - JS.getp(b, "score"))
	JS.sort(shuffledSpecies, _f3)
	while ((JS.truthy(shuffledSpecies.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(JS.getp(shuffledSpecies.pop_back(), "speciesName"))
		if not (JS.getp(species, "exists")):
			continue
		if ((((JS.has_key(tierValues, self.factoryTier)) and (JS.has_key(tierValues, JS.getp(species, "tier"))))) and ((JS.to_num(JS.getp(tierValues, JS.getp(species, "tier"))) > JS.to_num(JS.getp(tierValues, self.factoryTier))))):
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
		if ((not (JS.getp(teamData, "forceResult"))) and (not (self.forceMonotype))):
			var _it6 = self.dex.types.names()
			var _i7 = 0
			while _i7 < _it6.size():
				var typeName = _it6[_i7]
				_i7 += 1
				if (((self.dex.getEffectiveness(typeName, species) > 0)) and (self.dex.getImmunity(typeName, types))):
					if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), typeName)) >= (3 * limitFactor)):
						skip = true
						break
		if skip:
			continue
		var set_ = self.randomFactorySet(species, teamData, self.factoryTier)
		if not (JS.truthy(set_)):
			continue
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		if (((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Drizzle"))):
			typeCombo = JS.getp(set_, "ability")
		if ((not (self.forceMonotype)) and ((JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) >= limitFactor))):
			continue
		pokemon.append(set_)
		var _it8 = types
		var _i9 = 0
		while _i9 < _it8.size():
			var type_2 = _it8[_i9]
			_i9 += 1
			if JS.has_key(JS.getp(teamData, "typeCount"), type_2):
				JS.setp(JS.getp(teamData, "typeCount"), type_2, JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type_2)) + 1)
			else:
				JS.setp(JS.getp(teamData, "typeCount"), type_2, 1)
		if JS.has_key(JS.getp(teamData, "typeComboCount"), typeCombo):
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) + 1)
		else:
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, 1)
		JS.setp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"), 1)
		JS.setp(JS.getp(teamData, "has"), JS.invoke(PSDexMod.toID, [JS.getp(set_, "item")]), 1)
		if JS.getp(set_, "wantsTera"):
			if not (JS.truthy(JS.getp(teamData, "wantsTeraCount"))):
				JS.setp(teamData, "wantsTeraCount", 0)
			JS.setp(teamData, "wantsTeraCount", JS.to_num(JS.getp(teamData, "wantsTeraCount")) + 1)
		var _it10 = JS.getp(set_, "moves")
		var _i11 = 0
		while _i11 < _it10.size():
			var move = _it10[_i11]
			_i11 += 1
			var moveId = JS.invoke(PSDexMod.toID, [move])
			if JS.getp(movesLimited, moveId):
				JS.setp(JS.getp(teamData, "has"), JS.getp(movesLimited, moveId), 1)
		var ability = self.dex.abilities.get_(JS.getp(set_, "ability"))
		if JS.getp(abilitiesLimited, JS.getp(ability, "id")):
			JS.setp(JS.getp(teamData, "has"), JS.getp(abilitiesLimited, JS.getp(ability, "id")), 1)
		var _it12 = self.dex.types.names()
		var _i13 = 0
		while _i13 < _it12.size():
			var typeName_2 = _it12[_i13]
			_i13 += 1
			var typeMod = self.dex.getEffectiveness(typeName_2, types)
			if (((((typeMod < 0)) or ((null if JS.nullish(JS.getp(resistanceAbilities, JS.getp(ability, "id"))) else JS.includes(JS.getp(resistanceAbilities, JS.getp(ability, "id")), typeName_2))))) or (not (self.dex.getImmunity(typeName_2, types)))):
				JS.setp(JS.getp(teamData, "resistances"), typeName_2, 1)
			elif (typeMod > 0):
				JS.setp(JS.getp(teamData, "weaknesses"), typeName_2, (((JS.getp(JS.getp(teamData, "weaknesses"), typeName_2) if JS.truthy(JS.getp(JS.getp(teamData, "weaknesses"), typeName_2)) else 0)) + 1))
	if ((not (JS.getp(teamData, "forceResult"))) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		depth = depth + 1
		return self.randomFactoryTeam(side, depth)
	if ((not (JS.getp(teamData, "forceResult"))) and (not (self.forceMonotype))):
		for _k14 in JS.keys(JS.getp(teamData, "weaknesses")):
			var type_3 = _k14
			if JS.truthy(JS.getp(JS.getp(teamData, "resistances"), type_3)):
				continue
			if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), type_3)) >= (3 * limitFactor)):
				depth = depth + 1
				return self.randomFactoryTeam(side, depth)
		if ((not (JS.truthy(JS.getp(JS.getp(teamData, "has"), "stealthRock")))) and ((not (self.factoryTier == "Uber")))):
			depth = depth + 1
			return self.randomFactoryTeam(side, depth)
	return pokemon

func randomBSSFactorySet(species = null, teamData = null):
	var id = JS.invoke(PSDexMod.toID, [JS.getp(species, "name")])
	var setList = JS.getp(JS.getp(self.randomBSSFactorySets, id), "sets")
	var movesMax = {"batonpass": 1, "stealthrock": 1, "toxicspikes": 1, "trickroom": 1, "auroraveil": 1}
	var weatherAbilities = ["drizzle", "drought", "snowwarning", "sandstream"]
	var terrainAbilities = {"electricsurge": "electric", "psychicsurge": "psychic", "grassysurge": "grassy", "seedsower": "grassy", "mistysurge": "misty"}
	var terrainItemsRequire = {"electricseed": "electric", "psychicseed": "psychic", "grassyseed": "grassy", "mistyseed": "misty"}
	var maxWantsTera = 2
	var effectivePool = []
	var _it1 = JS.iter(setList)
	var _i2 = 0
	while _i2 < _it1.size():
		var curSet = _it1[_i2]
		_i2 += 1
		var reject = false
		if ((((JS.truthy(JS.getp(curSet, "wantsTera"))) and (JS.truthy(JS.getp(teamData, "wantsTeraCount"))))) and ((JS.to_num(JS.getp(teamData, "wantsTeraCount")) >= maxWantsTera))):
			continue
		if ((JS.getp(teamData, "weather")) and (JS.includes(weatherAbilities, JS.getp(curSet, "ability")))):
			continue
		if JS.getp(terrainAbilities, JS.getp(curSet, "ability")):
			if not (JS.truthy(JS.getp(teamData, "terrain"))):
				JS.setp(teamData, "terrain", [])
			JS.getp(teamData, "terrain").append(JS.getp(terrainAbilities, JS.getp(curSet, "ability")))
		var _it3 = JS.iter(JS.getp(curSet, "item"))
		var _i4 = 0
		while _i4 < _it3.size():
			var item = _it3[_i4]
			_i4 += 1
			if ((JS.getp(terrainItemsRequire, item)) and (not ((null if JS.nullish(JS.getp(teamData, "terrain")) else JS.call_method(JS.getp(teamData, "terrain"), "includes", [JS.getp(terrainItemsRequire, item)]))))):
				reject = true
				break
		var curSetMoveVariants = []
		var _it5 = JS.iter(JS.getp(curSet, "moves"))
		var _i6 = 0
		while _i6 < _it5.size():
			var move = _it5[_i6]
			_i6 += 1
			var variantIndex = self.random(JS.getp(move, "length"))
			var moveId = JS.invoke(PSDexMod.toID, [JS.getp(move, variantIndex)])
			if ((JS.truthy(JS.getp(movesMax, moveId))) and ((JS.to_num(JS.getp(JS.getp(teamData, "has"), moveId)) >= JS.to_num(JS.getp(movesMax, moveId))))):
				reject = true
				break
			curSetMoveVariants.append(variantIndex)
		if reject:
			continue
		var set_ = {"set": curSet, "moveVariants": curSetMoveVariants}
		effectivePool.append(set_)
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it7 = JS.iter(setList)
		var _i8 = 0
		while _i8 < _it7.size():
			var curSet_2 = _it7[_i8]
			_i8 += 1
			effectivePool.append({"set": curSet_2})
	var setData = self.sample(effectivePool)
	var _f9 = func(a = null, b = null):
		return (a + JS.getp(JS.getp(b, "set"), "weight"))
	var total = JS.reduce(effectivePool, _f9, 0)
	var setRand = self.random(total)
	var cur = 0
	var _it10 = effectivePool
	var _i11 = 0
	while _i11 < _it10.size():
		var set__2 = _it10[_i11]
		_i11 += 1
		cur = cur + JS.getp(JS.getp(set__2, "set"), "weight")
		if (cur > setRand):
			setData = set__2
			break
	var moves = []
	var _it12 = JS.iter(JS.entries_of(JS.getp(JS.getp(setData, "set"), "moves")))
	var _i13 = 0
	while _i13 < _it12.size():
		var _t14 = _it12[_i13]
		var i = JS.getp(_t14, 0)
		var moveSlot = JS.getp(_t14, 1)
		_i13 += 1
		moves.append((JS.getp(moveSlot, JS.getp(JS.getp(setData, "moveVariants"), i)) if JS.truthy(JS.getp(setData, "moveVariants")) else self.sample(moveSlot)))
	var _t17 = (JS.getp(JS.getp(setData, "set"), "species") if (JS.getp(JS.getp(setData, "set"), "species")) else JS.getp(species, "baseSpecies"))
	var _t18 = (self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "teraType")))
	var _t15 = (JS.getp(JS.getp(setData, "set"), "gender") if (JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	var _t19 = (_t15 if (_t15) else (("M" if self.randomChance(1, 2) else "F")))
	var _t16 = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "item"))
	return {"name": _t17, "species": JS.getp(JS.getp(setData, "set"), "species"), "teraType": _t18, "gender": _t19, "item": (_t16 if (_t16) else ""), "ability": self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "ability")), "shiny": self.randomChance(1, 1024), "level": 50, "happiness": 255, "evs": JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(JS.getp(setData, "set"), "evs")]), "ivs": JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(JS.getp(setData, "set"), "ivs")]), "nature": (JS.getp(JS.getp(setData, "set"), "nature") if (JS.getp(JS.getp(setData, "set"), "nature")) else "Serious"), "moves": moves, "wantsTera": JS.getp(JS.getp(setData, "set"), "wantsTera")}

func randomBSSFactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = (depth >= 4)
	var pokemon = []
	var pokemonPool = JS.keys(self.randomBSSFactorySets)
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "has": {}, "wantsTeraCount": 0, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var weatherAbilitiesSet = {"drizzle": "raindance", "drought": "sunnyday", "snowwarning": "hail", "sandstream": "sandstorm"}
	var resistanceAbilities = {"waterabsorb": ["Water"], "flashfire": ["Fire"], "lightningrod": ["Electric"], "voltabsorb": ["Electric"], "thickfat": ["Ice", "Fire"], "levitate": ["Ground"]}
	var limitFactor = JS.ceil_(JS.div(self.maxTeamSize, 6))
	var shuffledSpecies = []
	var _it1 = pokemonPool
	var _i2 = 0
	while _i2 < _it1.size():
		var speciesName = _it1[_i2]
		_i2 += 1
		var sortObject = {"speciesName": speciesName, "score": JS.num(pow(JS.call_method(self.prng, "random", []), (JS.div(1, JS.getp(JS.getp(self.randomBSSFactorySets, speciesName), "weight")))))}
		shuffledSpecies.append(sortObject)
	var _f3 = func(a = null, b = null):
		return (JS.getp(a, "score") - JS.getp(b, "score"))
	JS.sort(shuffledSpecies, _f3)
	while ((JS.truthy(shuffledSpecies.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(JS.getp(shuffledSpecies.pop_back(), "speciesName"))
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
		if JS.getp(set_, "wantsTera"):
			if not (JS.truthy(JS.getp(teamData, "wantsTeraCount"))):
				JS.setp(teamData, "wantsTeraCount", 0)
			JS.setp(teamData, "wantsTeraCount", JS.to_num(JS.getp(teamData, "wantsTeraCount")) + 1)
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

func randomDraftFactoryTeam(side = null):
	self.enforceNoDirectCustomBanlistChanges()
	if JS.seq(self.rdfMatchupIndex, -1):
		self.rdfMatchupIndex = self.random(0, JS.getp(self.randomDraftFactoryMatchups, "length"))
	if JS.seq(self.rdfMatchupSide, -1):
		self.rdfMatchupSide = self.random(0, 2)
	var matchup = JS.getp(self.randomDraftFactoryMatchups, self.rdfMatchupIndex)
	var team = PSTeamsMod.Teams.unpack(JS.getp(matchup, self.rdfMatchupSide))
	if not (JS.truthy(team)):
		JS.throw_error(JS.error(("Invalid team for draft factory matchup " + JS.string(self.rdfMatchupIndex)), "Error"))
		return null
	self.rdfMatchupSide = (1 - self.rdfMatchupSide)
	var _f1 = func(set_ = null):
		var species = self.dex.species.get_(JS.getp(set_, "species"))
		if JS.truthy(JS.getp(species, "battleOnly")):
			if (not (JS.type_of(JS.getp(species, "battleOnly")) == "string")):
				JS.throw_error(JS.error(("Invalid species " + JS.getp(species, "name") + " for draft factory matchup " + JS.string(self.rdfMatchupIndex) + " team " + JS.string(self.rdfMatchupSide)), "Error"))
				return null
			species = self.dex.species.get_(JS.getp(species, "battleOnly"))
		return {"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "gender": JS.getp(set_, "gender"), "moves": JS.getp(set_, "moves"), "ability": JS.getp(set_, "ability"), "evs": JS.getp(set_, "evs"), "ivs": JS.getp(set_, "ivs"), "item": JS.getp(set_, "item"), "level": (self.adjustLevel if JS.truthy(self.adjustLevel) else JS.getp(set_, "level")), "shiny": (not not (JS.getp(set_, "shiny"))), "nature": JS.getp(set_, "nature"), "teraType": JS.getp(set_, "teraType"), "teraCaptain": (JS.getp(set_, "name") == "Tera Captain")}
	return JS.map(team, _f1)

func random1v1FactorySet(species = null, teamData = null):
	var setList = JS.getp(JS.getp(self.random1v1FactorySets, JS.getp(species, "name")), "sets")
	var movesLimited = {}
	var abilitiesLimited = {}
	var effectivePool = []
	var _it1 = setList
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		var reject = false
		var allowedItems = []
		var ogItem = JS.getp(set_, "item")
		if not ((ogItem is Array)):
			ogItem = [ogItem]
		var _it3 = ogItem
		var _i4 = 0
		while _i4 < _it3.size():
			var itemString = _it3[_i4]
			_i4 += 1
			var itemId = JS.invoke(PSDexMod.toID, [itemString])
			if JS.truthy(JS.getp(JS.getp(teamData, "has"), itemId)):
				continue
			JS.setp(JS.getp(teamData, "has"), itemId, 1)
			allowedItems.append(itemString)
		if not (JS.truthy(allowedItems.size())):
			continue
		var item = self.sample(allowedItems)
		var abilityId = JS.invoke(PSDexMod.toID, [self.sample(JS.getp(set_, "ability"))])
		if ((JS.getp(abilitiesLimited, abilityId)) and (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(abilitiesLimited, abilityId))))):
			continue
		var moves = []
		var _it5 = JS.getp(set_, "moves")
		var _i6 = 0
		while _i6 < _it5.size():
			var move = _it5[_i6]
			_i6 += 1
			var allowedMoves = []
			var _it7 = move
			var _i8 = 0
			while _i8 < _it7.size():
				var m = _it7[_i8]
				_i8 += 1
				var moveId = JS.invoke(PSDexMod.toID, [m])
				if ((JS.getp(movesLimited, moveId)) and (JS.truthy(JS.getp(JS.getp(teamData, "has"), JS.getp(movesLimited, moveId))))):
					continue
				allowedMoves.append(m)
			if not (JS.truthy(allowedMoves.size())):
				reject = true
				break
			moves.append(self.sample(allowedMoves))
		if reject:
			continue
		effectivePool.append({"set": set_, "moves": moves, "item": item})
	if not (JS.truthy(effectivePool.size())):
		if not (JS.getp(teamData, "forceResult")):
			return JS.NULL
		var _it9 = setList
		var _i10 = 0
		while _i10 < _it9.size():
			var set__2 = _it9[_i10]
			_i10 += 1
			effectivePool.append({"set": set__2})
	var setData = self.sample(effectivePool)
	var _f11 = func(a = null, b = null):
		return (a + JS.getp(JS.getp(b, "set"), "weight"))
	var total = JS.reduce(effectivePool, _f11, 0)
	var setRand = self.random(total)
	var cur = 0
	var _it12 = effectivePool
	var _i13 = 0
	while _i13 < _it12.size():
		var set__3 = _it12[_i13]
		_i13 += 1
		cur = cur + JS.getp(JS.getp(set__3, "set"), "weight")
		if (cur > setRand):
			setData = set__3
			break
	var moves_2 = []
	var _it14 = JS.iter(JS.entries_of(JS.getp(JS.getp(setData, "set"), "moves")))
	var _i15 = 0
	while _i15 < _it14.size():
		var _t16 = _it14[_i15]
		var i = JS.getp(_t16, 0)
		var moveSlot = JS.getp(_t16, 1)
		_i15 += 1
		moves_2.append((JS.getp(JS.getp(setData, "moves"), i) if JS.truthy(JS.getp(setData, "moves")) else self.sample(moveSlot)))
	var item_2 = (JS.getp(setData, "item") if (JS.getp(setData, "item")) else self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "item")))
	var _t20 = (JS.getp(species, "battleOnly") if (JS.type_of(JS.getp(species, "battleOnly")) == "string") else JS.getp(species, "name"))
	var _t17 = (JS.getp(JS.getp(setData, "set"), "gender") if (JS.getp(JS.getp(setData, "set"), "gender")) else JS.getp(species, "gender"))
	var _t21 = (_t17 if (_t17) else self.sample(["M", "F"]))
	var _t22 = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "ability"))
	var _t23 = (JS.getp(JS.getp(setData, "set"), "shiny") if (JS.getp(JS.getp(setData, "set"), "shiny")) else self.randomChance(1, 1024))
	var _t18 = (self.adjustLevel if JS.truthy(self.adjustLevel) else JS.getp(JS.getp(setData, "set"), "level"))
	var _t24 = (_t18 if JS.truthy(_t18) else 100)
	var _t25 = JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(JS.getp(setData, "set"), "evs")])
	var _t26 = JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(JS.getp(setData, "set"), "ivs")])
	var _t19 = self.sampleIfArray(JS.getp(JS.getp(setData, "set"), "nature"))
	return {"name": JS.getp(species, "baseSpecies"), "species": _t20, "gender": _t21, "item": item_2, "ability": _t22, "shiny": _t23, "level": _t24, "happiness": 255, "evs": _t25, "ivs": _t26, "nature": (_t19 if (_t19) else "Serious"), "moves": moves_2}

func random1v1FactoryTeam(side = null, depth = null):
	if depth == null:
		depth = 0
	self.enforceNoDirectCustomBanlistChanges()
	var forceResult = (depth >= 12)
	var pokemon = []
	var pokemonPool = JS.keys(self.random1v1FactorySets)
	var teamData = {"typeCount": {}, "typeComboCount": {}, "baseFormes": {}, "has": {}, "forceResult": forceResult, "weaknesses": {}, "resistances": {}}
	var movesLimited = {}
	var abilitiesLimited = {}
	var limitFactor = JS.ceil_(JS.div(self.maxTeamSize, 3))
	var shuffledSpecies = []
	var _it1 = pokemonPool
	var _i2 = 0
	while _i2 < _it1.size():
		var speciesName = _it1[_i2]
		_i2 += 1
		var sortObject = {"speciesName": speciesName, "score": JS.num(pow(JS.call_method(self.prng, "random", []), (JS.div(1, JS.getp(JS.getp(self.random1v1FactorySets, speciesName), "weight")))))}
		shuffledSpecies.append(sortObject)
	var _f3 = func(a = null, b = null):
		return (JS.getp(a, "score") - JS.getp(b, "score"))
	JS.sort(shuffledSpecies, _f3)
	while ((JS.truthy(shuffledSpecies.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(JS.getp(shuffledSpecies.pop_back(), "speciesName"))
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
				if (((JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type)) >= limitFactor)) and (self.randomChance(4, 5))):
					skip = true
					break
		if skip:
			continue
		if ((not (JS.getp(teamData, "forceResult"))) and (not (self.forceMonotype))):
			var _it6 = self.dex.types.names()
			var _i7 = 0
			while _i7 < _it6.size():
				var typeName = _it6[_i7]
				_i7 += 1
				if (((self.dex.getEffectiveness(typeName, species) > 0)) and (self.dex.getImmunity(typeName, types))):
					if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), typeName)) >= limitFactor):
						skip = true
						break
		if skip:
			continue
		var set_ = self.random1v1FactorySet(species, teamData)
		if not (JS.truthy(set_)):
			continue
		JS.setp(JS.getp(teamData, "has"), JS.invoke(PSDexMod.toID, [JS.getp(set_, "item")]), 1)
		var atkEVs = JS.getp(JS.getp(set_, "evs"), "atk")
		var spaEVs = JS.getp(JS.getp(set_, "evs"), "spa")
		var _f8 = func(x = null):
			return JS.getp(self.dex.moves.get_(x), "category")
		var _f9 = func(x_2 = null):
			return (x_2 == "Physical")
		var physMoveCount = JS.filter(JS.map(JS.getp(set_, "moves"), _f8), _f9).size()
		var _f10 = func(x_3 = null):
			return JS.getp(self.dex.moves.get_(x_3), "category")
		var _f11 = func(x_4 = null):
			return (x_4 == "Special")
		var specMoveCount = JS.filter(JS.map(JS.getp(set_, "moves"), _f10), _f11).size()
		var _f12 = func(x_5 = null):
			return self.dex.moves.get_(x_5)
		var _f15 = func(x_6 = null):
			var _t13 = (JS.getp(x_6, "target") == "self")
			var _t14 = (((null if JS.nullish(JS.getp(x_6, "boosts")) else JS.getp(JS.getp(x_6, "boosts"), "atk")) if (_t13) else _t13))
			return (_t14 if JS.truthy(_t14) else (((JS.seq(JS.getp(x_6, "id"), "curse")) and (not (JS.includes(JS.getp(species, "types"), "Ghost"))))))
		var atkBoostingMoves = JS.filter(JS.map(JS.getp(set_, "moves"), _f12), _f15).size()
		var _f16 = func(x_7 = null):
			return self.dex.moves.get_(x_7)
		var _f19 = func(x_8 = null):
			var _t17 = (JS.getp(x_8, "target") == "self")
			var _t18 = (((null if JS.nullish(JS.getp(x_8, "boosts")) else JS.getp(JS.getp(x_8, "boosts"), "spa")) if (_t17) else _t17))
			return (_t18 if JS.truthy(_t18) else JS.seq(JS.getp(x_8, "id"), "takeheart"))
		var spaBoostingMoves = JS.filter(JS.map(JS.getp(set_, "moves"), _f16), _f19).size()
		if ((JS.truthy(JS.getp(JS.getp(teamData, "has"), "physical"))) and (((((JS.truthy(atkEVs)) or ((physMoveCount >= 2)))) or (JS.truthy(atkBoostingMoves))))):
			continue
		if ((JS.truthy(JS.getp(JS.getp(teamData, "has"), "special"))) and (((((JS.truthy(spaEVs)) or ((specMoveCount >= 2)))) or (JS.truthy(spaBoostingMoves))))):
			continue
		if not (JS.truthy(JS.getp(JS.getp(teamData, "has"), "physical"))):
			JS.setp(JS.getp(teamData, "has"), "physical", 0)
		if not (JS.truthy(JS.getp(JS.getp(teamData, "has"), "special"))):
			JS.setp(JS.getp(teamData, "has"), "special", 0)
		if ((((JS.truthy(atkEVs)) or ((physMoveCount >= 2)))) or (JS.truthy(atkBoostingMoves))):
			JS.setp(JS.getp(teamData, "has"), "physical", JS.to_num(JS.getp(JS.getp(teamData, "has"), "physical")) + 1)
		if ((((JS.truthy(spaEVs)) or ((specMoveCount >= 2)))) or (JS.truthy(spaBoostingMoves))):
			JS.setp(JS.getp(teamData, "has"), "special", JS.to_num(JS.getp(JS.getp(teamData, "has"), "special")) + 1)
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		if (((JS.getp(set_, "ability") == "Drought")) or ((JS.getp(set_, "ability") == "Drizzle"))):
			typeCombo = JS.getp(set_, "ability")
		if ((not (self.forceMonotype)) and ((JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) >= limitFactor))):
			continue
		pokemon.append(set_)
		var _it20 = types
		var _i21 = 0
		while _i21 < _it20.size():
			var type_2 = _it20[_i21]
			_i21 += 1
			if JS.has_key(JS.getp(teamData, "typeCount"), type_2):
				JS.setp(JS.getp(teamData, "typeCount"), type_2, JS.to_num(JS.getp(JS.getp(teamData, "typeCount"), type_2)) + 1)
			else:
				JS.setp(JS.getp(teamData, "typeCount"), type_2, 1)
		if JS.has_key(JS.getp(teamData, "typeComboCount"), typeCombo):
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, JS.to_num(JS.getp(JS.getp(teamData, "typeComboCount"), typeCombo)) + 1)
		else:
			JS.setp(JS.getp(teamData, "typeComboCount"), typeCombo, 1)
		JS.setp(JS.getp(teamData, "baseFormes"), JS.getp(species, "baseSpecies"), 1)
		JS.setp(JS.getp(teamData, "has"), JS.invoke(PSDexMod.toID, [JS.getp(set_, "item")]), 1)
		var _it22 = JS.getp(set_, "moves")
		var _i23 = 0
		while _i23 < _it22.size():
			var move = _it22[_i23]
			_i23 += 1
			var moveId = JS.invoke(PSDexMod.toID, [move])
			if JS.getp(movesLimited, moveId):
				JS.setp(JS.getp(teamData, "has"), JS.getp(movesLimited, moveId), 1)
		var ability = self.dex.abilities.get_(JS.getp(set_, "ability"))
		if JS.getp(abilitiesLimited, JS.getp(ability, "id")):
			JS.setp(JS.getp(teamData, "has"), JS.getp(abilitiesLimited, JS.getp(ability, "id")), 1)
		var _it24 = self.dex.types.names()
		var _i25 = 0
		while _i25 < _it24.size():
			var typeName_2 = _it24[_i25]
			_i25 += 1
			var typeMod = self.dex.getEffectiveness(typeName_2, types)
			if (typeMod > 0):
				JS.setp(JS.getp(teamData, "weaknesses"), typeName_2, (((JS.getp(JS.getp(teamData, "weaknesses"), typeName_2) if JS.truthy(JS.getp(JS.getp(teamData, "weaknesses"), typeName_2)) else 0)) + 1))
	if ((not (JS.getp(teamData, "forceResult"))) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		depth = depth + 1
		return self.random1v1FactoryTeam(side, depth)
	if ((not (JS.getp(teamData, "forceResult"))) and (not (self.forceMonotype))):
		for _k26 in JS.keys(JS.getp(teamData, "weaknesses")):
			var type_3 = _k26
			if (JS.to_num(JS.getp(JS.getp(teamData, "weaknesses"), type_3)) >= limitFactor):
				depth = depth + 1
				return self.random1v1FactoryTeam(side, depth)
	return pokemon

