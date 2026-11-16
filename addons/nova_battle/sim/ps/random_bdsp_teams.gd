class_name PSRandomBDSPTeams
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen8bdsp/teams.ts (RandomBDSPTeams).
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
var randomData = null
var moveEnforcementCheckers = null
var poolsCacheKey = null
var cachedPool = null
var cachedSpeciesPool = null
const _CTOR_FIELDS_PSRandomBDSPTeams = {"adjustLevel": true, "cachedPool": true, "cachedSpeciesPool": true, "dex": true, "factoryTier": true, "forceMonotype": true, "format": true, "gen": true, "maxMoveCount": true, "maxTeamSize": true, "moveEnforcementCheckers": true, "noStab": true, "poolsCacheKey": true, "priorityPokemon": true, "prng": true, "randomData": true}

func _init(format = null, prng = null) -> void:
	if PSObject._skip_init:
		return
	self.randomData = JS.require("data/random-battles/gen8bdsp/data.json")
	format = PSDexMod.Dex.formats.get_(format)
	self.dex = PSDexMod.Dex.forFormat(format)
	self.gen = self.dex.gen
	self.noStab = PSRandomBattlesGen8bdspTeamsMod.NO_STAB
	self.priorityPokemon = []
	var ruleTable = PSDexMod.Dex.formats.getRuleTable(format)
	self.maxTeamSize = ruleTable.maxTeamSize
	self.adjustLevel = ruleTable.adjustLevel
	self.maxMoveCount = ruleTable.maxMoveCount
	var forceMonotype = ruleTable.valueRules.get_("forcemonotype")
	self.forceMonotype = (JS.getp(self.dex.types.get_(forceMonotype), "name") if ((forceMonotype) and (JS.getp(self.dex.types.get_(forceMonotype), "exists"))) else null)
	self.factoryTier = ""
	self.format = format
	self.prng = PSPRNG.get_(prng)
	var _f1 = func(movePool = null, moves = null, abilities = null, types = null, counter = null, species = null, teamDetails = null):
		if JS.truthy(JS.getp(teamDetails, "screens")):
			return false
		return (((((moves.has("lightscreen")) and (JS.includes(movePool, "reflect")))) or (((moves.has("reflect")) and (JS.includes(movePool, "lightscreen"))))))
	var _t30 = _f1
	var _f4 = func(movePool_2 = null, moves_2 = null, abilities_2 = null, types_2 = null, counter_2 = null, species_2 = null, teamDetails_2 = null):
		var _f2 = func(moveid = null):
			return JS.includes(movePool_2, moveid)
		var _f3 = func(moveid_2 = null):
			return (not moves_2.has(moveid_2))
		return (((((((not (not (JS.truthy(JS.call_method(counter_2, "get", ["Status"]))))) and (not (counter_2.setupType)))) and (JS.some(["morningsun", "recover", "roost", "slackoff", "softboiled"], _f2)))) and (JS.every(["healingwish", "switcheroo", "trick", "trickroom"], _f3))))
	var _t31 = _f4
	var _f5 = func(movePool_3 = null, moves_3 = null, abilities_3 = null, types_3 = null, counter_3 = null, species_3 = null, teamDetails_3 = null):
		if ((JS.includes(movePool_3, "milkdrink")) or (JS.includes(movePool_3, "quiverdance"))):
			return true
		return ((((JS.includes(movePool_3, "stickyweb")) and (not (counter_3.setupType)))) and (not (JS.truthy(JS.getp(teamDetails_3, "stickyWeb")))))
	var _t32 = _f5
	var _f6 = func(movePool_4 = null, moves_4 = null, abilities_4 = null, types_4 = null, counter_4 = null):
		return (((((((((JS.includes(movePool_4, "stealthrock")) and (not (not (JS.truthy(JS.call_method(counter_4, "get", ["Status"]))))))) and (not (counter_4.setupType)))) and (not (JS.truthy(JS.call_method(counter_4, "get", ["speedsetup"])))))) and (not (moves_4.has("substitute")))))
	var _t33 = _f6
	var _f8 = func(movePool_5 = null, moves_5 = null):
		var _f7 = func(m = null):
			return JS.includes(movePool_5, m)
		return (((not (moves_5.has("calmmind"))) and (JS.some(["protect", "substitute", "spikyshield"], _f7))))
	var _t34 = _f8
	var _f9 = func(movePool_6 = null):
		return JS.includes(movePool_6, "megahorn")
	var _t35 = _f9
	var _f10 = func(movePool_7 = null, moves_6 = null, abilities_5 = null, types_5 = null, counter_5 = null):
		if not (JS.truthy(JS.call_method(counter_5, "get", ["Dark"]))):
			return true
		return ((moves_6.has("suckerpunch")) and (((JS.includes(movePool_7, "knockoff")) or (JS.includes(movePool_7, "wickedblow")))))
	var _t36 = _f10
	var _f11 = func(movePool_8 = null, moves_7 = null, abilities_6 = null, types_6 = null, counter_6 = null):
		return (((((((not (JS.truthy(JS.call_method(counter_6, "get", ["Dragon"])))) and (not (moves_7.has("dragonascent"))))) and (not (moves_7.has("substitute"))))) and (not (((moves_7.has("rest")) and (moves_7.has("sleeptalk")))))))
	var _t37 = _f11
	var _f12 = func(movePool_9 = null, moves_8 = null, abilities_7 = null, types_7 = null, counter_7 = null):
		return ((not (JS.truthy(JS.call_method(counter_7, "get", ["Electric"])))) or (JS.includes(movePool_9, "thunder")))
	var _t38 = _f12
	var _f14 = func(movePool_10 = null, moves_9 = null, abilities_8 = null, types_8 = null, counter_8 = null):
		var _f13 = func(moveid_3 = null):
			return JS.includes(movePool_10, moveid_3)
		return (((not (JS.truthy(JS.call_method(counter_8, "get", ["Fairy"])))) and (JS.some(["dazzlinggleam", "moonblast", "fleurcannon", "playrough", "strangesteam"], _f13))))
	var _t39 = _f14
	var _f15 = func(movePool_11 = null, moves_10 = null, abilities_9 = null, types_9 = null, counter_9 = null):
		return ((not (JS.truthy(JS.call_method(counter_9, "get", ["Fighting"])))) or (not (JS.truthy(JS.call_method(counter_9, "get", ["stab"])))))
	var _t40 = _f15
	var _f16 = func(movePool_12 = null, moves_11 = null, abilities_10 = null, types_10 = null, counter_10 = null, species_4 = null):
		var enteiException = ((moves_11.has("extremespeed")) and (JS.seq(JS.getp(species_4, "id"), "entei")))
		return ((not (moves_11.has("bellydrum"))) and (((not (JS.truthy(JS.call_method(counter_10, "get", ["Fire"])))) or (((not (enteiException)) and (JS.includes(movePool_12, "flareblitz")))))))
	var _t41 = _f16
	var _f18 = func(movePool_13 = null, moves_12 = null, abilities_11 = null, types_11 = null, counter_11 = null):
		var _f17 = func(moveid_4 = null):
			return JS.includes(movePool_13, moveid_4)
		return (((((not (JS.truthy(JS.call_method(counter_11, "get", ["Flying"])))) and (not (types_11.has("Dragon"))))) and (JS.some(["airslash", "bravebird", "dualwingbeat", "oblivionwing"], _f17))))
	var _t42 = _f18
	var _f19 = func(movePool_14 = null, moves_13 = null, abilities_12 = null, types_12 = null, counter_12 = null):
		if moves_13.has("nightshade"):
			return false
		if ((not (JS.truthy(JS.call_method(counter_12, "get", ["Ghost"])))) and (not (types_12.has("Dark")))):
			return true
		if JS.includes(movePool_14, "poltergeist"):
			return true
		return ((JS.includes(movePool_14, "spectralthief")) and (not (JS.truthy(JS.call_method(counter_12, "get", ["Dark"])))))
	var _t43 = _f19
	var _f20 = func(movePool_15 = null, moves_14 = null, abilities_13 = null, types_13 = null, counter_13 = null, species_5 = null):
		if ((JS.includes(movePool_15, "leafstorm")) or (JS.includes(movePool_15, "grassyglide"))):
			return true
		return ((not (JS.truthy(JS.call_method(counter_13, "get", ["Grass"])))) and ((JS.to_num(JS.getp(JS.getp(species_5, "baseStats"), "atk")) >= 100)))
	var _t44 = _f20
	var _f21 = func(movePool_16 = null, moves_15 = null, abilities_14 = null, types_14 = null, counter_14 = null):
		return (not JS.truthy(JS.call_method(counter_14, "get", ["Ground"])))
	var _t45 = _f21
	var _f22 = func(movePool_17 = null, moves_16 = null, abilities_15 = null, types_15 = null, counter_15 = null):
		if not (JS.truthy(JS.call_method(counter_15, "get", ["Ice"]))):
			return true
		if JS.includes(movePool_17, "iciclecrash"):
			return true
		return ((JS.includes(abilities_15, "Snow Warning")) and (JS.includes(movePool_17, "blizzard")))
	var _t46 = _f22
	var _f23 = func(movePool_18 = null, moves_17 = null, abilities_16 = null, types_16 = null, counter_16 = null):
		return (((((JS.includes(abilities_16, "Guts")) and (JS.includes(movePool_18, "facade")))) or (((JS.includes(abilities_16, "Pixilate")) and (not (JS.truthy(JS.call_method(counter_16, "get", ["Normal"]))))))))
	var _t47 = _f23
	var _f24 = func(movePool_19 = null, moves_18 = null, abilities_17 = null, types_17 = null, counter_17 = null):
		if JS.truthy(JS.call_method(counter_17, "get", ["Poison"])):
			return false
		return ((((((((types_17.has("Ground")) or (types_17.has("Psychic")))) or (types_17.has("Grass")))) or (not (not (counter_17.setupType))))) or (JS.includes(movePool_19, "gunkshot")))
	var _t48 = _f24
	var _f25 = func(movePool_20 = null, moves_19 = null, abilities_18 = null, types_18 = null, counter_18 = null):
		if JS.truthy(JS.call_method(counter_18, "get", ["Psychic"])):
			return false
		if ((types_18.has("Ghost")) or (types_18.has("Steel"))):
			return false
		return ((((JS.includes(abilities_18, "Psychic Surge")) or (not (not (counter_18.setupType))))) or (JS.includes(movePool_20, "psychicfangs")))
	var _t49 = _f25
	var _f26 = func(movePool_21 = null, moves_20 = null, abilities_19 = null, types_19 = null, counter_19 = null, species_6 = null):
		return ((not (JS.truthy(JS.call_method(counter_19, "get", ["Rock"])))) and ((JS.to_num(JS.getp(JS.getp(species_6, "baseStats"), "atk")) >= 80)))
	var _t50 = _f26
	var _f27 = func(movePool_22 = null, moves_21 = null, abilities_20 = null, types_20 = null, counter_20 = null, species_7 = null):
		if (JS.to_num(JS.getp(JS.getp(species_7, "baseStats"), "atk")) < 95):
			return false
		if JS.includes(movePool_22, "meteormash"):
			return true
		return (not JS.truthy(JS.call_method(counter_20, "get", ["Steel"])))
	var _t51 = _f27
	var _f29 = func(movePool_23 = null, moves_22 = null, abilities_21 = null, types_21 = null, counter_21 = null, species_8 = null):
		if ((not (JS.truthy(JS.call_method(counter_21, "get", ["Water"])))) and (not (moves_22.has("hypervoice")))):
			return true
		var _f28 = func(m_2 = null):
			return JS.includes(movePool_23, m_2)
		if JS.some(["hypervoice", "liquidation", "surgingstrikes"], _f28):
			return true
		return ((JS.includes(abilities_21, "Huge Power")) and (JS.includes(movePool_23, "aquajet")))
	self.moveEnforcementCheckers = {"screens": _t30, "recovery": _t31, "misc": _t32, "lead": _t33, "leechseed": _t34, "Bug": _t35, "Dark": _t36, "Dragon": _t37, "Electric": _t38, "Fairy": _t39, "Fighting": _t40, "Fire": _t41, "Flying": _t42, "Ghost": _t43, "Grass": _t44, "Ground": _t45, "Ice": _t46, "Normal": _t47, "Poison": _t48, "Psychic": _t49, "Rock": _t50, "Steel": _t51, "Water": _f29}
	self.poolsCacheKey = null
	self.cachedPool = null
	self.cachedSpeciesPool = null

func setSeed(prng = null):
	self.prng = PSPRNG.get_(prng)

func getTeam(options = null):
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

func unrejectableMovesInSingles(move = null):
	return (((((not (JS.getp(move, "category") == "Status"))) or (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "heal")))))) and (not (JS.includes(["facade", "leechseed", "lightscreen", "reflect", "sleeptalk", "spore", "substitute", "switcheroo", "teleport", "toxic", "trick"], JS.getp(move, "id")))))

func queryMoves(moves = null, types = null, abilities = null, movePool = null):
	if movePool == null:
		movePool = []
	var counter = PSMoveCounterGen8bdsp.new()
	if not (JS.truthy((null if JS.nullish(moves) else moves.size))):
		return counter
	var categories = {"Physical": 0, "Special": 0, "Status": 0}
	var _it1 = JS.iter(moves)
	var _i2 = 0
	while _i2 < _it1.size():
		var moveid = _it1[_i2]
		_i2 += 1
		var move = self.dex.moves.get_(moveid)
		if JS.seq(JS.getp(move, "id"), "naturepower"):
			if JS.seq(self.gen, 5):
				move = self.dex.moves.get_("earthquake")
		var moveType = JS.getp(move, "type")
		if JS.includes(["judgment", "multiattack", "revelationdance"], moveid):
			moveType = JS.getp(types, 0)
		if ((JS.truthy(JS.getp(move, "damage"))) or (JS.truthy(JS.getp(move, "damageCallback")))):
			JS.call_method(counter, "add", ["damage"])
			counter.damagingMoves.add(move)
		else:
			JS.setp(categories, JS.getp(move, "category"), JS.to_num(JS.getp(categories, JS.getp(move, "category"))) + 1)
		if (((moveid == "lowkick")) or (((((JS.truthy(JS.getp(move, "basePower"))) and ((JS.to_num(JS.getp(move, "basePower")) <= 60)))) and ((not (moveid == "rapidspin")))))):
			JS.call_method(counter, "add", ["technician"])
		if ((((JS.truthy(JS.getp(move, "multihit"))) and ((JS.getp(move, "multihit") is Array)))) and (JS.seq(JS.getp(JS.getp(move, "multihit"), 1), 5))):
			JS.call_method(counter, "add", ["skilllink"])
		if ((JS.truthy(JS.getp(move, "recoil"))) or (JS.getp(move, "hasCrashDamage"))):
			JS.call_method(counter, "add", ["recoil"])
		if JS.truthy(JS.getp(move, "drain")):
			JS.call_method(counter, "add", ["drain"])
		if (((((((JS.to_num(JS.getp(move, "basePower")) > 30)) or (JS.truthy(JS.getp(move, "multihit"))))) or (JS.truthy(JS.getp(move, "basePowerCallback"))))) or ((moveid == "infestation"))):
			JS.call_method(counter, "add", [moveType])
			if JS.includes(types, moveType):
				if ((not (JS.includes(self.noStab, moveid))) and (((not (moveid.begins_with("hiddenpower"))) or (JS.seq(types.size(), 1))))):
					JS.call_method(counter, "add", ["stab"])
					JS.setp(categories, JS.getp(move, "category"), JS.getp(categories, JS.getp(move, "category")) + 0.1)
			else:
				var _f3 = func(a_3 = null):
					return JS.includes(abilities, a_3)
				var _f4 = func(a_4 = null):
					return JS.includes(abilities, a_4)
				if (((((((moveType == "Normal")) and (JS.some(["Aerilate", "Galvanize", "Pixilate", "Refrigerate"], _f3)))) or (((((JS.seq(JS.getp(move, "priority"), 0)) and (JS.some(["Libero", "Protean"], _f4)))) and (not (JS.includes(self.noStab, moveid))))))) or ((((moveType == "Steel")) and (JS.includes(abilities, "Steelworker"))))):
					JS.call_method(counter, "add", ["stab"])
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "bite")):
				JS.call_method(counter, "add", ["strongjaw"])
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "punch")):
				JS.call_method(counter, "add", ["ironfist"])
			if JS.truthy(JS.getp(JS.getp(move, "flags"), "sound")):
				JS.call_method(counter, "add", ["sound"])
			if (((not JS.seq(JS.getp(move, "priority"), 0))) or ((((moveid == "grassyglide")) and (JS.includes(abilities, "Grassy Surge"))))):
				JS.call_method(counter, "add", ["priority"])
			counter.damagingMoves.add(move)
		if JS.truthy(JS.getp(move, "secondary")):
			JS.call_method(counter, "add", ["sheerforce"])
			if JS.truthy(PSRandomBattlesGen8bdspTeamsMod.sereneGraceBenefits(move)):
				JS.call_method(counter, "add", ["serenegrace"])
		if ((((JS.truthy(JS.getp(move, "accuracy"))) and ((not JS.seq(JS.getp(move, "accuracy"), true))))) and ((JS.to_num(JS.getp(move, "accuracy")) < 90))):
			JS.call_method(counter, "add", ["inaccurate"])
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.RECOVERY_MOVES, moveid):
			JS.call_method(counter, "add", ["recovery"])
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.CONTRARY_MOVES, moveid):
			JS.call_method(counter, "add", ["contrary"])
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.PHYSICAL_SETUP, moveid):
			JS.call_method(counter, "add", ["physicalsetup"])
			counter.setupType = "Physical"
		elif JS.includes(PSRandomBattlesGen8bdspTeamsMod.SPECIAL_SETUP, moveid):
			JS.call_method(counter, "add", ["specialsetup"])
			counter.setupType = "Special"
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.MIXED_SETUP, moveid):
			JS.call_method(counter, "add", ["mixedsetup"])
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.SPEED_SETUP, moveid):
			JS.call_method(counter, "add", ["speedsetup"])
		if JS.includes(PSRandomBattlesGen8bdspTeamsMod.HAZARDS, moveid):
			JS.call_method(counter, "add", ["hazards"])
	var _it5 = movePool
	var _i6 = 0
	while _i6 < _it5.size():
		var moveid_2 = _it5[_i6]
		_i6 += 1
		var move_2 = self.dex.moves.get_(moveid_2)
		if JS.truthy(JS.getp(move_2, "damageCallback")):
			continue
		if (JS.getp(move_2, "category") == "Physical"):
			JS.call_method(counter, "add", ["physicalpool"])
		if (JS.getp(move_2, "category") == "Special"):
			JS.call_method(counter, "add", ["specialpool"])
	if JS.truthy(JS.call_method(counter, "get", ["mixedsetup"])):
		counter.setupType = "Mixed"
	elif ((JS.truthy(JS.call_method(counter, "get", ["physicalsetup"]))) and (JS.truthy(JS.call_method(counter, "get", ["specialsetup"])))):
		var pool = {"Physical": JS.add(JS.getp(categories, "Physical"), JS.call_method(counter, "get", ["physicalpool"])), "Special": JS.add(JS.getp(categories, "Special"), JS.call_method(counter, "get", ["specialpool"]))}
		if JS.seq(JS.getp(pool, "Physical"), JS.getp(pool, "Special")):
			if (JS.to_num(JS.getp(categories, "Physical")) > JS.to_num(JS.getp(categories, "Special"))):
				counter.setupType = "Physical"
			if (JS.to_num(JS.getp(categories, "Special")) > JS.to_num(JS.getp(categories, "Physical"))):
				counter.setupType = "Special"
		else:
			counter.setupType = ("Physical" if (JS.to_num(JS.getp(pool, "Physical")) > JS.to_num(JS.getp(pool, "Special"))) else "Special")
	elif (counter.setupType == "Physical"):
		if (((((((JS.to_num(JS.getp(categories, "Physical")) < 2)) and (((not (JS.truthy(JS.call_method(counter, "get", ["stab"])))) or (not (JS.truthy(JS.call_method(counter, "get", ["physicalpool"])))))))) and (not (((moves.has("rest")) and (moves.has("sleeptalk"))))))) and (not (moves.has("batonpass")))):
			counter.setupType = ""
	elif (counter.setupType == "Special"):
		if (((((((((((JS.to_num(JS.getp(categories, "Special")) < 2)) and (((not (JS.truthy(JS.call_method(counter, "get", ["stab"])))) or (not (JS.truthy(JS.call_method(counter, "get", ["specialpool"])))))))) and (not (moves.has("quiverdance"))))) and (not (((moves.has("rest")) and (moves.has("sleeptalk"))))))) and (not (((moves.has("wish")) and (moves.has("protect"))))))) and (not (moves.has("batonpass")))):
			counter.setupType = ""
	JS.call_method(counter, "set", ["Physical", JS.floor_(JS.getp(categories, "Physical"))])
	JS.call_method(counter, "set", ["Special", JS.floor_(JS.getp(categories, "Special"))])
	JS.call_method(counter, "set", ["Status", JS.getp(categories, "Status")])
	return counter

func shouldCullMove(move = null, types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null, isLead = null):
	if ((JS.seq(JS.getp(species, "id"), "entei")) and (JS.includes(movePool, "extremespeed"))):
		return {"cull": true}
	if ((JS.includes(movePool, "spore")) and ((not JS.seq(JS.getp(move, "id"), "substitute")))):
		return {"cull": true}
	var hasRestTalk = ((moves.has("rest")) and (moves.has("sleeptalk")))
	var _sw1 = JS.getp(move, "id")
	if JS.seq(_sw1, "fly"):
		return {"cull": ((((not (types.has(JS.getp(move, "type")))) and (not (counter.setupType)))) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"]))))))}
	elif JS.seq(_sw1, "healbell"):
		return {"cull": ((JS.includes(movePool, "protect")) or (JS.includes(movePool, "wish")))}
	elif JS.seq(_sw1, "fireblast"):
		return {"cull": ((JS.includes(abilities, "Serene Grace")) and (((not (moves.has("trick"))) or ((JS.call_method(counter, "get", ["Status"]) > 1)))))}
	elif JS.seq(_sw1, "firepunch"):
		return {"cull": ((moves.has("earthquake")) and (JS.includes(movePool, "substitute")))}
	elif JS.seq(_sw1, "flamecharge"):
		return {"cull": JS.includes(movePool, "swordsdance")}
	elif JS.seq(_sw1, "focuspunch"):
		return {"cull": (not moves.has("substitute"))}
	elif JS.seq(_sw1, "rest"):
		var _f2 = func(m = null):
			return JS.includes(movePool, m)
		var bulkySetup = ((not (moves.has("sleeptalk"))) and (JS.some(["bulkup", "calmmind", "coil", "curse"], _f2)))
		return {"cull": (((not JS.seq(JS.getp(species, "id"), "registeel"))) and (((JS.includes(movePool, "sleeptalk")) or (bulkySetup))))}
	elif JS.seq(_sw1, "sleeptalk"):
		if JS.seq(JS.getp(species, "id"), "milotic"):
			return {"cull": false}
		if ((moves.has("stealthrock")) or (not (moves.has("rest")))):
			return {"cull": true}
		if (((movePool.size() > 1)) and (not (JS.includes(abilities, "Contrary")))):
			var rest = JS.index_of(movePool, "rest")
			if (rest >= 0):
				self.fastPop(movePool, rest)
	elif JS.seq(_sw1, "storedpower"):
		return {"cull": (not counter.setupType)}
	elif JS.seq(_sw1, "switcheroo") or JS.seq(_sw1, "trick"):
		return {"cull": ((((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) < 3)) or (moves.has("rapidspin")))) or (moves.has("fakeout")))}
	elif JS.seq(_sw1, "trickroom"):
		var webs = (not not (JS.truthy(JS.getp(teamDetails, "stickyWeb"))))
		return {"cull": ((((((((isLead) or (webs))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or ((JS.to_num(counter.damagingMoves.size) < 2)))) or (JS.includes(movePool, "nastyplot")))}
	elif JS.seq(_sw1, "bellydrum") or JS.seq(_sw1, "bulkup") or JS.seq(_sw1, "coil") or JS.seq(_sw1, "curse") or JS.seq(_sw1, "dragondance") or JS.seq(_sw1, "honeclaws") or JS.seq(_sw1, "swordsdance"):
		if (not (counter.setupType == "Physical")):
			return {"cull": true}
		if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["physicalpool"])) < 2)) and (not (hasRestTalk))):
			return {"cull": true}
		if ((JS.seq(JS.getp(move, "id"), "swordsdance")) and (moves.has("dragondance"))):
			return {"cull": true}
		return {"cull": false, "isSetup": true}
	elif JS.seq(_sw1, "calmmind") or JS.seq(_sw1, "nastyplot"):
		if (not (counter.setupType == "Special")):
			return {"cull": true}
		if (((((((JS.call_method(counter, "get", ["Special"]) + JS.call_method(counter, "get", ["specialpool"]))) < 2)) and (not (hasRestTalk)))) and (not (((moves.has("wish")) and (moves.has("protect")))))):
			return {"cull": true}
		if ((moves.has("healpulse")) or (((JS.seq(JS.getp(move, "id"), "calmmind")) and (moves.has("trickroom"))))):
			return {"cull": true}
		return {"cull": false, "isSetup": true}
	elif JS.seq(_sw1, "quiverdance"):
		return {"cull": false, "isSetup": true}
	elif JS.seq(_sw1, "shellsmash") or JS.seq(_sw1, "workup"):
		if (not (counter.setupType == "Mixed")):
			return {"cull": true}
		if (((counter.damagingMoves.size + JS.call_method(counter, "get", ["physicalpool"])) + JS.call_method(counter, "get", ["specialpool"])) < 2):
			return {"cull": true}
		return {"cull": false, "isSetup": true}
	elif JS.seq(_sw1, "agility") or JS.seq(_sw1, "autotomize") or JS.seq(_sw1, "rockpolish"):
		if (((JS.to_num(counter.damagingMoves.size) < 2)) or (moves.has("rest"))):
			return {"cull": true}
		if ((JS.includes(movePool, "calmmind")) or (JS.includes(movePool, "nastyplot"))):
			return {"cull": true}
		return {"cull": false, "isSetup": (not counter.setupType)}
	elif JS.seq(_sw1, "counter") or JS.seq(_sw1, "reversal"):
		return {"cull": (not not (counter.setupType))}
	elif JS.seq(_sw1, "bulletpunch") or JS.seq(_sw1, "extremespeed") or JS.seq(_sw1, "rockblast"):
		return {"cull": (((((not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))) or (moves.has("dragondance")))) or ((JS.to_num(counter.damagingMoves.size) < 2))))}
	elif JS.seq(_sw1, "closecombat") or JS.seq(_sw1, "flashcannon"):
		var substituteCullCondition = (((((moves.has("substitute")) and (not (types.has("Fighting"))))) or (((moves.has("toxic")) and (JS.includes(movePool, "substitute"))))))
		var preferHJKOverCCCullCondition = (((((JS.seq(JS.getp(move, "id"), "closecombat")) and (not (counter.setupType)))) and (((moves.has("highjumpkick")) or (JS.includes(movePool, "highjumpkick"))))))
		return {"cull": ((substituteCullCondition) or (preferHJKOverCCCullCondition))}
	elif JS.seq(_sw1, "defog"):
		var _f3 = func(m_2 = null):
			return moves.has(m_2)
		return {"cull": (((((not (not (counter.setupType))) or (JS.some(["healbell", "toxicspikes", "stealthrock", "spikes"], _f3)))) or (not (not (JS.truthy(JS.getp(teamDetails, "defog")))))))}
	elif JS.seq(_sw1, "fakeout"):
		var _f4 = func(m_3 = null):
			return moves.has(m_3)
		return {"cull": ((not (not (counter.setupType))) or (JS.some(["protect", "rapidspin", "substitute", "uturn"], _f4)))}
	elif JS.seq(_sw1, "glare") or JS.seq(_sw1, "icywind") or JS.seq(_sw1, "tailwind") or JS.seq(_sw1, "waterspout"):
		return {"cull": ((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (moves.has("rest")))}
	elif JS.seq(_sw1, "healingwish") or JS.seq(_sw1, "memento"):
		return {"cull": ((((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))))) or (moves.has("substitute")))) or (moves.has("uturn")))}
	elif JS.seq(_sw1, "partingshot"):
		return {"cull": ((((not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))) or (moves.has("bulkup")))) or (moves.has("uturn")))}
	elif JS.seq(_sw1, "protect"):
		if ((((counter.setupType) and (not (moves.has("wish"))))) or (moves.has("rest"))):
			return {"cull": true}
		var _f5 = func(m_4 = null):
			return (not JS.includes(abilities, m_4))
		if (((JS.call_method(counter, "get", ["Status"]) < 2)) and (JS.every(["Guts", "Quick Feet", "Speed Boost", "Moody"], _f5))):
			return {"cull": true}
		if ((JS.includes(movePool, "leechseed")) or (((JS.includes(movePool, "toxic")) and (not (moves.has("wish")))))):
			return {"cull": true}
		var _f6 = func(m_5 = null):
			return JS.includes(movePool, m_5)
		if ((((JS.some(["bellydrum", "fakeout", "shellsmash", "spore"], _f6)) or (moves.has("tailwind")))) or (moves.has("waterspout"))):
			return {"cull": true}
		return {"cull": false}
	elif JS.seq(_sw1, "rapidspin"):
		var _f7 = func(m_6 = null):
			return moves.has(m_6)
		var setup = JS.some(["curse", "nastyplot", "shellsmash"], _f7)
		return {"cull": ((((not (not (JS.truthy(JS.getp(teamDetails, "rapidSpin"))))) or (setup))) or (((not (not (counter.setupType))) and ((JS.call_method(counter, "get", ["Fighting"]) >= 2)))))}
	elif JS.seq(_sw1, "roar"):
		return {"cull": moves.has("shellsmash")}
	elif JS.seq(_sw1, "shadowsneak"):
		var _f8 = func(m_7 = null):
			return moves.has(m_7)
		var sneakIncompatible = JS.some(["substitute", "trickroom", "toxic"], _f8)
		return {"cull": ((((hasRestTalk) or (sneakIncompatible))) or ((counter.setupType == "Special")))}
	elif JS.seq(_sw1, "spikes"):
		return {"cull": ((not (not (counter.setupType))) or (((not (not (JS.truthy(JS.getp(teamDetails, "spikes"))))) and ((JS.to_num(JS.getp(teamDetails, "spikes")) > 1)))))}
	elif JS.seq(_sw1, "stealthrock"):
		var _f9 = func(m_8 = null):
			return moves.has(m_8)
		return {"cull": ((((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (not (not (JS.truthy(JS.getp(teamDetails, "stealthRock"))))))) or (JS.some(["rest", "substitute", "trickroom", "teleport"], _f9)))}
	elif JS.seq(_sw1, "stickyweb"):
		return {"cull": (not not (JS.truthy(JS.getp(teamDetails, "stickyWeb"))))}
	elif JS.seq(_sw1, "taunt"):
		return {"cull": ((((moves.has("encore")) or (moves.has("nastyplot")))) or (moves.has("swordsdance")))}
	elif JS.seq(_sw1, "thunderwave") or JS.seq(_sw1, "voltswitch"):
		return {"cull": (((((((not (not (counter.setupType))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))))) or (moves.has("shiftgear")))) or (moves.has("raindance"))))}
	elif JS.seq(_sw1, "toxic"):
		var _f10 = func(m_9 = null):
			return moves.has(m_9)
		return {"cull": ((not (not (counter.setupType))) or (JS.some(["sludgewave", "thunderwave", "willowisp"], _f10)))}
	elif JS.seq(_sw1, "toxicspikes"):
		return {"cull": ((not (not (counter.setupType))) or (not (not (JS.truthy(JS.getp(teamDetails, "toxicSpikes"))))))}
	elif JS.seq(_sw1, "uturn"):
		var _t11 = types.has("Bug")
		var _t12 = (JS.call_method(counter, "get", ["recovery"]) if (_t11) else _t11)
		var bugSwordsDanceCase = (moves.has("swordsdance") if JS.truthy(_t12) else _t12)
		var _t13 = (not not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))
		var _t14 = (_t13 if (_t13) else (((not JS.truthy(bugSwordsDanceCase)) if (counter.setupType) else counter.setupType)))
		return {"cull": ((_t14 if (_t14) else (((JS.includes(abilities, "Speed Boost")) and (moves.has("protect"))))))}
	elif JS.seq(_sw1, "explosion"):
		var _f15 = func(m_10 = null):
			return moves.has(m_10)
		var otherMoves = JS.some(["curse", "stompingtantrum", "painsplit", "wish"], _f15)
		return {"cull": ((((not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))))) or (otherMoves))}
	elif JS.seq(_sw1, "quickattack"):
		return {"cull": ((not (not (JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))))) or (((types.has("Rock")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"]))))))))}
	elif JS.seq(_sw1, "flamethrower") or JS.seq(_sw1, "lavaplume"):
		var _f16 = func(m_11 = null):
			return moves.has(m_11)
		var otherFireMoves = JS.some(["heatwave", "overheat"], _f16)
		return {"cull": ((((moves.has("fireblast")) and ((not (counter.setupType == "Physical"))))) or (otherFireMoves))}
	elif JS.seq(_sw1, "overheat"):
		return {"cull": moves.has("flareblitz")}
	elif JS.seq(_sw1, "aquatail"):
		return {"cull": ((moves.has("aquajet")) or (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"]))))))}
	elif JS.seq(_sw1, "hydropump"):
		return {"cull": ((moves.has("scald")) and ((((((JS.call_method(counter, "get", ["Special"]) < 4)) and (not (moves.has("uturn"))))) or ((((JS.getp(species, "types").size() > 1)) and ((JS.call_method(counter, "get", ["stab"]) < 3)))))))}
	elif JS.seq(_sw1, "gigadrain"):
		return {"cull": ((types.has("Poison")) and (not (JS.truthy(JS.call_method(counter, "get", ["Poison"])))))}
	elif JS.seq(_sw1, "leafstorm"):
		var leafBladePossible = ((JS.includes(movePool, "leafblade")) or (moves.has("leafblade")))
		return {"cull": (((((counter.setupType == "Physical")) and (leafBladePossible))) or (((moves.has("gigadrain")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["Status"]))))))))}
	elif JS.seq(_sw1, "freezedry"):
		var betterIceMove = (((((moves.has("blizzard")) and (not (not (counter.setupType))))) or (((moves.has("icebeam")) and ((JS.call_method(counter, "get", ["Special"]) < 4))))))
		var preferThunderWave = ((JS.includes(movePool, "thunderwave")) and (types.has("Electric")))
		return {"cull": ((((betterIceMove) or (preferThunderWave))) or (JS.includes(movePool, "bodyslam")))}
	elif JS.seq(_sw1, "icebeam"):
		return {"cull": moves.has("dragontail")}
	elif JS.seq(_sw1, "bodypress"):
		var _f17 = func(m_12 = null):
			return moves.has(m_12)
		var pressIncompatible = JS.some(["shellsmash", "mirrorcoat", "whirlwind"], _f17)
		return {"cull": ((pressIncompatible) or ((counter.setupType == "Special")))}
	elif JS.seq(_sw1, "drainpunch"):
		return {"cull": ((moves.has("closecombat")) or (((not (types.has("Fighting"))) and (JS.includes(movePool, "swordsdance")))))}
	elif JS.seq(_sw1, "facade"):
		return {"cull": ((((moves.has("dynamicpunch")) and (JS.includes(JS.getp(species, "types"), "Fighting")))) and (JS.includes(abilities, "No Guard")))}
	elif JS.seq(_sw1, "focusblast"):
		return {"cull": ((JS.includes(movePool, "shellsmash")) or (hasRestTalk))}
	elif JS.seq(_sw1, "superpower"):
		return {"cull": ((((moves.has("hydropump")) or ((((JS.call_method(counter, "get", ["Physical"]) >= 4)) and (JS.includes(movePool, "uturn")))))) or (((moves.has("substitute")) and (not (JS.includes(abilities, "Contrary")))))), "isSetup": JS.includes(abilities, "Contrary")}
	elif JS.seq(_sw1, "poisonjab"):
		return {"cull": ((not (types.has("Poison"))) and ((JS.call_method(counter, "get", ["Status"]) >= 2)))}
	elif JS.seq(_sw1, "earthquake"):
		var subToxicPossible = ((moves.has("substitute")) and (JS.includes(movePool, "toxic")))
		return {"cull": ((subToxicPossible) or (moves.has("bonemerang")))}
	elif JS.seq(_sw1, "airslash"):
		return {"cull": ((hasRestTalk) or ((counter.setupType == "Physical")))}
	elif JS.seq(_sw1, "hurricane"):
		return {"cull": (counter.setupType == "Physical")}
	elif JS.seq(_sw1, "futuresight"):
		return {"cull": ((((moves.has("psyshock")) or (moves.has("trick")))) or (JS.includes(movePool, "teleport")))}
	elif JS.seq(_sw1, "psychic"):
		return {"cull": ((moves.has("psyshock")) and (not (not (counter.setupType))))}
	elif JS.seq(_sw1, "psyshock"):
		return {"cull": moves.has("psychic")}
	elif JS.seq(_sw1, "bugbuzz"):
		return {"cull": ((((moves.has("uturn")) and (not (counter.setupType)))) and (not (JS.includes(abilities, "Tinted Lens"))))}
	elif JS.seq(_sw1, "leechlife"):
		return {"cull": ((((moves.has("uturn")) and (not (counter.setupType)))) or (JS.includes(movePool, "spikes")))}
	elif JS.seq(_sw1, "stoneedge"):
		var machampCullCondition = ((JS.seq(JS.getp(species, "id"), "machamp")) and (not (moves.has("dynamicpunch"))))
		var _t18 = JS.call_method(counter, "get", ["Status"])
		var rockSlidePlusStatusPossible = (JS.includes(movePool, "rockslide") if JS.truthy(_t18) else _t18)
		var otherRockMove = ((moves.has("rockblast")) or (moves.has("rockslide")))
		var lucarioCull = ((JS.seq(JS.getp(species, "id"), "lucario")) and (not (not (counter.setupType))))
		return {"cull": ((((((machampCullCondition) or (JS.truthy(rockSlidePlusStatusPossible)))) or (otherRockMove))) or (lucarioCull))}
	elif JS.seq(_sw1, "shadowball"):
		return {"cull": (((not (types.has("Ghost"))) and (JS.includes(movePool, "focusblast"))))}
	elif JS.seq(_sw1, "shadowclaw"):
		return {"cull": ((((types.has("Steel")) and (moves.has("shadowsneak")))) and ((JS.call_method(counter, "get", ["Physical"]) < 4)))}
	elif JS.seq(_sw1, "dragonpulse") or JS.seq(_sw1, "spacialrend"):
		return {"cull": ((moves.has("dracometeor")) and ((JS.call_method(counter, "get", ["Special"]) < 4)))}
	elif JS.seq(_sw1, "darkpulse"):
		var _f19 = func(m_13 = null):
			return moves.has(m_13)
		var pulseIncompatible = ((JS.some(["foulplay", "knockoff"], _f19)) or (((JS.seq(JS.getp(species, "id"), "shiftry")) and (((moves.has("defog")) or (moves.has("suckerpunch")))))))
		var shiftryCase = ((JS.includes(movePool, "nastyplot")) and (not (moves.has("defog"))))
		return {"cull": ((((pulseIncompatible) and (not (shiftryCase)))) and ((not (counter.setupType == "Special"))))}
	elif JS.seq(_sw1, "suckerpunch"):
		return {"cull": ((((((moves.has("rest")) or ((JS.to_num(counter.damagingMoves.size) < 2)))) or ((counter.setupType == "Special")))) or ((((JS.call_method(counter, "get", ["Dark"]) > 1)) and (not (types.has("Dark"))))))}
	elif JS.seq(_sw1, "dazzlinggleam"):
		var _f20 = func(m_14 = null):
			return moves.has(m_14)
		return {"cull": JS.some(["moonblast", "petaldance"], _f20)}
	elif JS.seq(_sw1, "bodyslam") or JS.seq(_sw1, "clearsmog"):
		var toxicCullCondition = ((moves.has("toxic")) and (not (types.has("Normal"))))
		return {"cull": ((((((moves.has("sludgebomb")) or (moves.has("trick")))) or (JS.includes(movePool, "recover")))) or (toxicCullCondition))}
	elif JS.seq(_sw1, "willowisp") or JS.seq(_sw1, "yawn"):
		return {"cull": ((((moves.has("thunderwave")) or (moves.has("toxic")))) or (moves.has("swordsdance")))}
	elif JS.seq(_sw1, "painsplit") or JS.seq(_sw1, "recover") or JS.seq(_sw1, "synthesis"):
		return {"cull": ((((moves.has("rest")) or (moves.has("wish")))) or (((JS.seq(JS.getp(move, "id"), "synthesis")) and (moves.has("gigadrain")))))}
	elif JS.seq(_sw1, "roost"):
		return {"cull": ((moves.has("throatchop")) or (((moves.has("dualwingbeat")) and (((moves.has("outrage")) or (JS.seq(JS.getp(species, "id"), "scizor")))))))}
	elif JS.seq(_sw1, "reflect") or JS.seq(_sw1, "lightscreen"):
		return {"cull": (not not (JS.truthy(JS.getp(teamDetails, "screens"))))}
	elif JS.seq(_sw1, "slackoff"):
		return {"cull": ((JS.seq(JS.getp(species, "id"), "slowking")) and (not (moves.has("scald"))))}
	elif JS.seq(_sw1, "substitute"):
		var _f21 = func(m_15 = null):
			return JS.includes(movePool, m_15)
		var moveBasedCull = ((((not JS.seq(JS.getp(species, "id"), "breloom"))) and (JS.some(["bulkup", "nastyplot", "painsplit", "roost", "swordsdance"], _f21))))
		var shayminCase = ((((JS.includes(abilities, "Serene Grace")) and (JS.includes(movePool, "airslash")))) and (not (moves.has("airslash"))))
		return {"cull": ((((moves.has("rest")) or (moveBasedCull))) or (shayminCase))}
	elif JS.seq(_sw1, "wideguard"):
		return {"cull": moves.has("protect")}
	elif JS.seq(_sw1, "grassknot"):
		return {"cull": moves.has("surf")}
	return {"cull": false}

func shouldCullAbility(ability = null, types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null):
	if JS.includes(["Flare Boost", "Hydration", "Ice Body", "Immunity", "Insomnia", "Rain Dish", "Snow Cloak", "Steadfast"], ability):
		return true
	var _sw1 = ability
	if JS.seq(_sw1, "Contrary") or JS.seq(_sw1, "Serene Grace") or JS.seq(_sw1, "Skill Link"):
		return (not JS.truthy(JS.call_method(counter, "get", [JS.replace(ability.to_lower(), JS.regex("\\s", "g"), "")])))
	elif JS.seq(_sw1, "Analytic"):
		return (((moves.has("rapidspin")) or (JS.getp(species, "nfe"))))
	elif JS.seq(_sw1, "Blaze"):
		return JS.seq(JS.getp(species, "id"), "charizard")
	elif JS.seq(_sw1, "Chlorophyll"):
		return ((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) > 100)) or (((((not (JS.truthy(JS.call_method(counter, "get", ["Fire"])))) and (not (moves.has("sunnyday"))))) and (not (JS.truthy(JS.getp(teamDetails, "sun"))))))))
	elif JS.seq(_sw1, "Cloud Nine"):
		return (not JS.seq(JS.getp(species, "id"), "golduck"))
	elif JS.seq(_sw1, "Competitive"):
		return ((((JS.call_method(counter, "get", ["Special"]) < 2)) or (((moves.has("rest")) and (moves.has("sleeptalk"))))))
	elif JS.seq(_sw1, "Compound Eyes") or JS.seq(_sw1, "No Guard"):
		return (not JS.truthy(JS.call_method(counter, "get", ["inaccurate"])))
	elif JS.seq(_sw1, "Cursed Body"):
		return JS.includes(abilities, "Infiltrator")
	elif JS.seq(_sw1, "Defiant"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Physical"])))
	elif JS.seq(_sw1, "Download"):
		return ((((JS.to_num(counter.damagingMoves.size) < 3)) or (moves.has("trick"))))
	elif JS.seq(_sw1, "Flash Fire"):
		return ((((self.dex.getEffectiveness("Fire", species) < -1)) or (JS.includes(abilities, "Drought"))))
	elif JS.seq(_sw1, "Gluttony"):
		return (not moves.has("bellydrum"))
	elif JS.seq(_sw1, "Guts"):
		return (((((((not (moves.has("facade"))) and (not (moves.has("sleeptalk"))))) and (not (JS.getp(species, "nfe"))))) or (((JS.includes(abilities, "Quick Feet")) and (not (not (counter.setupType)))))))
	elif JS.seq(_sw1, "Harvest"):
		return JS.includes(abilities, "Frisk")
	elif JS.seq(_sw1, "Hustle") or JS.seq(_sw1, "Inner Focus"):
		return ((((JS.call_method(counter, "get", ["Physical"]) < 2)) or (JS.includes(abilities, "Iron Fist"))))
	elif JS.seq(_sw1, "Infiltrator"):
		return (((moves.has("rest")) and (moves.has("sleeptalk"))))
	elif JS.seq(_sw1, "Intimidate"):
		if ((JS.seq(JS.getp(species, "id"), "salamence")) and (moves.has("dragondance"))):
			return true
		var _f2 = func(m = null):
			return moves.has(m)
		return JS.some(["bodyslam", "bounce", "rockclimb", "tripleaxel"], _f2)
	elif JS.seq(_sw1, "Iron Fist"):
		return ((((JS.call_method(counter, "get", ["ironfist"]) < 2)) or (moves.has("dynamicpunch"))))
	elif JS.seq(_sw1, "Lightning Rod"):
		return (((JS.includes(JS.getp(species, "types"), "Ground")) or ((counter.setupType == "Physical"))))
	elif JS.seq(_sw1, "Limber"):
		return ((JS.includes(JS.getp(species, "types"), "Electric")) or (moves.has("facade")))
	elif JS.seq(_sw1, "Mold Breaker"):
		return (((((((JS.includes(abilities, "Adaptability")) or (JS.includes(abilities, "Scrappy")))) or (((JS.includes(abilities, "Unburden")) and (not (not (counter.setupType))))))) or (((JS.includes(abilities, "Sheer Force")) and (not (not (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))))))))
	elif JS.seq(_sw1, "Moody"):
		return ((not (not (counter.setupType))) and (JS.includes(abilities, "Simple")))
	elif JS.seq(_sw1, "Moxie"):
		return ((((((JS.call_method(counter, "get", ["Physical"]) < 2)) or (moves.has("stealthrock")))) or (moves.has("defog"))))
	elif JS.seq(_sw1, "Overgrow"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Grass"])))
	elif JS.seq(_sw1, "Own Tempo"):
		return (not moves.has("petaldance"))
	elif JS.seq(_sw1, "Prankster"):
		return (not JS.truthy(JS.call_method(counter, "get", ["Status"])))
	elif JS.seq(_sw1, "Pressure"):
		return (((not (not (counter.setupType))) or ((JS.call_method(counter, "get", ["Status"]) < 2))))
	elif JS.seq(_sw1, "Quick Feet"):
		return (not moves.has("facade"))
	elif JS.seq(_sw1, "Reckless"):
		return ((not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))) or (moves.has("curse")))
	elif JS.seq(_sw1, "Rock Head"):
		return (not JS.truthy(JS.call_method(counter, "get", ["recoil"])))
	elif JS.seq(_sw1, "Sand Force") or JS.seq(_sw1, "Sand Veil"):
		return (not JS.truthy(JS.getp(teamDetails, "sand")))
	elif JS.seq(_sw1, "Sand Rush"):
		return (((not (JS.truthy(JS.getp(teamDetails, "sand")))) and (((((not (counter.setupType)) or (not (JS.truthy(JS.call_method(counter, "get", ["Rock"])))))) or (moves.has("rapidspin"))))))
	elif JS.seq(_sw1, "Scrappy"):
		return (((moves.has("earthquake")) and (JS.seq(JS.getp(species, "id"), "miltank"))))
	elif JS.seq(_sw1, "Sheer Force"):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))) or (JS.includes(abilities, "Guts"))))
	elif JS.seq(_sw1, "Shell Armor"):
		return (((JS.seq(JS.getp(species, "id"), "omastar")) and (((moves.has("spikes")) or (moves.has("stealthrock"))))))
	elif JS.seq(_sw1, "Sniper"):
		return (((JS.call_method(counter, "get", ["Water"]) > 1)) and (not (moves.has("focusenergy"))))
	elif JS.seq(_sw1, "Solar Power"):
		return (((not (JS.truthy(JS.getp(teamDetails, "sun")))) or (JS.includes(abilities, "Harvest"))))
	elif JS.seq(_sw1, "Speed Boost"):
		return moves.has("uturn")
	elif JS.seq(_sw1, "Sturdy"):
		return (((((moves.has("bulkup")) or (not (not (JS.truthy(JS.call_method(counter, "get", ["recoil"]))))))) or (JS.includes(abilities, "Solid Rock"))))
	elif JS.seq(_sw1, "Swarm"):
		return (((not (JS.truthy(JS.call_method(counter, "get", ["Bug"])))) or (not (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))))
	elif JS.seq(_sw1, "Swift Swim"):
		var _f3 = func(m_2 = null):
			return JS.includes(abilities, m_2)
		var neverWantsSwim = ((not (moves.has("raindance"))) and (JS.some(["Intimidate", "Rock Head", "Water Absorb"], _f3)))
		var _f4 = func(m_3 = null):
			return JS.includes(abilities, m_3)
		var noSwimIfNoRain = ((not (moves.has("raindance"))) and (JS.some(["Cloud Nine", "Lightning Rod", "Intimidate", "Rock Head", "Sturdy", "Water Absorb", "Water Veil", "Weak Armor"], _f4)))
		return (neverWantsSwim if JS.truthy(JS.getp(teamDetails, "rain")) else noSwimIfNoRain)
	elif JS.seq(_sw1, "Synchronize"):
		return (JS.call_method(counter, "get", ["Status"]) < 3)
	elif JS.seq(_sw1, "Technician"):
		return (((((not (JS.truthy(JS.call_method(counter, "get", ["technician"])))) or (moves.has("tailslap")))) or (JS.includes(abilities, "Punk Rock"))))
	elif JS.seq(_sw1, "Tinted Lens"):
		return (((((((moves.has("hurricane")) and (JS.includes(abilities, "Compound Eyes")))) or ((((JS.call_method(counter, "get", ["Status"]) > 2)) and (not (counter.setupType)))))) or (moves.has("protect"))))
	elif JS.seq(_sw1, "Unaware"):
		return JS.seq(JS.getp(species, "id"), "bibarel")
	elif JS.seq(_sw1, "Unburden"):
		return (((((JS.includes(abilities, "Prankster")) or (JS.includes(abilities, "Reckless")))) or (not (counter.setupType))))
	elif JS.seq(_sw1, "Volt Absorb"):
		return ((self.dex.getEffectiveness("Electric", species) < -1))
	elif JS.seq(_sw1, "Water Absorb"):
		var _f5 = func(abil = null):
			return JS.includes(abilities, abil)
		return (((moves.has("raindance")) or (JS.some(["Drizzle", "Strong Jaw", "Unaware", "Volt Absorb"], _f5))))
	elif JS.seq(_sw1, "Weak Armor"):
		return (((((JS.seq(JS.getp(species, "id"), "skarmory")) or (moves.has("shellsmash")))) or (moves.has("rapidspin"))))
	return false

func getAbility(types = null, moves = null, abilities = null, counter = null, movePool = null, teamDetails = null, species = null):
	var _f1 = func(a = null):
		return self.dex.abilities.get_(a)
	var abilityData = JS.map(JS.array_from(abilities), _f1)
	var _f2 = func(abil = null):
		return (-JS.getp(abil, "rating"))
	PSUtils.sortBy(abilityData, _f2)
	if (abilityData.size() <= 1):
		return JS.getp(JS.getp(abilityData, 0), "name")
	if ((JS.seq(JS.getp(species, "id"), "lopunny")) and (moves.has("facade"))):
		return "Cute Charm"
	if JS.seq(JS.getp(species, "id"), "copperajahgmax"):
		return "Heavy Metal"
	if ((((JS.includes(abilities, "Guts")) and (not (JS.includes(abilities, "Quick Feet"))))) and (((((((JS.seq(JS.getp(species, "id"), "gurdurr")) or (JS.seq(JS.getp(species, "id"), "throh")))) or (moves.has("facade")))) or (((moves.has("rest")) and (moves.has("sleeptalk"))))))):
		return "Guts"
	if ((JS.includes(abilities, "Moxie")) and ((((JS.call_method(counter, "get", ["Physical"]) > 3)) or (moves.has("bounce"))))):
		return "Moxie"
	var abilityAllowed = []
	var _it3 = abilityData
	var _i4 = 0
	while _i4 < _it3.size():
		var ability = _it3[_i4]
		_i4 += 1
		if (((JS.to_num(JS.getp(ability, "rating")) >= 1)) and (not (self.shouldCullAbility(JS.getp(ability, "name"), types, moves, abilities, counter, movePool, teamDetails, species)))):
			abilityAllowed.append(ability)
	if not (JS.truthy(abilityAllowed.size())):
		var _it5 = abilityData
		var _i6 = 0
		while _i6 < _it5.size():
			var ability_2 = _it5[_i6]
			_i6 += 1
			if (JS.to_num(JS.getp(ability_2, "rating")) > 0):
				abilityAllowed.append(ability_2)
		if not (JS.truthy(abilityAllowed.size())):
			abilityAllowed = abilityData
	if JS.seq(abilityAllowed.size(), 1):
		return JS.getp(JS.getp(abilityAllowed, 0), "name")
	if ((JS.getp(abilityAllowed, 2)) and (((JS.getp(JS.getp(abilityAllowed, 0), "rating") - 0.5) <= JS.to_num(JS.getp(JS.getp(abilityAllowed, 2), "rating"))))):
		if (JS.to_num(JS.getp(JS.getp(abilityAllowed, 1), "rating")) <= JS.to_num(JS.getp(JS.getp(abilityAllowed, 2), "rating"))):
			if self.randomChance(1, 2):
				var _t7 = [JS.getp(abilityAllowed, 2), JS.getp(abilityAllowed, 1)]
				JS.setp(abilityAllowed, 1, JS.getp(_t7, 0))
				JS.setp(abilityAllowed, 2, JS.getp(_t7, 1))
		else:
			if self.randomChance(1, 3):
				var _t8 = [JS.getp(abilityAllowed, 2), JS.getp(abilityAllowed, 1)]
				JS.setp(abilityAllowed, 1, JS.getp(_t8, 0))
				JS.setp(abilityAllowed, 2, JS.getp(_t8, 1))
		if (JS.to_num(JS.getp(JS.getp(abilityAllowed, 0), "rating")) <= JS.to_num(JS.getp(JS.getp(abilityAllowed, 1), "rating"))):
			if self.randomChance(2, 3):
				var _t9 = [JS.getp(abilityAllowed, 1), JS.getp(abilityAllowed, 0)]
				JS.setp(abilityAllowed, 0, JS.getp(_t9, 0))
				JS.setp(abilityAllowed, 1, JS.getp(_t9, 1))
		else:
			if self.randomChance(1, 2):
				var _t10 = [JS.getp(abilityAllowed, 1), JS.getp(abilityAllowed, 0)]
				JS.setp(abilityAllowed, 0, JS.getp(_t10, 0))
				JS.setp(abilityAllowed, 1, JS.getp(_t10, 1))
	else:
		if (JS.to_num(JS.getp(JS.getp(abilityAllowed, 0), "rating")) <= JS.to_num(JS.getp(JS.getp(abilityAllowed, 1), "rating"))):
			if self.randomChance(1, 2):
				var _t11 = [JS.getp(abilityAllowed, 1), JS.getp(abilityAllowed, 0)]
				JS.setp(abilityAllowed, 0, JS.getp(_t11, 0))
				JS.setp(abilityAllowed, 1, JS.getp(_t11, 1))
		elif ((JS.getp(JS.getp(abilityAllowed, 0), "rating") - 0.5) <= JS.to_num(JS.getp(JS.getp(abilityAllowed, 1), "rating"))):
			if self.randomChance(1, 3):
				var _t12 = [JS.getp(abilityAllowed, 1), JS.getp(abilityAllowed, 0)]
				JS.setp(abilityAllowed, 0, JS.getp(_t12, 0))
				JS.setp(abilityAllowed, 1, JS.getp(_t12, 1))
	return JS.getp(JS.getp(abilityAllowed, 0), "name")

func getHighPriorityItem(ability = null, types = null, moves = null, counter = null, teamDetails = null, species = null, isLead = null):
	if moves.has("acrobatics"):
		return ""
	if ((moves.has("solarbeam")) and (not (((((moves.has("sunnyday")) or ((ability == "Drought")))) or (JS.truthy(JS.getp(teamDetails, "sun"))))))):
		return "Power Herb"
	if moves.has("shellsmash"):
		return "White Herb"
	if (JS.getp(species, "name") == "Farfetch’d"):
		return "Leek"
	if (((JS.getp(species, "name") == "Latios")) or ((JS.getp(species, "name") == "Latias"))):
		return "Soul Dew"
	if (JS.getp(species, "name") == "Lopunny"):
		return "Toxic Orb"
	if (JS.getp(species, "baseSpecies") == "Marowak"):
		return "Thick Club"
	if (JS.getp(species, "baseSpecies") == "Pikachu"):
		return "Light Ball"
	if (((JS.getp(species, "name") == "Shedinja")) or ((JS.getp(species, "name") == "Smeargle"))):
		return "Focus Sash"
	if (((JS.getp(species, "name") == "Shuckle")) and (moves.has("stickyweb"))):
		return "Mental Herb"
	if (((not (ability == "Sniper"))) and ((((ability == "Super Luck")) or (moves.has("focusenergy"))))):
		return "Scope Lens"
	if (((JS.getp(species, "name") == "Wobbuffet")) and (moves.has("destinybond"))):
		return "Custap Berry"
	if (((JS.getp(species, "name") == "Scyther")) and ((JS.to_num(counter.damagingMoves.size) > 3))):
		return "Choice Band"
	if ((((moves.has("bellydrum")) or (moves.has("tailglow")))) and (moves.has("substitute"))):
		return "Salac Berry"
	if (((((JS.getp(species, "name") == "Wobbuffet")) or ((ability == "Ripen")))) or ((ability == "Harvest"))):
		return "Sitrus Berry"
	if (ability == "Gluttony"):
		return (self.sample(["Aguav", "Figy", "Iapapa", "Mago", "Wiki"]) + " Berry")
	if (ability == "Imposter"):
		return "Choice Scarf"
	if (((ability == "Guts")) and ((JS.call_method(counter, "get", ["Physical"]) > 2))):
		return ("Toxic Orb" if types.has("Fire") else "Flame Orb")
	if (((ability == "Quick Feet")) and (moves.has("facade"))):
		return "Toxic Orb"
	if (((ability == "Toxic Boost")) or ((ability == "Poison Heal"))):
		return "Toxic Orb"
	if (((ability == "Magic Guard")) and ((JS.to_num(counter.damagingMoves.size) > 1))):
		return ("Focus Sash" if moves.has("counter") else "Life Orb")
	if (((ability == "Sheer Force")) and (JS.truthy(JS.call_method(counter, "get", ["sheerforce"])))):
		return "Life Orb"
	if (ability == "Unburden"):
		return ("White Herb" if ((moves.has("closecombat")) or (moves.has("curse"))) else "Sitrus Berry")
	if ((not (moves.has("fakeout"))) and (((moves.has("trick")) or (moves.has("switcheroo"))))):
		if (((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"]))))):
			return "Choice Scarf"
		else:
			return ("Choice Band" if (JS.call_method(counter, "get", ["Physical"]) > JS.call_method(counter, "get", ["Special"])) else "Choice Specs")
	if ((moves.has("auroraveil")) or (((moves.has("lightscreen")) and (moves.has("reflect"))))):
		return "Light Clay"
	var statusCuringAbility = ((((((ability == "Shed Skin")) or ((ability == "Natural Cure")))) or ((((ability == "Hydration")) and (moves.has("raindance"))))))
	var restWithoutSleepTalk = (((moves.has("rest")) and (not (moves.has("sleeptalk")))))
	if ((restWithoutSleepTalk) and (not (statusCuringAbility))):
		return "Chesto Berry"
	if moves.has("bellydrum"):
		return "Sitrus Berry"

func getMediumPriorityItem(ability = null, moves = null, counter = null, species = null, isLead = null):
	if JS.seq(moves.size, 1):
		var _sw1 = JS.getp(self.dex.moves.get_(JS.getp(([] + JS.iter(moves)), 0)), "category")
		if JS.seq(_sw1, "Status"):
			return "Choice Scarf"
		elif JS.seq(_sw1, "Physical"):
			return "Choice Band"
		elif JS.seq(_sw1, "Special"):
			return "Choice Specs"
	var _f2 = func(m = null):
		return (not moves.has(m))
	var choiceOK = JS.every(["fakeout", "flamecharge", "rapidspin"], _f2)
	if (((((JS.call_method(counter, "get", ["Physical"]) >= 4)) and ((not (ability == "Serene Grace"))))) and (choiceOK)):
		var _f3 = func(m_2 = null):
			return (not moves.has(m_2))
		var scarfReqs = ((((((((((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "atk")) >= 100)) or ((ability == "Huge Power")))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (ability == "Speed Boost"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) and (JS.every(["bounce", "aerialace"], _f3))))
		return ("Choice Scarf" if ((scarfReqs) and (self.randomChance(2, 3))) else "Choice Band")
	if moves.has("sunnyday"):
		return "Heat Rock"
	if (((JS.call_method(counter, "get", ["Special"]) >= 4)) or ((((JS.call_method(counter, "get", ["Special"]) >= 3)) and (moves.has("uturn"))))):
		var scarfReqs_2 = ((((((((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spa")) >= 100)) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 60)))) and ((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) <= 108)))) and ((not (ability == "Tinted Lens"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["Physical"]))))))
		return ("Choice Scarf" if ((scarfReqs_2) and (self.randomChance(2, 3))) else "Choice Specs")
	if (((JS.call_method(counter, "get", ["Physical"]) >= 4)) and (choiceOK)):
		return "Choice Band"
	if (((((((((JS.call_method(counter, "get", ["Physical"]) >= 3)) and (moves.has("defog")))) or ((((JS.call_method(counter, "get", ["Special"]) >= 3)) and (moves.has("healingwish")))))) and (not (JS.truthy(JS.call_method(counter, "get", ["priority"])))))) and (not (moves.has("uturn")))):
		return "Choice Scarf"
	if ((((moves.has("raindance")) or (moves.has("sunnyday")))) or ((((ability == "Speed Boost")) and (not (JS.truthy(JS.call_method(counter, "get", ["hazards"]))))))):
		return "Life Orb"
	var _f4 = func(m_3 = null):
		return moves.has(m_3)
	if ((JS.some(["clearsmog", "curse", "haze", "healbell", "protect", "sleeptalk"], _f4)) and ((ability == "Moody"))):
		return "Leftovers"

func getLowPriorityItem(ability = null, types = null, moves = null, abilities = null, counter = null, teamDetails = null, species = null, isLead = null):
	var defensiveStatTotal = ((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def")) + JS.getp(JS.getp(species, "baseStats"), "spd"))
	if ((((((((((((isLead) and ((not (ability == "Sturdy"))))) and (not (moves.has("substitute"))))) and (not (JS.truthy(JS.call_method(counter, "get", ["drain"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["recoil"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["recovery"])))))) and ((((((defensiveStatTotal <= 250)) and (JS.truthy(JS.call_method(counter, "get", ["hazards"]))))) or ((defensiveStatTotal <= 210))))):
		return "Focus Sash"
	var _f1 = func(m = null):
		return (not moves.has(m))
	if (((((((((((JS.to_num(counter.damagingMoves.size) >= 3)) and (not (JS.truthy(JS.call_method(counter, "get", ["damage"])))))) and ((not (ability == "Sturdy"))))) and ((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) >= 90)) or (not (moves.has("voltswitch"))))))) and (JS.every(["foulplay", "rapidspin", "substitute", "uturn"], _f1)))) and (((((((((JS.truthy(JS.call_method(counter, "get", ["speedsetup"]))) or (((JS.truthy(JS.call_method(counter, "get", ["drain"]))) and (moves.has("roost")))))) or (moves.has("trickroom")))) or (moves.has("psystrike")))) or ((((JS.to_num(JS.getp(JS.getp(species, "baseStats"), "spe")) > 40)) and ((defensiveStatTotal < 275))))))):
		return "Life Orb"
	if (((((JS.to_num(counter.damagingMoves.size) >= 4)) and (not (JS.truthy(JS.call_method(counter, "get", ["Dragon"])))))) and (not (JS.truthy(JS.call_method(counter, "get", ["Normal"]))))):
		return "Expert Belt"
	var _f2 = func(type = null):
		return (not types.has(type))
	if ((((not (moves.has("substitute"))) and (((moves.has("dragondance")) or (moves.has("swordsdance")))))) and (((moves.has("outrage")) or (((JS.every(["Bug", "Fire", "Ground", "Normal", "Poison"], _f2)) and ((not (ability == "Storm Drain")))))))):
		return "Lum Berry"

func getLevel(species = null):
	var data = JS.getp(self.randomData, JS.getp(species, "id"))
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	if (self.dex.currentMod == "gen8bdsp"):
		var tierScale = {"Uber": 76, "Unreleased": 76, "OU": 80, "UUBL": 81, "UU": 82, "RUBL": 83, "RU": 84, "NUBL": 85, "NU": 86, "PUBL": 87, "PU": 88, "ZU": 88, "NFE": 88}
		var customScale = {"delibird": 100, "dugtrio": 76, "glalie": 76, "luvdisc": 100, "spinda": 100, "unown": 100}
		var _t1 = (JS.getp(customScale, JS.getp(species, "id")) if JS.truthy(JS.getp(customScale, JS.getp(species, "id"))) else JS.getp(tierScale, JS.getp(species, "tier")))
		return (_t1 if JS.truthy(_t1) else 80)
	if JS.truthy(JS.getp(data, "level")):
		return JS.getp(data, "level")
	return 80

func getForme(species = null):
	if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
		return JS.getp(species, "battleOnly")
	if JS.truthy(JS.getp(species, "cosmeticFormes")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "cosmeticFormes")]))
	if JS.getp(species, "name").ends_with("-Gmax"):
		return JS.str_slice(JS.getp(species, "name"), 0, -5)
	if JS.includes(["Polteageist", "Zarude"], JS.getp(species, "baseSpecies")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "otherFormes")]))
	if (JS.getp(species, "baseSpecies") == "Basculin"):
		return ("Basculin" + self.sample(["", "-Blue-Striped"]))
	if (JS.getp(species, "baseSpecies") == "Magearna"):
		return ("Magearna" + self.sample(["", "-Original"]))
	if (((JS.getp(species, "baseSpecies") == "Keldeo")) and ((JS.to_num(self.gen) <= 7))):
		return ("Keldeo" + self.sample(["", "-Resolute"]))
	if (((JS.getp(species, "baseSpecies") == "Pikachu")) and ((self.dex.currentMod == "gen8"))):
		return ("Pikachu" + self.sample(["", "-Original", "-Hoenn", "-Sinnoh", "-Unova", "-Kalos", "-Alola", "-Partner", "-World"]))
	return JS.getp(species, "name")

func randomSet(species = null, teamDetails = null, isLead = null):
	species = [species]
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	species[0] = self.dex.species.get_(species[0])
	var forme = self.getForme(species[0])
	var gmax = JS.getp(species[0], "name").ends_with("-Gmax")
	var data = JS.getp(self.randomData, JS.getp(species[0], "id"))
	var randMoves = JS.getp(data, "moves")
	var movePool = ([] + JS.iter(((randMoves if JS.truthy(randMoves) else self.dex.species.getMovePool(JS.getp(species[0], "id"))))))
	var rejectedPool = []
	var ability = ""
	var item = null
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species[0], "types"))
	var abilitiesSet = JSSet.new(JS.values(JS.getp(species[0], "abilities")))
	if JS.getp(species[0], "unreleasedHidden"):
		abilitiesSet.delete(JS.getp(JS.getp(species[0], "abilities"), "H"))
	var abilities = JS.array_from(abilitiesSet)
	var moves = JSSet.new()
	var counter = [null]
	var hasHiddenPower = false
	while true:
		var pool = ((movePool if JS.truthy(movePool.size()) else rejectedPool))
		while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(pool.size()))):
			var moveid = self.sampleNoReplace(pool)
			if JS.truthy(JS.call_method(moveid, "startsWith", ["hiddenpower"])):
				if hasHiddenPower:
					continue
				hasHiddenPower = true
			moves.add(moveid)
		counter[0] = self.queryMoves(moves, JS.getp(species[0], "types"), abilities, movePool)
		var _f1 = func(checkerName = null):
			if not (JS.truthy(JS.getp(self.moveEnforcementCheckers, checkerName))):
				return false
			return JS.call_method(self.moveEnforcementCheckers, JS.key(checkerName), [movePool, moves, abilities, types, counter[0], species[0], teamDetails])
		var runEnforcementChecker = _f1
		var _it2 = JS.iter(moves)
		var _i3 = 0
		while _i3 < _it2.size():
			var moveid_2 = _it2[_i3]
			_i3 += 1
			var move = self.dex.moves.get_(moveid_2)
			var _t4 = self.shouldCullMove(move, types, moves, abilities, counter[0], movePool, teamDetails, species[0], isLead)
			var cull = JS.getp(_t4, "cull")
			var isSetup = JS.getp(_t4, "isSetup")
			if (((not JS.seq(JS.getp(move, "id"), "photongeyser"))) and ((((((JS.getp(move, "category") == "Physical")) and ((counter[0].setupType == "Special")))) or ((((JS.getp(move, "category") == "Special")) and ((counter[0].setupType == "Physical"))))))):
				var stabs = (JS.call_method(counter[0], "get", [JS.getp(JS.getp(species[0], "types"), 0)]) + ((JS.call_method(counter[0], "get", [JS.getp(JS.getp(species[0], "types"), 1)]) if JS.getp(JS.getp(species[0], "types"), 1) else 0)))
				if ((((not (types.has(JS.getp(move, "type")))) or ((stabs > 1)))) or ((JS.call_method(counter[0], "get", [JS.getp(move, "category")]) < 2))):
					cull = true
			var isLowBP = ((JS.to_num(JS.getp(move, "basePower")) < 50) if JS.truthy(JS.getp(move, "basePower")) else JS.getp(move, "basePower"))
			var _t5 = ((((not (((JS.seq(JS.getp(species[0], "id"), "genesectdouse")) and (JS.seq(JS.getp(move, "id"), "technoblast"))))) and (not (((JS.seq(JS.getp(species[0], "id"), "togekiss")) and (JS.seq(JS.getp(move, "id"), "nastyplot"))))))) and (not (((JS.seq(JS.getp(species[0], "id"), "shuckle")) and (JS.includes(["stealthrock", "stickyweb"], JS.getp(move, "id")))))))
			var _t9 = _t5
			if (_t9):
				var _t6 = (((JS.getp(move, "category") == "Status")) or (((not (types.has(JS.getp(move, "type")))) and ((not JS.seq(JS.getp(move, "id"), "judgment"))))))
				var _t8 = _t6
				if not (_t8):
					var _t7 = ((not JS.truthy(JS.getp(move, "multihit"))) if JS.truthy(isLowBP) else isLowBP)
					_t8 = (((not JS.includes(abilities, "Technician")) if JS.truthy(_t7) else _t7))
				_t9 = (_t8)
			var moveIsRejectable = (_t9)
			var notImportantSetup = (((((((not (counter[0].setupType)) or ((counter[0].setupType == "Mixed")))) or (((((JS.call_method(counter[0], "get", [counter[0].setupType]) + JS.call_method(counter[0], "get", ["Status"])) > 3)) and (not (JS.truthy(JS.call_method(counter[0], "get", ["hazards"])))))))) or ((((not JS.seq(JS.getp(move, "category"), counter[0].setupType))) and ((not (JS.getp(move, "category") == "Status")))))))
			if ((JS.truthy(moveIsRejectable)) and (((((((((((((not (cull)) and (not (isSetup)))) and (not (JS.getp(move, "weather"))))) and (not (JS.getp(move, "stallingMove"))))) and (notImportantSetup))) and (not (JS.truthy(JS.getp(move, "damage")))))) and (self.unrejectableMovesInSingles(move))))):
				if ((((((((((((((((((not (JS.truthy(JS.call_method(counter[0], "get", ["stab"])))) and (((JS.call_method(counter[0], "get", ["physicalpool"]) + JS.call_method(counter[0], "get", ["specialpool"])) > 0)))) and ((not JS.seq(JS.getp(move, "id"), "stickyweb"))))) or (((((moves.has("swordsdance")) and (JS.seq(JS.getp(species[0], "id"), "mew")))) and (JS.invoke(runEnforcementChecker, ["Flying"])))))) or (((JS.includes(abilities, "Steelworker")) and (JS.invoke(runEnforcementChecker, ["Steel"])))))) or (((JS.invoke(runEnforcementChecker, ["recovery"])) and ((not JS.seq(JS.getp(move, "id"), "stickyweb"))))))) or (JS.invoke(runEnforcementChecker, ["screens"])))) or (JS.invoke(runEnforcementChecker, ["misc"])))) or (((((isLead) or (JS.seq(JS.getp(species[0], "id"), "shuckle")))) and (JS.invoke(runEnforcementChecker, ["lead"])))))) or (((moves.has("leechseed")) and (JS.invoke(runEnforcementChecker, ["leechseed"]))))):
					cull = true
				elif (((not JS.seq(JS.getp(move, "id"), "stickyweb"))) and (not (((JS.seq(JS.getp(species[0], "id"), "azumarill")) and (JS.seq(JS.getp(move, "id"), "aquajet")))))):
					var _it10 = JS.iter(types)
					var _i11 = 0
					while _i11 < _it10.size():
						var type = _it10[_i11]
						_i11 += 1
						if JS.invoke(runEnforcementChecker, [type]):
							cull = true
			if ((JS.seq(JS.getp(move, "id"), "rest")) and (cull)):
				var sleeptalk = JS.index_of(movePool, "sleeptalk")
				if (sleeptalk >= 0):
					if (movePool.size() < 2):
						cull = false
					else:
						self.fastPop(movePool, sleeptalk)
			if ((cull) and (JS.truthy(movePool.size()))):
				if moveid_2.begins_with("hiddenpower"):
					hasHiddenPower = false
				if (((not (JS.getp(move, "category") == "Status"))) and (not (JS.truthy(JS.getp(move, "damage"))))):
					rejectedPool.append(moveid_2)
				moves.delete(moveid_2)
				break
			if ((cull) and (JS.truthy(rejectedPool.size()))):
				if moveid_2.begins_with("hiddenpower"):
					hasHiddenPower = false
				moves.delete(moveid_2)
				break
		if not ((((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (((JS.truthy(movePool.size())) or (JS.truthy(rejectedPool.size())))))):
			break
	if hasHiddenPower:
		var hpType = null
		var _it12 = JS.iter(moves)
		var _i13 = 0
		while _i13 < _it12.size():
			var move_2 = _it12[_i13]
			_i13 += 1
			if move_2.begins_with("hiddenpower"):
				hpType = JS.substr(move_2, 11)
		if not (hpType):
			JS.throw_error(JS.error("hasHiddenPower is true, but no Hidden Power move was found.", "Error"))
			return null
		var HPivs = JS.getp(self.dex.types.get_(hpType), "HPivs")
		var iv = null
		for _k14 in JS.keys(HPivs):
			iv = _k14
			JS.setp(ivs, iv, JS.getp(HPivs, iv))
	ability = self.getAbility(types, moves, abilities, counter[0], movePool, teamDetails, species[0])
	if JS.truthy(JS.getp(species[0], "requiredItems")):
		item = self.sample(JS.getp(species[0], "requiredItems"))
	else:
		item = self.getHighPriorityItem(ability, types, moves, counter[0], teamDetails, species[0], isLead)
		if (item == null):
			item = self.getMediumPriorityItem(ability, moves, counter[0], species[0], isLead)
		if (item == null):
			item = self.getLowPriorityItem(ability, types, moves, abilities, counter[0], teamDetails, species[0], isLead)
		if (item == null):
			item = "Leftovers"
	if (((item == "Leftovers")) and (types.has("Poison"))):
		item = "Black Sludge"
	var level = self.getLevel(species[0])
	var srImmunity = (((ability == "Magic Guard")) or ((item == "Heavy-Duty Boots")))
	var srWeakness = (0 if srImmunity else self.dex.getEffectiveness("Rock", species[0]))
	while (JS.to_num(JS.getp(evs, "hp")) > 1):
		var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species[0], "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
		var multipleOfFourNecessary = (((((moves.has("substitute")) and (not (JS.includes(["Leftovers", "Black Sludge"], item))))) and ((((((item == "Sitrus Berry")) or ((item == "Salac Berry")))) or ((ability == "Power Construct"))))))
		if multipleOfFourNecessary:
			if JS.seq(JS.mod(hp, 4), 0):
				break
		elif ((moves.has("bellydrum")) and ((((item == "Sitrus Berry")) or ((ability == "Gluttony"))))):
			if JS.seq(JS.mod(hp, 2), 0):
				break
		elif ((moves.has("substitute")) and (moves.has("reversal"))):
			if (JS.mod(hp, 4) > 0):
				break
		else:
			if (((srWeakness <= 0)) or ((JS.mod(hp, (JS.div(4, srWeakness))) > 0))):
				break
		JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	if ((moves.has("shellsidearm")) and ((item == "Choice Specs"))):
		JS.setp(evs, "atk", JS.getp(evs, "atk") - 8)
	var _f15 = func(m = null):
		var move_3 = self.dex.moves.get_(m)
		if ((JS.truthy(JS.getp(move_3, "damageCallback"))) or (JS.truthy(JS.getp(move_3, "damage")))):
			return true
		return (((not (JS.getp(move_3, "category") == "Physical"))) or (JS.seq(JS.getp(move_3, "id"), "bodypress")))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f15)
	if ((((((noAttackStatMoves) and (not (moves.has("transform"))))) and (((not (moves.has("shellsidearm"))) or (not (JS.truthy(JS.call_method(counter[0], "get", ["Status"])))))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 0)
	if (forme == "Nihilego"):
		JS.setp(evs, "spd", JS.getp(evs, "spd") - 32)
	if ((moves.has("gyroball")) or (moves.has("trickroom"))):
		JS.setp(evs, "spe", 0)
		JS.setp(ivs, "spe", 0)
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species[0], "baseSpecies"), "species": forme, "gender": (JS.getp(species[0], "gender") if (JS.getp(species[0], "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))), "shiny": self.randomChance(1, 1024), "gigantamax": gmax, "level": level, "moves": shuffledMoves, "ability": ability, "evs": evs, "ivs": ivs, "item": item}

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

func randomTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var seed_ = JS.call_method(self.prng, "getSeed", [])
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var pokemon = []
	var isMonotype = ((not (not (self.forceMonotype))) or (JS.call_method(ruleTable, "has", ["sametypeclause"])))
	var typePool = self.dex.types.names()
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var _t1 = JS.call_method(ruleTable, "has", ["potd"])
	var _t2 = (((null if JS.nullish(JS.getp(JS.global_obj, "Config")) else JS.getp(JS.getp(JS.global_obj, "Config"), "potd")) if (_t1) else _t1))
	var potdName = (_t2 if JS.truthy(_t2) else JS.NULL)
	var potd = (self.dex.species.get_(potdName) if JS.truthy(potdName) else JS.NULL)
	var baseFormes = {}
	var typeCount = {}
	var typeComboCount = {}
	var typeWeaknesses = {}
	var typeDoubleWeaknesses = {}
	var teamDetails = {}
	var numMaxLevelPokemon = 0
	var pokemonList = []
	var _it3 = JS.keys(self.randomData)
	var _i4 = 0
	while _i4 < _it3.size():
		var poke = _it3[_i4]
		_i4 += 1
		if JS.truthy((null if JS.nullish(JS.getp(self.randomData, poke)) else JS.getp(JS.getp(self.randomData, poke), "moves"))):
			pokemonList.append(poke)
	var _t5 = self.getPokemonPool(type, pokemon, isMonotype, pokemonList)
	var pokemonPool = JS.getp(_t5, 0)
	var baseSpeciesPool = JS.getp(_t5, 1)
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = self.sampleNoReplace(baseSpeciesPool)
		var species = self.dex.species.get_(self.sample(JS.getp(pokemonPool, baseSpecies)))
		if not (JS.getp(species, "exists")):
			continue
		if JS.truthy(JS.getp(baseFormes, JS.getp(species, "baseSpecies"))):
			continue
		var types = JS.getp(species, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var weakToFreezeDry = ((((self.dex.getEffectiveness("Ice", species) > 0)) or ((((self.dex.getEffectiveness("Ice", species) > -2)) and (JS.includes(types, "Water"))))))
		var _t6 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t6 if JS.truthy(_t6) else 1)
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var skip = false
			var _it7 = types
			var _i8 = 0
			while _i8 < _it7.size():
				var typeName = _it7[_i8]
				_i8 += 1
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				continue
			var _it9 = self.dex.types.names()
			var _i10 = 0
			while _i10 < _it9.size():
				var typeName_2 = _it9[_i10]
				_i10 += 1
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
			var _f11 = func(a = null):
				return JS.includes(["Dry Skin", "Fluffy"], a)
			if ((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f11).size()))):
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
		var set_ = self.randomSet(species, teamDetails, ((((JS.seq(pokemon.size(), 0)) and (not (JS.call_method(ruleTable, "has", ["pickedteamsize"]))))) and (not (JS.call_method(ruleTable, "has", ["teampreview"])))))
		pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species, "baseSpecies"), 1)
		var _it12 = types
		var _i13 = 0
		while _i13 < _it12.size():
			var typeName_3 = _it12[_i13]
			_i13 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		var _it14 = self.dex.types.names()
		var _i15 = 0
		while _i15 < _it14.size():
			var typeName_4 = _it14[_i15]
			_i15 += 1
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
		if (((JS.getp(set_, "ability") == "Drought")) or (JS.includes(JS.getp(set_, "moves"), "sunnyday"))):
			JS.setp(teamDetails, "sun", 1)
		if (JS.getp(set_, "ability") == "Sand Stream"):
			JS.setp(teamDetails, "sand", 1)
		if (JS.getp(set_, "ability") == "Snow Warning"):
			JS.setp(teamDetails, "hail", 1)
		if JS.includes(JS.getp(set_, "moves"), "spikes"):
			JS.setp(teamDetails, "spikes", (((JS.getp(teamDetails, "spikes") if JS.truthy(JS.getp(teamDetails, "spikes")) else 0)) + 1))
		if JS.includes(JS.getp(set_, "moves"), "stealthrock"):
			JS.setp(teamDetails, "stealthRock", 1)
		if JS.includes(JS.getp(set_, "moves"), "stickyweb"):
			JS.setp(teamDetails, "stickyWeb", 1)
		if JS.includes(JS.getp(set_, "moves"), "toxicspikes"):
			JS.setp(teamDetails, "toxicSpikes", 1)
		if JS.includes(JS.getp(set_, "moves"), "defog"):
			JS.setp(teamDetails, "defog", 1)
		if JS.includes(JS.getp(set_, "moves"), "rapidspin"):
			JS.setp(teamDetails, "rapidSpin", 1)
		if ((JS.includes(JS.getp(set_, "moves"), "auroraveil")) or (((JS.includes(JS.getp(set_, "moves"), "reflect")) and (JS.includes(JS.getp(set_, "moves"), "lightscreen"))))):
			JS.setp(teamDetails, "screens", 1)
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

