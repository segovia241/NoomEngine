class_name PSPokemon
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/pokemon.ts (Pokemon).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var side = null
var battle = null
var set_ = null
var name = null
var fullname = null
var level = null
var gender = null
var happiness = null
var pokeball = null
var dynamaxLevel = null
var gigantamax = null
var baseHpType = null
var baseHpPower = null
var baseMoveSlots = null
var moveSlots = null
var ppUps = null
var hpType = null
var hpPower = null
var position = null
var details = null
var baseSpecies = null
var species = null
var speciesState = null
var status = null
var statusState = null
var volatiles = null
var showCure = null
var baseStoredStats = null
var storedStats = null
var boosts = null
var baseAbility = null
var ability = null
var abilityState = null
var item = null
var itemState = null
var lastItem = null
var usedItemThisTurn = null
var ateBerry = null
var itemKnockedOff = null
var trapped = null
var maybeTrapped = null
var maybeDisabled = null
var maybeLocked = null
var illusion = null
var transformed = null
var maxhp = null
var baseMaxhp = null
var hp = null
var fainted = null
var faintQueued = null
var subFainted = null
var formeRegression = null
var types = null
var addedType = null
var knownType = null
var apparentType = null
var switchFlag = null
var forceSwitchFlag = null
var pursuitActivated = null
var skipPursuit = null
var newlySwitched = null
var beingCalledBack = null
var lastMove = null
var lastMoveEncore = null
var lastMoveUsed = null
var lastMoveTargetLoc = null
var moveThisTurn = null
var statsRaisedThisTurn = null
var statsLoweredThisTurn = null
var moveLastTurnResult = null
var moveThisTurnResult = null
var hurtThisTurn = null
var lastDamage = null
var attackedBy = null
var timesAttacked = null
var isActive = null
var activeTurns = null
var activeMoveActions = null
var previouslySwitchedIn = null
var truantTurn = null
var bondTriggered = null
var heroMessageDisplayed = null
var swordBoost = null
var shieldBoost = null
var syrupTriggered = null
var stellarBoostedTypes = null
var isStarted = null
var duringMove = null
var weighthg = null
var speed = null
var canMegaEvo = null
var canMegaEvoX = null
var canMegaEvoY = null
var canUltraBurst = null
var canGigantamax = null
var canTerastallize = null
var teraType = null
var baseTypes = null
var terastallized = null
var staleness = null
var pendingStaleness = null
var volatileStaleness = null
var modifiedStats = null
var modifyStat = null
var recalculateStats = null
var m = null
var getFullDetails = null
var getHealth = null
const _CTOR_FIELDS_PSPokemon = {"ability": true, "abilityState": true, "activeMoveActions": true, "activeTurns": true, "addedType": true, "apparentType": true, "ateBerry": true, "attackedBy": true, "baseAbility": true, "baseHpPower": true, "baseHpType": true, "baseMaxhp": true, "baseMoveSlots": true, "baseSpecies": true, "baseStoredStats": true, "baseTypes": true, "battle": true, "beingCalledBack": true, "bondTriggered": true, "boosts": true, "canGigantamax": true, "canMegaEvo": true, "canMegaEvoX": true, "canMegaEvoY": true, "canTerastallize": true, "canUltraBurst": true, "details": true, "duringMove": true, "dynamaxLevel": true, "faintQueued": true, "fainted": true, "forceSwitchFlag": true, "formeRegression": true, "fullname": true, "gender": true, "getFullDetails": true, "getHealth": true, "gigantamax": true, "happiness": true, "heroMessageDisplayed": true, "hp": true, "hpPower": true, "hpType": true, "hurtThisTurn": true, "illusion": true, "isActive": true, "isStarted": true, "item": true, "itemKnockedOff": true, "itemState": true, "knownType": true, "lastDamage": true, "lastItem": true, "lastMove": true, "lastMoveEncore": true, "lastMoveUsed": true, "level": true, "m": true, "maxhp": true, "maybeDisabled": true, "maybeLocked": true, "maybeTrapped": true, "moveSlots": true, "moveThisTurn": true, "name": true, "newlySwitched": true, "pokeball": true, "position": true, "ppUps": true, "previouslySwitchedIn": true, "pursuitActivated": true, "set_": true, "shieldBoost": true, "showCure": true, "side": true, "skipPursuit": true, "species": true, "speciesState": true, "speed": true, "statsLoweredThisTurn": true, "statsRaisedThisTurn": true, "status": true, "statusState": true, "stellarBoostedTypes": true, "storedStats": true, "subFainted": true, "switchFlag": true, "swordBoost": true, "syrupTriggered": true, "teraType": true, "timesAttacked": true, "transformed": true, "trapped": true, "truantTurn": true, "types": true, "usedItemThisTurn": true, "volatiles": true, "weighthg": true}
var moves:
	get:
		return _js_get_moves()
	set(value):
		pass
var baseMoves:
	get:
		return _js_get_baseMoves()
	set(value):
		pass

func _init(set_ = null, side = null) -> void:
	if PSObject._skip_init:
		return
	var _f1 = func():
		var health = JS.call_fn(self.getHealth, self, [])
		var details = self.details
		if self.illusion:
			details = self.illusion.getUpdatedDetails((self.illusion.level if JS.call_method(self.battle.ruleTable, "has", ["illusionlevelmod"]) else self.level))
		if self.terastallized:
			details = details + (", tera:" + self.terastallized)
		return {"side": JS.getp(health, "side"), "secret": (details + "|" + JS.getp(health, "secret")), "shared": (details + "|" + JS.getp(health, "shared"))}
	self.getFullDetails = _f1
	var _f4 = func():
		if not (JS.truthy(self.hp)):
			return {"side": self.side.id, "secret": "0 fnt", "shared": "0 fnt"}
		var secret = (JS.string(self.hp) + "/" + JS.string(self.maxhp))
		var shared = null
		if self.battle.reportExactHP:
			shared = secret
		elif self.battle.dex.currentMod.begins_with("champions"):
			var _t2 = JS.floor_(JS.div((100 * self.hp), self.maxhp))
			var percentage = (_t2 if JS.truthy(_t2) else 1)
			shared = (JS.string(percentage) + "/100")
			if JS.seq(percentage, 20):
				shared = shared + ("y" if ((self.hp * 5) > JS.to_num(self.maxhp)) else "r")
			elif JS.seq(percentage, 50):
				shared = shared + ("g" if ((self.hp * 2) > JS.to_num(self.maxhp)) else "y")
		elif ((self.battle.reportPercentages) or ((JS.to_num(self.battle.gen) >= 7))):
			var percentage_2 = JS.ceil_(JS.div((100 * self.hp), self.maxhp))
			if ((JS.seq(percentage_2, 100)) and ((JS.to_num(self.hp) < JS.to_num(self.maxhp)))):
				percentage_2 = 99
			shared = (JS.string(percentage_2) + "/100")
		else:
			var _t3 = JS.floor_(JS.div((48 * self.hp), self.maxhp))
			var pixels = (_t3 if JS.truthy(_t3) else 1)
			shared = (JS.string(pixels) + "/48")
			if (JS.to_num(self.battle.gen) >= 5):
				if JS.seq(pixels, 9):
					shared = shared + ("y" if ((self.hp * 5) > JS.to_num(self.maxhp)) else "r")
				elif JS.seq(pixels, 24):
					shared = shared + ("g" if ((self.hp * 2) > JS.to_num(self.maxhp)) else "y")
		if JS.truthy(self.status):
			secret = secret + (" " + JS.string(self.status))
			shared = shared + (" " + JS.string(self.status))
		return {"side": self.side.id, "secret": secret, "shared": shared}
	self.getHealth = _f4
	self.side = side
	self.battle = side.battle
	self.m = {}
	var pokemonScripts = JS.getp(JS.getp(self.battle.dex.data, "Scripts"), "pokemon")
	if JS.truthy(pokemonScripts):
		JS.assign(self, pokemonScripts)
	if JS.truthy(JS.getp(self.battle.format, "pokemon")):
		JS.assign(self, JS.getp(self.battle.format, "pokemon"))
	if (JS.type_of(set_) == "string"):
		set_ = {"name": set_}
	self.baseSpecies = self.battle.dex.species.get_((JS.getp(set_, "species") if JS.truthy(JS.getp(set_, "species")) else JS.getp(set_, "name")))
	if not (JS.getp(self.baseSpecies, "exists")):
		JS.throw_error(JS.error(("Unidentified species: " + JS.getp(self.baseSpecies, "name")), "Error"))
		return
	self.set_ = set_
	self.species = self.baseSpecies
	if ((JS.seq(JS.getp(set_, "name"), JS.getp(set_, "species"))) or (not (JS.truthy(JS.getp(set_, "name"))))):
		JS.setp(set_, "name", JS.getp(self.baseSpecies, "baseSpecies"))
	self.speciesState = self.battle.initEffectState({"id": JS.getp(self.species, "id")})
	self.name = JS.call_method(JS.getp(set_, "name"), "substr", [0, 20])
	self.fullname = (self.side.id + ": " + self.name)
	var _t5 = (JS.getp(set_, "adjustLevel") if JS.truthy(JS.getp(set_, "adjustLevel")) else JS.getp(set_, "level"))
	JS.setp(set_, "level", JS.call_fn(self.battle.clampIntRange, self.battle, [(_t5 if JS.truthy(_t5) else 100), 1, 9999]))
	self.level = JS.getp(set_, "level")
	var genders = {"__proto__": JS.NULL, "M": "M", "F": "F", "N": "N"}
	var _t6 = (JS.getp(genders, JS.getp(set_, "gender")) if (JS.getp(genders, JS.getp(set_, "gender"))) else JS.getp(self.species, "gender"))
	self.gender = (_t6 if (_t6) else self.battle.sample(["M", "F"]))
	if (self.gender == "N"):
		self.gender = ""
	self.happiness = (JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(set_, "happiness"), 0, 255]) if (JS.type_of(JS.getp(set_, "happiness")) == "number") else 255)
	if (JS.getp(self.battle.format, "mod") == "gen7letsgo"):
		self.happiness = 70
	var _t7 = JS.invoke(PSDexMod.toID, [JS.getp(self.set_, "pokeball")])
	self.pokeball = (_t7 if JS.truthy(_t7) else "pokeball")
	self.dynamaxLevel = (JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(set_, "dynamaxLevel"), 0, 10]) if (JS.type_of(JS.getp(set_, "dynamaxLevel")) == "number") else 10)
	self.gigantamax = (JS.getp(self.set_, "gigantamax") if (JS.getp(self.set_, "gigantamax")) else false)
	self.baseMoveSlots = []
	self.moveSlots = []
	self.ppUps = []
	if not (JS.truthy((null if JS.nullish(JS.getp(self.set_, "moves")) else JS.getp(self.set_, "moves").size()))):
		JS.throw_error(JS.error(("Set " + self.name + " has no moves"), "Error"))
		return
	var _it8 = JS.getp(self.set_, "moves")
	var _i9 = 0
	while _i9 < _it8.size():
		var moveid = _it8[_i9]
		_i9 += 1
		var move = self.battle.dex.moves.get_(moveid)
		if not (JS.truthy(JS.getp(move, "id"))):
			continue
		if ((JS.seq(JS.getp(move, "id"), "hiddenpower")) and ((not (JS.getp(move, "type") == "Normal")))):
			if not (JS.truthy(JS.getp(set_, "hpType"))):
				JS.setp(set_, "hpType", JS.getp(move, "type"))
			move = self.battle.dex.moves.get_("hiddenpower")
		var ppUps = (0 if ((JS.getp(move, "noPPBoosts")) or (JS.seq(JS.getp(move, "id"), "trumpcard"))) else 3)
		var basePP = self.battle.calculatePP(move, ppUps)
		self.baseMoveSlots.append({"move": JS.getp(move, "name"), "id": JS.getp(move, "id"), "pp": basePP, "maxpp": basePP, "target": JS.getp(move, "target"), "disabled": false, "disabledSource": "", "used": false})
		self.ppUps.append(ppUps)
	self.position = 0
	self.details = self.getUpdatedDetails()
	self.status = ""
	self.statusState = self.battle.initEffectState({})
	self.volatiles = {}
	self.showCure = null
	if not (JS.truthy(JS.getp(self.set_, "evs"))):
		JS.setp(self.set_, "evs", {"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0})
	if not (JS.truthy(JS.getp(self.set_, "ivs"))):
		JS.setp(self.set_, "ivs", {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31})
	var stats = {"hp": 31, "atk": 31, "def": 31, "spe": 31, "spa": 31, "spd": 31}
	var stat = null
	for _k10 in JS.keys(stats):
		stat = _k10
		if not (JS.truthy(JS.getp(JS.getp(self.set_, "evs"), stat))):
			JS.setp(JS.getp(self.set_, "evs"), stat, 0)
		if ((not (JS.truthy(JS.getp(JS.getp(self.set_, "ivs"), stat)))) and ((not JS.seq(JS.getp(JS.getp(self.set_, "ivs"), stat), 0)))):
			JS.setp(JS.getp(self.set_, "ivs"), stat, 31)
	for _k11 in JS.keys(JS.getp(self.set_, "evs")):
		stat = _k11
		JS.setp(JS.getp(self.set_, "evs"), stat, JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(JS.getp(self.set_, "evs"), stat), 0, 255]))
	for _k12 in JS.keys(JS.getp(self.set_, "ivs")):
		stat = _k12
		JS.setp(JS.getp(self.set_, "ivs"), stat, JS.call_fn(self.battle.clampIntRange, self.battle, [JS.getp(JS.getp(self.set_, "ivs"), stat), 0, 31]))
	if ((JS.truthy(self.battle.gen)) and ((JS.to_num(self.battle.gen) <= 2))):
		for _k13 in JS.keys(JS.getp(self.set_, "ivs")):
			stat = _k13
			JS.setp(JS.getp(self.set_, "ivs"), stat, JS.bit_and(JS.getp(JS.getp(self.set_, "ivs"), stat), 30))
	var hpData = self.battle.dex.getHiddenPower(JS.getp(self.set_, "ivs"))
	self.hpType = (JS.getp(set_, "hpType") if JS.truthy(JS.getp(set_, "hpType")) else JS.getp(hpData, "type"))
	self.hpPower = JS.getp(hpData, "power")
	self.baseHpType = self.hpType
	self.baseHpPower = self.hpPower
	self.baseStoredStats = JS.NULL
	self.storedStats = {"atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}
	self.boosts = {"atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0, "accuracy": 0, "evasion": 0}
	self.baseAbility = JS.invoke(PSDexMod.toID, [JS.getp(set_, "ability")])
	self.ability = self.baseAbility
	self.abilityState = self.battle.initEffectState({"id": self.ability, "target": self})
	self.item = JS.invoke(PSDexMod.toID, [JS.getp(set_, "item")])
	self.itemState = self.battle.initEffectState({"id": self.item, "target": self})
	self.lastItem = ""
	self.usedItemThisTurn = false
	self.ateBerry = false
	self.itemKnockedOff = false
	self.trapped = false
	self.maybeTrapped = false
	self.maybeDisabled = false
	self.maybeLocked = false
	self.illusion = JS.NULL
	self.transformed = false
	self.fainted = false
	self.faintQueued = false
	self.subFainted = JS.NULL
	self.formeRegression = false
	self.types = JS.getp(self.baseSpecies, "types")
	self.baseTypes = self.types
	self.addedType = ""
	self.knownType = true
	self.apparentType = JS.join(JS.getp(self.baseSpecies, "types"), "/")
	self.teraType = (JS.getp(self.set_, "teraType") if (JS.getp(self.set_, "teraType")) else JS.getp(self.types, 0))
	self.switchFlag = false
	self.forceSwitchFlag = false
	self.pursuitActivated = false
	self.skipPursuit = false
	self.newlySwitched = false
	self.beingCalledBack = false
	self.lastMove = JS.NULL
	self.lastMoveEncore = JS.NULL
	self.lastMoveUsed = JS.NULL
	self.moveThisTurn = ""
	self.statsRaisedThisTurn = false
	self.statsLoweredThisTurn = false
	self.hurtThisTurn = JS.NULL
	self.lastDamage = 0
	self.attackedBy = []
	self.timesAttacked = 0
	self.isActive = false
	self.activeTurns = 0
	self.activeMoveActions = 0
	self.previouslySwitchedIn = 0
	self.truantTurn = false
	self.bondTriggered = false
	self.heroMessageDisplayed = false
	self.swordBoost = false
	self.shieldBoost = false
	self.syrupTriggered = false
	self.stellarBoostedTypes = []
	self.isStarted = false
	self.duringMove = false
	self.weighthg = 1
	self.speed = 0
	self.canMegaEvo = self.battle.actions.canMegaEvo(self)
	self.canMegaEvoX = (null if JS.nullish(self.battle.actions.canMegaEvoX) else JS.call_fn(self.battle.actions.canMegaEvoX, self.battle.actions, [self]))
	self.canMegaEvoY = (null if JS.nullish(self.battle.actions.canMegaEvoY) else JS.call_fn(self.battle.actions.canMegaEvoY, self.battle.actions, [self]))
	self.canUltraBurst = self.battle.actions.canUltraBurst(self)
	self.canGigantamax = (JS.getp(self.baseSpecies, "canGigantamax") if (JS.getp(self.baseSpecies, "canGigantamax")) else JS.NULL)
	self.canTerastallize = self.battle.actions.canTerastallize(self)
	if JS.seq(self.battle.gen, 1):
		self.modifiedStats = {"atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}
	self.maxhp = 0
	self.baseMaxhp = 0
	self.hp = 0
	self.clearVolatile()
	self.hp = self.maxhp

func _js_get_moves():
	var _f1 = func(moveSlot = null):
		return JS.getp(moveSlot, "id")
	return JS.map(self.moveSlots, _f1)

func _js_get_baseMoves():
	var _f1 = func(moveSlot = null):
		return JS.getp(moveSlot, "id")
	return JS.map(self.baseMoveSlots, _f1)

func toJSON():
	if _dyn.has("toJSON"):
		return JS.call_fn(_dyn["toJSON"], self, [])
	return PSStateMod.State.serializePokemon(self)

func getSlot():
	if _dyn.has("getSlot"):
		return JS.call_fn(_dyn["getSlot"], self, [])
	var positionOffset = (JS.floor_(JS.div(self.side.n, 2)) * self.side.active.size())
	var positionLetter = JS.char_at("abcdef", (self.position + positionOffset))
	return ((self.side.id + positionLetter))

func getFieldPositionValue():
	if _dyn.has("getFieldPositionValue"):
		return JS.call_fn(_dyn["getFieldPositionValue"], self, [])
	return (self.side.n + (self.battle.sides.size() * self.position))

func toString():
	if _dyn.has("toString"):
		return JS.call_fn(_dyn["toString"], self, [])
	var fullname = (self.illusion.fullname if self.illusion else self.fullname)
	return ((JS.string(self.getSlot()) + JS.str_slice(fullname, 2)) if self.isActive else fullname)

func getUpdatedDetails(level = null):
	if _dyn.has("getUpdatedDetails"):
		return JS.call_fn(_dyn["getUpdatedDetails"], self, [level])
	var name_ = JS.getp(self.species, "name")
	if JS.includes(["Greninja-Bond", "Rockruff-Dusk"], name_):
		name_ = JS.getp(self.species, "baseSpecies")
	if not (JS.truthy(level)):
		level = self.level
	return (((name_ + (("" if JS.seq(level, 100) else (", L" + JS.string(level))))) + (("" if (self.gender == "") else (", " + self.gender)))) + ((", shiny" if JS.getp(self.set_, "shiny") else "")))

func updateSpeed():
	if _dyn.has("updateSpeed"):
		return JS.call_fn(_dyn["updateSpeed"], self, [])
	self.speed = self.getActionSpeed()

func calculateStat(statName = null, boost = null, modifier = null, statUser = null):
	if _dyn.has("calculateStat"):
		return JS.call_fn(_dyn["calculateStat"], self, [statName, boost, modifier, statUser])
	statName = JS.invoke(PSDexMod.toID, [statName])
	if (statName == "hp"):
		JS.throw_error(JS.error("Please read `maxhp` directly", "Error"))
		return null
	var stat = JS.getp(self.storedStats, statName)
	if JS.has_key(self.battle.field.pseudoWeather, "wonderroom"):
		if (statName == "def"):
			stat = JS.getp(self.storedStats, "spd")
		elif (statName == "spd"):
			stat = JS.getp(self.storedStats, "def")
	var boosts = {}
	var boostName = statName
	JS.setp(boosts, boostName, boost)
	boosts = self.battle.runEvent("ModifyBoost", (statUser if (statUser) else self), JS.NULL, JS.NULL, boosts)
	boost = JS.getp(boosts, boostName)
	var boostTable = [1, 1.5, 2, 2.5, 3, 3.5, 4]
	if (boost > 6):
		boost = 6
	if (boost < -6):
		boost = -6
	if (boost >= 0):
		stat = JS.floor_((stat * JS.to_num(JS.getp(boostTable, boost))))
	else:
		stat = JS.floor_(JS.div(stat, JS.getp(boostTable, (-boost))))
	return self.battle.modify(stat, ((modifier if JS.truthy(modifier) else 1)))

func getStat(statName = null, unboosted = null, unmodified = null):
	if _dyn.has("getStat"):
		return JS.call_fn(_dyn["getStat"], self, [statName, unboosted, unmodified])
	statName = JS.invoke(PSDexMod.toID, [statName])
	if (statName == "hp"):
		JS.throw_error(JS.error("Please read `maxhp` directly", "Error"))
		return null
	var stat = JS.getp(self.storedStats, statName)
	if ((unmodified) and (JS.has_key(self.battle.field.pseudoWeather, "wonderroom"))):
		if (statName == "def"):
			statName = "spd"
		elif (statName == "spd"):
			statName = "def"
	if not (unboosted):
		var boosts = self.boosts
		if not (unmodified):
			boosts = self.battle.runEvent("ModifyBoost", self, JS.NULL, JS.NULL, JS.merge([boosts]))
		var boost = JS.getp(boosts, statName)
		var boostTable = [1, 1.5, 2, 2.5, 3, 3.5, 4]
		if (boost > 6):
			boost = 6
		if (boost < -6):
			boost = -6
		if (boost >= 0):
			stat = JS.floor_((stat * JS.to_num(JS.getp(boostTable, boost))))
		else:
			stat = JS.floor_(JS.div(stat, JS.getp(boostTable, (-boost))))
	if not (unmodified):
		var statTable = {"atk": "Atk", "def": "Def", "spa": "SpA", "spd": "SpD", "spe": "Spe"}
		stat = self.battle.runEvent(("Modify" + JS.getp(statTable, statName)), self, JS.NULL, JS.NULL, stat)
	if (((((statName == "spe")) and ((stat > 10000)))) and (not (JS.truthy((null if JS.nullish(JS.getp(self.battle.format, "battle")) else JS.getp(JS.getp(self.battle.format, "battle"), "trunc")))))):
		stat = 10000
	return stat

func getActionSpeed():
	if _dyn.has("getActionSpeed"):
		return JS.call_fn(_dyn["getActionSpeed"], self, [])
	var speed = self.getStat("spe", false, false)
	var trickRoomCheck = ((not self.battle.field.getPseudoWeather("trickroom")) if JS.call_method(self.battle.ruleTable, "has", ["twisteddimensionmod"]) else self.battle.field.getPseudoWeather("trickroom"))
	if trickRoomCheck:
		speed = (10000 - speed)
	return JS.call_fn(self.battle.trunc, self.battle, [speed, 13])

func getBestStat(unboosted = null, unmodified = null):
	if _dyn.has("getBestStat"):
		return JS.call_fn(_dyn["getBestStat"], self, [unboosted, unmodified])
	var statName = "atk"
	var bestStat = 0
	var stats = ["atk", "def", "spa", "spd", "spe"]
	var _it1 = stats
	var _i2 = 0
	while _i2 < _it1.size():
		var i = _it1[_i2]
		_i2 += 1
		if (self.getStat(i, unboosted, unmodified) > bestStat):
			statName = i
			bestStat = self.getStat(i, unboosted, unmodified)
	return statName

func getWeight():
	if _dyn.has("getWeight"):
		return JS.call_fn(_dyn["getWeight"], self, [])
	var weighthg = self.battle.runEvent("ModifyWeight", self, JS.NULL, JS.NULL, self.weighthg)
	return JS.max_(1, weighthg)

func getMoveData(move = null):
	if _dyn.has("getMoveData"):
		return JS.call_fn(_dyn["getMoveData"], self, [move])
	move = self.battle.dex.moves.get_(move)
	var _it1 = self.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(JS.getp(moveSlot, "id"), JS.getp(move, "id")):
			return moveSlot
	return JS.NULL

func getMoveSlot(slotIndex = null):
	if _dyn.has("getMoveSlot"):
		return JS.call_fn(_dyn["getMoveSlot"], self, [slotIndex])
	if (((slotIndex < 0)) or ((slotIndex >= self.moveSlots.size()))):
		return JS.NULL
	return JS.getp(self.moveSlots, slotIndex)

func getMoveHitData(move = null):
	if _dyn.has("getMoveHitData"):
		return JS.call_fn(_dyn["getMoveHitData"], self, [move])
	if not (JS.truthy(JS.getp(move, "moveHitData"))):
		JS.setp(move, "moveHitData", {})
	var slot = self.getSlot()
	var _t1 = JS.getp(JS.getp(move, "moveHitData"), slot)
	if not JS.truthy(_t1):
		JS.setp(JS.getp(move, "moveHitData"), slot, {"crit": false, "typeMod": 0, "bypassProtect": false})
		_t1 = (JS.getp(JS.getp(move, "moveHitData"), slot))
	return _t1

func alliesAndSelf():
	if _dyn.has("alliesAndSelf"):
		return JS.call_fn(_dyn["alliesAndSelf"], self, [])
	return self.side.allies()

func allies():
	if _dyn.has("allies"):
		return JS.call_fn(_dyn["allies"], self, [])
	var _f1 = func(ally = null):
		return (not JS.seq(ally, self))
	return JS.filter(self.side.allies(), _f1)

func adjacentAllies():
	if _dyn.has("adjacentAllies"):
		return JS.call_fn(_dyn["adjacentAllies"], self, [])
	var _f1 = func(ally = null):
		return self.isAdjacent(ally)
	return JS.filter(self.side.allies(), _f1)

func foes(all = null):
	if _dyn.has("foes"):
		return JS.call_fn(_dyn["foes"], self, [all])
	return self.side.foes(all)

func adjacentFoes():
	if _dyn.has("adjacentFoes"):
		return JS.call_fn(_dyn["adjacentFoes"], self, [])
	if (JS.to_num(self.battle.activePerHalf) <= 2):
		return self.side.foes()
	var _f1 = func(foe = null):
		return self.isAdjacent(foe)
	return JS.filter(self.side.foes(), _f1)

func isAlly(pokemon = null):
	if _dyn.has("isAlly"):
		return JS.call_fn(_dyn["isAlly"], self, [pokemon])
	return ((not (not (pokemon))) and (((JS.seq(self.side, pokemon.side)) or (JS.seq(self.side.allySide, pokemon.side)))))

func isAdjacent(pokemon2 = null):
	if _dyn.has("isAdjacent"):
		return JS.call_fn(_dyn["isAdjacent"], self, [pokemon2])
	if ((self.fainted) or (pokemon2.fainted)):
		return false
	if (JS.to_num(self.battle.activePerHalf) <= 2):
		return (not JS.seq(self, pokemon2))
	if JS.seq(self.side, pokemon2.side):
		return JS.seq(JS.num(abs((self.position - pokemon2.position))), 1)
	return (JS.num(abs((((self.position + pokemon2.position) + 1) - self.side.active.size()))) <= 1)

func getUndynamaxedHP(amount = null):
	if _dyn.has("getUndynamaxedHP"):
		return JS.call_fn(_dyn["getUndynamaxedHP"], self, [amount])
	var hp = (amount if JS.truthy(amount) else self.hp)
	if JS.truthy(JS.getp(self.volatiles, "dynamax")):
		return JS.ceil_(JS.div((hp * self.baseMaxhp), self.maxhp))
	return hp

func getSmartTargets(target = null, move = null):
	if _dyn.has("getSmartTargets"):
		return JS.call_fn(_dyn["getSmartTargets"], self, [target, move])
	var target2 = JS.getp(target.adjacentAllies(), 0)
	if ((((not (target2)) or (JS.seq(target2, self)))) or (not (JS.truthy(target2.hp)))):
		JS.setp(move, "smartTarget", false)
		return [target]
	if not (JS.truthy(target.hp)):
		JS.setp(move, "smartTarget", false)
		return [target2]
	return [target, target2]

func getAtLoc(targetLoc = null):
	if _dyn.has("getAtLoc"):
		return JS.call_fn(_dyn["getAtLoc"], self, [targetLoc])
	var side = JS.getp(self.battle.sides, (JS.mod(self.side.n, 2) if (targetLoc < 0) else JS.mod(((self.side.n + 1)), 2)))
	targetLoc = JS.num(abs(targetLoc))
	if (targetLoc > side.active.size()):
		targetLoc = targetLoc - side.active.size()
		side = JS.getp(self.battle.sides, (side.n + 2))
	return JS.getp(side.active, (targetLoc - 1))

func getLocOf(target = null):
	if _dyn.has("getLocOf"):
		return JS.call_fn(_dyn["getLocOf"], self, [target])
	var positionOffset = (JS.floor_(JS.div(target.side.n, 2)) * target.side.active.size())
	var position = ((target.position + positionOffset) + 1)
	var sameHalf = JS.seq((JS.mod(self.side.n, 2)), (JS.mod(target.side.n, 2)))
	return ((-position) if sameHalf else position)

func getMoveTargets(move = null, target = null):
	if _dyn.has("getMoveTargets"):
		return JS.call_fn(_dyn["getMoveTargets"], self, [move, target])
	var targets = []
	var _sw1 = JS.getp(move, "target")
	var _ft2 = false
	var _cont3 = false
	while true:
		if _ft2 or JS.seq(_sw1, "all") or JS.seq(_sw1, "foeSide") or JS.seq(_sw1, "allySide") or JS.seq(_sw1, "allyTeam"):
			_ft2 = true
			if not (JS.getp(move, "target").begins_with("foe")):
				JS.push(targets, JS.iter(self.alliesAndSelf()))
			if not (JS.getp(move, "target").begins_with("ally")):
				JS.push(targets, JS.iter(self.foes(true)))
			if ((JS.truthy(targets.size())) and (not (JS.includes(targets, target)))):
				self.battle.retargetLastMove(JS.getp(targets, (targets.size() - 1)))
			break
		if _ft2 or JS.seq(_sw1, "allAdjacent"):
			_ft2 = true
			JS.push(targets, JS.iter(self.adjacentAllies()))
		if _ft2 or JS.seq(_sw1, "allAdjacentFoes"):
			_ft2 = true
			JS.push(targets, JS.iter(self.adjacentFoes()))
			if ((JS.truthy(targets.size())) and (not (JS.includes(targets, target)))):
				self.battle.retargetLastMove(JS.getp(targets, (targets.size() - 1)))
			break
		if _ft2 or JS.seq(_sw1, "allies"):
			_ft2 = true
			targets = self.alliesAndSelf()
			break
		if _ft2 or true:
			_ft2 = true
			var selectedTarget = target
			if ((not (target)) or (((((target.fainted) and (not (target.isAlly(self))))) and ((not (self.battle.gameType == "freeforall")))))):
				var possibleTarget = self.battle.getRandomTarget(self, move)
				if not (possibleTarget):
					return {"targets": [], "pressureTargets": []}
				target = possibleTarget
			if (((JS.to_num(self.battle.activePerHalf) > 1)) and (not (JS.getp(move, "tracksTarget")))):
				target = self.battle.priorityEvent("RedirectTarget", self, self, move, target)
			if JS.getp(move, "smartTarget"):
				targets = self.getSmartTargets(target, move)
				target = JS.getp(targets, 0)
			else:
				targets.append(target)
			if ((target.fainted) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "futuremove"))))):
				return {"targets": [], "pressureTargets": []}
			if (not JS.seq(selectedTarget, target)):
				self.battle.retargetLastMove(target)
		break
	if _cont3:
		pass
	var pressureTargets = targets
	if (JS.getp(move, "target") == "foeSide"):
		pressureTargets = []
	if JS.truthy(JS.getp(JS.getp(move, "flags"), "mustpressure")):
		pressureTargets = self.foes()
	return {"targets": targets, "pressureTargets": pressureTargets}

func ignoringAbility():
	if _dyn.has("ignoringAbility"):
		return JS.call_fn(_dyn["ignoringAbility"], self, [])
	if (((JS.to_num(self.battle.gen) >= 5)) and (not (self.isActive))):
		return true
	if ((JS.truthy(JS.getp(JS.getp(self.getAbility(), "flags"), "notransform"))) and (self.transformed)):
		return true
	if JS.truthy(JS.getp(JS.getp(self.getAbility(), "flags"), "cantsuppress")):
		return false
	if JS.truthy(JS.getp(self.volatiles, "gastroacid")):
		return true
	if ((self.hasItem("Ability Shield")) or (JS.seq(self.ability, ("neutralizinggas")))):
		return false
	var _it1 = self.battle.getAllActive()
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		if ((((((((JS.seq(pokemon.ability, ("neutralizinggas"))) and (not (JS.truthy(JS.getp(pokemon.volatiles, "gastroacid")))))) and (not (pokemon.transformed)))) and (not (JS.truthy(JS.getp(pokemon.abilityState, "ending")))))) and (not (JS.truthy(JS.getp(self.volatiles, "commanding"))))):
			return true
	return false

func ignoringItem(isFling = null):
	if _dyn.has("ignoringItem"):
		return JS.call_fn(_dyn["ignoringItem"], self, [isFling])
	if isFling == null:
		isFling = false
	if JS.getp(self.getItem(), "isPrimalOrb"):
		return false
	if (((JS.to_num(self.battle.gen) >= 5)) and (not (self.isActive))):
		return true
	if ((JS.truthy(JS.getp(self.volatiles, "embargo"))) or (JS.truthy(JS.getp(self.battle.field.pseudoWeather, "magicroom")))):
		return true
	if isFling:
		return (((JS.to_num(self.battle.gen) >= 5)) and (self.hasAbility("klutz")))
	return ((not (JS.getp(self.getItem(), "ignoreKlutz"))) and (self.hasAbility("klutz")))

func deductPP(move = null, amount = null, target = null):
	if _dyn.has("deductPP"):
		return JS.call_fn(_dyn["deductPP"], self, [move, amount, target])
	move = self.battle.dex.moves.get_(move)
	var ppData = self.getMoveData(move)
	if not (JS.truthy(ppData)):
		return 0
	JS.setp(ppData, "used", true)
	if not (JS.truthy(JS.getp(ppData, "pp"))):
		return 0
	if not (JS.truthy(amount)):
		amount = 1
	JS.setp(ppData, "pp", JS.getp(ppData, "pp") - amount)
	if (JS.to_num(JS.getp(ppData, "pp")) < 0):
		amount = amount + JS.getp(ppData, "pp")
		JS.setp(ppData, "pp", 0)
	return amount

func moveUsed(move = null, targetLoc = null):
	if _dyn.has("moveUsed"):
		return JS.call_fn(_dyn["moveUsed"], self, [move, targetLoc])
	if ((JS.seq(self.battle.gen, 2)) and (JS.includes(["metronome", "mimic", "mirrormove", "sketch", "sleeptalk", "transform"], JS.getp(move, "id")))):
		self.lastMove = JS.NULL
		self.lastMoveEncore = JS.NULL
	else:
		self.lastMove = move
		if JS.seq(self.battle.gen, 2):
			self.lastMoveEncore = move
	self.lastMoveTargetLoc = targetLoc
	self.moveThisTurn = JS.getp(move, "id")

func gotAttacked(move = null, damage = null, source = null):
	if _dyn.has("gotAttacked"):
		return JS.call_fn(_dyn["gotAttacked"], self, [move, damage, source])
	var damageNumber = (damage if (JS.type_of(damage) == "number") else 0)
	move = self.battle.dex.moves.get_(move)
	self.attackedBy.append({"source": source, "damage": damageNumber, "move": JS.getp(move, "id"), "thisTurn": true, "slot": source.getSlot(), "damageValue": damage})

func getLastAttackedBy():
	if _dyn.has("getLastAttackedBy"):
		return JS.call_fn(_dyn["getLastAttackedBy"], self, [])
	if JS.seq(self.attackedBy.size(), 0):
		return null
	return JS.getp(self.attackedBy, (self.attackedBy.size() - 1))

func getLastDamagedBy(filterOutSameSide = null):
	if _dyn.has("getLastDamagedBy"):
		return JS.call_fn(_dyn["getLastDamagedBy"], self, [filterOutSameSide])
	var _f1 = func(attacker = null):
		return ((((JS.type_of(JS.getp(attacker, "damageValue")) == "number")) and ((((filterOutSameSide == null)) or (not (self.isAlly(JS.getp(attacker, "source"))))))))
	var damagedBy = JS.filter(self.attackedBy, _f1)
	if JS.seq(damagedBy.size(), 0):
		return null
	return JS.getp(damagedBy, (damagedBy.size() - 1))

func getLockedMove():
	if _dyn.has("getLockedMove"):
		return JS.call_fn(_dyn["getLockedMove"], self, [])
	var lockedMove = self.battle.priorityEvent("LockMove", self)
	return (JS.NULL if JS.seq(lockedMove, true) else lockedMove)

func getSemiLockedMove(restrictData = null):
	if _dyn.has("getSemiLockedMove"):
		return JS.call_fn(_dyn["getSemiLockedMove"], self, [restrictData])
	if ((restrictData) and (self.maybeLocked)):
		return JS.NULL
	var lockedMove = self.battle.priorityEvent("SemiLockMove", self)
	return (JS.NULL if JS.seq(lockedMove, true) else lockedMove)

func getMoves(lockedMove = null, restrictData = null):
	if _dyn.has("getMoves"):
		return JS.call_fn(_dyn["getMoves"], self, [lockedMove, restrictData])
	if JS.truthy(lockedMove):
		lockedMove = JS.invoke(PSDexMod.toID, [lockedMove])
		if JS.seq(lockedMove, "recharge"):
			return [{"move": "Recharge", "id": "recharge"}]
		var _it1 = self.moveSlots
		var _i2 = 0
		while _i2 < _it1.size():
			var moveSlot = _it1[_i2]
			_i2 += 1
			if (not JS.seq(JS.getp(moveSlot, "id"), lockedMove)):
				continue
			return [{"move": JS.getp(moveSlot, "move"), "id": JS.getp(moveSlot, "id")}]
		return [{"move": JS.getp(self.battle.dex.moves.get_(lockedMove), "name"), "id": lockedMove}]
	var moves = []
	var hasValidMove = false
	var _it3 = self.moveSlots
	var _i4 = 0
	while _i4 < _it3.size():
		var moveSlot_2 = _it3[_i4]
		_i4 += 1
		var moveName = JS.getp(moveSlot_2, "move")
		if JS.seq(JS.getp(moveSlot_2, "id"), "hiddenpower"):
			moveName = ("Hidden Power " + self.hpType)
			if (JS.to_num(self.battle.gen) < 6):
				moveName = moveName + (" " + JS.string(self.hpPower))
		elif ((JS.seq(JS.getp(moveSlot_2, "id"), "return")) or (JS.seq(JS.getp(moveSlot_2, "id"), "frustration"))):
			var basePowerCallback = JS.getp(self.battle.dex.moves.get_(JS.getp(moveSlot_2, "id")), "basePowerCallback")
			moveName = moveName + (" " + JS.string(JS.invoke(basePowerCallback, [self])))
		var target = JS.getp(moveSlot_2, "target")
		var _sw5 = JS.getp(moveSlot_2, "id")
		if JS.seq(_sw5, "curse"):
			if not (self.hasType("Ghost")):
				target = "self"
		elif JS.seq(_sw5, "pollenpuff"):
			if JS.truthy(JS.getp(self.volatiles, "healblock")):
				target = "adjacentFoe"
		elif JS.seq(_sw5, "terastarstorm"):
			if (JS.getp(self.species, "name") == "Terapagos-Stellar"):
				target = "allAdjacentFoes"
		var disabled = JS.getp(moveSlot_2, "disabled")
		if JS.truthy(JS.getp(self.volatiles, "dynamax")):
			var canCauseStruggle = ["Encore", "Disable", "Taunt", "Assault Vest", "Belch", "Stuff Cheeks"]
			disabled = ((self.maxMoveDisabled(JS.getp(moveSlot_2, "id"))) or (((disabled) and (JS.includes(canCauseStruggle, JS.getp(moveSlot_2, "disabledSource"))))))
		elif (JS.to_num(JS.getp(moveSlot_2, "pp")) <= 0):
			disabled = true
		if JS.seq(disabled, "hidden"):
			disabled = (not restrictData)
		if not (disabled):
			hasValidMove = true
		moves.append({"move": moveName, "id": JS.getp(moveSlot_2, "id"), "pp": JS.getp(moveSlot_2, "pp"), "maxpp": JS.getp(moveSlot_2, "maxpp"), "target": target, "disabled": disabled})
	return (moves if hasValidMove else [])

func maxMoveDisabled(baseMove = null):
	if _dyn.has("maxMoveDisabled"):
		return JS.call_fn(_dyn["maxMoveDisabled"], self, [baseMove])
	baseMove = self.battle.dex.moves.get_(baseMove)
	var _t1 = self.getMoveData(JS.getp(baseMove, "id"))
	if not (JS.truthy((null if JS.nullish(_t1) else JS.getp(_t1, "pp")))):
		return true
	return (not not ((((JS.getp(baseMove, "category") == "Status")) and (((self.hasItem("assaultvest")) or (JS.truthy(JS.getp(self.volatiles, "taunt"))))))))

func getDynamaxRequest(skipChecks = null):
	if _dyn.has("getDynamaxRequest"):
		return JS.call_fn(_dyn["getDynamaxRequest"], self, [skipChecks])
	if not (skipChecks):
		if not (self.side.canDynamaxNow()):
			return null
		if ((((((((JS.getp(self.species, "isMega")) or (JS.getp(self.species, "isPrimal")))) or ((JS.getp(self.species, "forme") == "Ultra")))) or (JS.getp(self.getItem(), "zMove")))) or (self.canMegaEvo)):
			return null
		if ((JS.getp(self.species, "cannotDynamax")) or ((null if JS.nullish(self.illusion) else JS.getp(self.illusion.species, "cannotDynamax")))):
			return null
	var result = {"maxMoves": []}
	var atLeastOne = false
	var _it1 = self.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		var move = self.battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		var maxMove = self.battle.actions.getMaxMove(move, self)
		if JS.truthy(maxMove):
			if self.maxMoveDisabled(move):
				JS.getp(result, "maxMoves").append({"move": JS.getp(maxMove, "id"), "target": JS.getp(maxMove, "target"), "disabled": true})
			else:
				JS.getp(result, "maxMoves").append({"move": JS.getp(maxMove, "id"), "target": JS.getp(maxMove, "target")})
				atLeastOne = true
	if not (atLeastOne):
		return null
	if ((self.canGigantamax) and (self.gigantamax)):
		JS.setp(result, "gigantamax", self.canGigantamax)
	return result

func getMoveRequestData():
	if _dyn.has("getMoveRequestData"):
		return JS.call_fn(_dyn["getMoveRequestData"], self, [])
	var lockedMove = self.getLockedMove()
	var hardLocked = (not not (JS.truthy(lockedMove)))
	if JS.truthy(lockedMove):
		self.trapped = true
	else:
		lockedMove = (JS.NULL if self.maybeLocked else self.getSemiLockedMove(true))
	var isLastActive = self.isLastActive()
	var canSwitchIn = (self.battle.canSwitch(self.side) > 0)
	var moves = self.getMoves(lockedMove, isLastActive)
	if ((((JS.seq(self.battle.gen, 1)) and (not (JS.truthy(lockedMove))))) and (((JS.includes(["frz", "slp"], self.status)) or (((JS.truthy(JS.getp(self.volatiles, "partiallytrapped"))) and (not (self.maybeLocked))))))):
		moves = [{"move": "Fight", "id": "fight"}]
		lockedMove = "fight"
	elif not (JS.truthy(moves.size())):
		moves = [{"move": "Struggle", "id": "struggle", "target": "randomNormal", "disabled": false}]
		lockedMove = "struggle"
	var data = {"moves": moves}
	if ((hardLocked) or (not (isLastActive))):
		self.maybeDisabled = false
		self.maybeLocked = false
		self.maybeTrapped = false
		if ((hardLocked) or (canSwitchIn)):
			if self.trapped:
				JS.setp(data, "trapped", true)
	else:
		self.maybeLocked = (self.maybeLocked if (self.maybeLocked) else self.maybeDisabled)
		if self.maybeDisabled:
			JS.setp(data, "maybeDisabled", self.maybeDisabled)
		if self.maybeLocked:
			JS.setp(data, "maybeLocked", self.maybeLocked)
		if canSwitchIn:
			if JS.seq(self.trapped, true):
				JS.setp(data, "trapped", true)
			elif self.maybeTrapped:
				JS.setp(data, "maybeTrapped", true)
	if not (JS.truthy(lockedMove)):
		if self.canMegaEvo:
			JS.setp(data, "canMegaEvo", true)
		if self.canMegaEvoX:
			JS.setp(data, "canMegaEvoX", true)
		if self.canMegaEvoY:
			JS.setp(data, "canMegaEvoY", true)
		if self.canUltraBurst:
			JS.setp(data, "canUltraBurst", true)
		var canZMove = self.battle.actions.canZMove(self)
		if JS.truthy(canZMove):
			JS.setp(data, "canZMove", canZMove)
		if JS.truthy(self.getDynamaxRequest()):
			JS.setp(data, "canDynamax", true)
		if ((JS.getp(data, "canDynamax")) or (JS.truthy(JS.getp(self.volatiles, "dynamax")))):
			JS.setp(data, "maxMoves", self.getDynamaxRequest(true))
		if self.canTerastallize:
			JS.setp(data, "canTerastallize", self.canTerastallize)
	return data

func getSwitchRequestData(forAlly = null):
	if _dyn.has("getSwitchRequestData"):
		return JS.call_fn(_dyn["getSwitchRequestData"], self, [forAlly])
	var _t2 = JS.getp(JS.call_fn(self.getHealth, self, []), "secret")
	var _t3 = (JS.to_num(self.position) < self.side.active.size())
	var _t4 = {"atk": JS.getp(self.baseStoredStats, "atk"), "def": JS.getp(self.baseStoredStats, "def"), "spa": JS.getp(self.baseStoredStats, "spa"), "spd": JS.getp(self.baseStoredStats, "spd"), "spe": JS.getp(self.baseStoredStats, "spe")}
	var _f1 = func(move = null):
		if (move == "hiddenpower"):
			return (move + JS.string(JS.invoke(PSDexMod.toID, [self.hpType])) + JS.string(("" if (JS.to_num(self.battle.gen) < 6) else self.hpPower)))
		if (((move == "frustration")) or ((move == "return"))):
			var basePowerCallback = JS.getp(self.battle.dex.moves.get_(move), "basePowerCallback")
			return (move + JS.string(JS.invoke(basePowerCallback, [self])))
		return move
	var entry = {"ident": self.fullname, "details": self.details, "condition": _t2, "active": _t3, "stats": _t4, "moves": JS.map(JS.getp(self, ("baseMoves" if forAlly else "moves")), _f1), "baseAbility": self.baseAbility, "item": self.item, "pokeball": self.pokeball}
	if (JS.to_num(self.battle.gen) > 6):
		JS.setp(entry, "ability", self.ability)
	if (JS.to_num(self.battle.gen) >= 9):
		JS.setp(entry, "commanding", ((not (not (JS.truthy(JS.getp(self.volatiles, "commanding"))))) and (not (self.fainted))))
		JS.setp(entry, "reviving", ((self.isActive) and (not (not (JS.truthy(JS.getp(JS.getp(self.side.slotConditions, self.position), "revivalblessing")))))))
	if ((JS.seq(self.battle.gen, 9)) and (not (self.battle.dex.currentMod.begins_with("champions")))):
		JS.setp(entry, "teraType", self.teraType)
		JS.setp(entry, "terastallized", (self.terastallized if (self.terastallized) else ""))
	return entry

func isLastActive():
	if _dyn.has("isLastActive"):
		return JS.call_fn(_dyn["isLastActive"], self, [])
	if not (self.isActive):
		return false
	var allyActive = self.side.active
	var i = (self.position + 1)
	while (i < allyActive.size()):
		if ((JS.getp(allyActive, i)) and (not (JS.getp(allyActive, i).fainted))):
			return false
		i = i + 1
	return true

func positiveBoosts():
	if _dyn.has("positiveBoosts"):
		return JS.call_fn(_dyn["positiveBoosts"], self, [])
	var boosts = 0
	var boost = null
	for _k1 in JS.keys(self.boosts):
		boost = _k1
		if (JS.to_num(JS.getp(self.boosts, boost)) > 0):
			boosts = boosts + JS.getp(self.boosts, boost)
	return boosts

func getCappedBoost(boosts = null):
	if _dyn.has("getCappedBoost"):
		return JS.call_fn(_dyn["getCappedBoost"], self, [boosts])
	var cappedBoost = {}
	var boostName = null
	for _k1 in JS.keys(boosts):
		boostName = _k1
		var boost = JS.getp(boosts, boostName)
		if not (JS.truthy(boost)):
			continue
		JS.setp(cappedBoost, boostName, (JS.call_fn(self.battle.clampIntRange, self.battle, [JS.add(JS.getp(self.boosts, boostName), boost), -6, 6]) - JS.to_num(JS.getp(self.boosts, boostName))))
	return cappedBoost

func boostBy(boosts = null):
	if _dyn.has("boostBy"):
		return JS.call_fn(_dyn["boostBy"], self, [boosts])
	boosts = self.getCappedBoost(boosts)
	var delta = 0
	var boostName = null
	for _k1 in JS.keys(boosts):
		boostName = _k1
		delta = JS.getp(boosts, boostName)
		JS.setp(self.boosts, boostName, JS.getp(self.boosts, boostName) + delta)
	return delta

func clearBoosts():
	if _dyn.has("clearBoosts"):
		return JS.call_fn(_dyn["clearBoosts"], self, [])
	var boostName = null
	for _k1 in JS.keys(self.boosts):
		boostName = _k1
		JS.setp(self.boosts, boostName, 0)

func setBoost(boosts = null):
	if _dyn.has("setBoost"):
		return JS.call_fn(_dyn["setBoost"], self, [boosts])
	var boostName = null
	for _k1 in JS.keys(boosts):
		boostName = _k1
		JS.setp(self.boosts, boostName, JS.getp(boosts, boostName))

func copyVolatileFrom(pokemon = null, switchCause = null):
	if _dyn.has("copyVolatileFrom"):
		return JS.call_fn(_dyn["copyVolatileFrom"], self, [pokemon, switchCause])
	self.clearVolatile()
	if (not JS.seq(switchCause, "shedtail")):
		self.boosts = pokemon.boosts
	for _k1 in JS.keys(pokemon.volatiles):
		var i = _k1
		if ((JS.seq(switchCause, "shedtail")) and ((not (i == "substitute")))):
			continue
		if JS.getp(self.battle.dex.conditions.getByID(i), "noCopy"):
			continue
		JS.setp(self.volatiles, i, self.battle.initEffectState(JS.merge([JS.getp(pokemon.volatiles, i), {"target": self}])))
		if JS.truthy(JS.getp(JS.getp(self.volatiles, i), "linkedPokemon")):
			JS.del(JS.getp(pokemon.volatiles, i), "linkedPokemon")
			JS.del(JS.getp(pokemon.volatiles, i), "linkedStatus")
			var _it2 = JS.iter(JS.getp(JS.getp(self.volatiles, i), "linkedPokemon"))
			var _i3 = 0
			while _i3 < _it2.size():
				var linkedPoke = _it2[_i3]
				_i3 += 1
				var linkedPokeLinks = JS.getp(JS.getp(JS.getp(linkedPoke, "volatiles"), JS.getp(JS.getp(self.volatiles, i), "linkedStatus")), "linkedPokemon")
				JS.setp(linkedPokeLinks, JS.call_method(linkedPokeLinks, "indexOf", [pokemon]), self)
	pokemon.clearVolatile()
	for _k4 in JS.keys(self.volatiles):
		var i_2 = _k4
		var volatile = self.getVolatile(i_2)
		self.battle.singleEvent("Copy", volatile, JS.getp(self.volatiles, i_2), self)

func transformInto(pokemon = null, effect = null):
	if _dyn.has("transformInto"):
		return JS.call_fn(_dyn["transformInto"], self, [pokemon, effect])
	var species = pokemon.species
	if ((((((((((((((((pokemon.fainted) or (self.illusion))) or (pokemon.illusion))) or (((JS.truthy(JS.getp(pokemon.volatiles, "substitute"))) and ((JS.to_num(self.battle.gen) >= 5)))))) or (((pokemon.transformed) and ((JS.to_num(self.battle.gen) >= 2)))))) or (((self.transformed) and ((JS.to_num(self.battle.gen) >= 5)))))) or ((JS.getp(species, "name") == "Eternatus-Eternamax")))) or (((JS.includes(["Ogerpon", "Terapagos"], JS.getp(species, "baseSpecies"))) and (((self.terastallized) or (pokemon.terastallized))))))) or (JS.seq(self.terastallized, "Stellar"))):
		return false
	if (((self.battle.dex.currentMod == "gen1stadium")) and ((((JS.getp(species, "name") == "Ditto")) or ((((JS.getp(self.species, "name") == "Ditto")) and (JS.includes(pokemon.moves, "transform"))))))):
		return false
	if not (JS.truthy(self.setSpecies(species, effect, true))):
		return false
	self.transformed = true
	self.weighthg = pokemon.weighthg
	var types = pokemon.getTypes(true, true)
	self.setType((JS.getp(JS.getp(pokemon.volatiles, "roost"), "typeWas") if JS.truthy(JS.getp(pokemon.volatiles, "roost")) else types), true)
	self.addedType = pokemon.addedType
	self.knownType = ((self.isAlly(pokemon)) and (pokemon.knownType))
	self.apparentType = pokemon.apparentType
	var statName = null
	for _k1 in JS.keys(self.storedStats):
		statName = _k1
		JS.setp(self.storedStats, statName, JS.getp(pokemon.storedStats, statName))
		if JS.truthy(self.modifiedStats):
			JS.setp(self.modifiedStats, statName, JS.getp(pokemon.modifiedStats, statName))
	self.moveSlots = []
	self.hpType = ((self.hpType if (JS.to_num(self.battle.gen) >= 5) else pokemon.hpType))
	self.hpPower = ((self.hpPower if (JS.to_num(self.battle.gen) >= 5) else pokemon.hpPower))
	self.timesAttacked = pokemon.timesAttacked
	var _it2 = JS.iter(JS.entries_of(pokemon.moveSlots))
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var i = JS.getp(_t4, 0)
		var moveSlot = JS.getp(_t4, 1)
		_i3 += 1
		var moveName = JS.getp(moveSlot, "move")
		if JS.seq(JS.getp(moveSlot, "id"), "hiddenpower"):
			moveName = ("Hidden Power " + self.hpType)
		var move = self.battle.dex.moves.get_(JS.getp(moveSlot, "id"))
		var pp = JS.min_(5, JS.getp(move, "pp"))
		self.moveSlots.append({"move": moveName, "id": JS.getp(moveSlot, "id"), "pp": pp, "maxpp": (pp if (JS.to_num(self.battle.gen) >= 5) else self.battle.calculatePP(move, (JS.getp(self.ppUps, i) if JS.truthy(JS.getp(self.ppUps, i)) else 0))), "target": JS.getp(moveSlot, "target"), "disabled": false, "used": false, "virtual": true})
	var boostName = null
	for _k5 in JS.keys(pokemon.boosts):
		boostName = _k5
		JS.setp(self.boosts, boostName, JS.getp(pokemon.boosts, boostName))
	if (JS.to_num(self.battle.gen) >= 6):
		var volatilesToCopy = ["dragoncheer", "focusenergy", "gmaxchistrike", "laserfocus"]
		var _it6 = volatilesToCopy
		var _i7 = 0
		while _i7 < _it6.size():
			var volatile = _it6[_i7]
			_i7 += 1
			self.removeVolatile(volatile)
		var _it8 = volatilesToCopy
		var _i9 = 0
		while _i9 < _it8.size():
			var volatile_2 = _it8[_i9]
			_i9 += 1
			if JS.truthy(JS.getp(pokemon.volatiles, volatile_2)):
				self.addVolatile(volatile_2)
				if (volatile_2 == "gmaxchistrike"):
					JS.setp(JS.getp(self.volatiles, volatile_2), "layers", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "layers"))
				if (volatile_2 == "dragoncheer"):
					JS.setp(JS.getp(self.volatiles, volatile_2), "hasDragonType", JS.getp(JS.getp(pokemon.volatiles, volatile_2), "hasDragonType"))
	if JS.truthy(effect):
		self.battle.add("-transform", self, pokemon, ("[from] " + JS.getp(effect, "fullname")))
	else:
		self.battle.add("-transform", self, pokemon)
	if self.terastallized:
		self.knownType = true
		self.apparentType = self.terastallized
	if (JS.to_num(self.battle.gen) > 2):
		self.setAbility(pokemon.ability, self, JS.NULL, true, true)
	if JS.seq(self.battle.gen, 1):
		self.side.lastSelectedMoveSlot = 0
	if JS.seq(self.battle.gen, 4):
		if JS.seq(JS.getp(self.species, "num"), 487):
			if (((JS.getp(self.species, "name") == "Giratina")) and (JS.seq(self.item, "griseousorb"))):
				self.formeChange("Giratina-Origin")
			elif (((JS.getp(self.species, "name") == "Giratina-Origin")) and ((not JS.seq(self.item, "griseousorb")))):
				self.formeChange("Giratina")
		if JS.seq(JS.getp(self.species, "num"), 493):
			var item = self.getItem()
			var targetForme = ((("Arceus-" + JS.getp(item, "onPlate")) if (null if JS.nullish(item) else JS.getp(item, "onPlate")) else "Arceus"))
			if (not JS.seq(JS.getp(self.species, "name"), targetForme)):
				self.formeChange(targetForme)
	if ((JS.includes(["Ogerpon", "Terapagos"], JS.getp(self.species, "baseSpecies"))) and (self.canTerastallize)):
		self.canTerastallize = false
	return true

func setSpecies(rawSpecies = null, source = null, isTransform = null):
	if _dyn.has("setSpecies"):
		return JS.call_fn(_dyn["setSpecies"], self, [rawSpecies, source, isTransform])
	if source == null:
		source = self.battle.effect
	if isTransform == null:
		isTransform = false
	var species = self.battle.runEvent("ModifySpecies", self, JS.NULL, source, rawSpecies)
	if not (JS.truthy(species)):
		return JS.NULL
	self.species = species
	self.setType(JS.getp(species, "types"), true)
	self.apparentType = JS.join(JS.getp(rawSpecies, "types"), "/")
	self.addedType = (JS.getp(species, "addedType") if JS.truthy(JS.getp(species, "addedType")) else "")
	self.knownType = true
	self.weighthg = JS.getp(species, "weighthg")
	var stats = self.battle.spreadModify(JS.getp(self.species, "baseStats"), self.set_)
	if JS.truthy(JS.getp(self.species, "maxHP")):
		JS.setp(stats, "hp", JS.getp(self.species, "maxHP"))
	if not (JS.truthy(self.maxhp)):
		self.baseMaxhp = JS.getp(stats, "hp")
		self.maxhp = JS.getp(stats, "hp")
		self.hp = JS.getp(stats, "hp")
	if not (isTransform):
		self.baseStoredStats = stats
	var statName = null
	for _k1 in JS.keys(self.storedStats):
		statName = _k1
		JS.setp(self.storedStats, statName, JS.getp(stats, statName))
		if JS.truthy(self.modifiedStats):
			JS.setp(self.modifiedStats, statName, JS.getp(stats, statName))
	if (JS.to_num(self.battle.gen) <= 1):
		if JS.seq(self.status, "par"):
			JS.call_fn(self.modifyStat, self, ["spe", 0.25])
		if JS.seq(self.status, "brn"):
			JS.call_fn(self.modifyStat, self, ["atk", 0.5])
	self.speed = JS.getp(self.storedStats, "spe")
	return species

func formeChange(speciesId = null, source = null, isPermanent = null, abilitySlot = null, message = null):
	if _dyn.has("formeChange"):
		return JS.call_fn(_dyn["formeChange"], self, [speciesId, source, isPermanent, abilitySlot, message])
	if source == null:
		source = self.battle.effect
	if abilitySlot == null:
		abilitySlot = "0"
	var rawSpecies = self.battle.dex.species.get_(speciesId)
	var species = self.setSpecies(rawSpecies, source)
	if not (JS.truthy(species)):
		return false
	if (JS.to_num(self.battle.gen) <= 2):
		return true
	var apparentSpecies = (JS.getp(self.illusion.species, "name") if self.illusion else JS.getp(species, "baseSpecies"))
	if isPermanent:
		self.baseSpecies = rawSpecies
		self.details = self.getUpdatedDetails()
		var details = ((self.illusion if (self.illusion) else self)).details
		if self.terastallized:
			details = details + (", tera:" + self.terastallized)
		self.battle.add("detailschange", self, details)
		self.updateMaxHp()
		if not (JS.truthy(source)):
			self.formeRegression = true
		elif (JS.getp(source, "effectType") == "Item"):
			self.canTerastallize = JS.NULL
			if JS.getp(source, "zMove"):
				self.battle.add("-burst", self, apparentSpecies, JS.getp(species, "requiredItem"))
				self.moveThisTurnResult = true
			elif JS.getp(source, "isPrimalOrb"):
				if self.illusion:
					self.ability = ""
					self.battle.add("-primal", self.illusion, JS.getp(species, "requiredItem"))
				else:
					self.battle.add("-primal", self, JS.getp(species, "requiredItem"))
			else:
				self.battle.add("-mega", self, apparentSpecies, JS.getp(species, "requiredItem"))
				self.moveThisTurnResult = true
			self.formeRegression = true
		elif (JS.getp(source, "effectType") == "Status"):
			self.battle.add("-formechange", self, JS.getp(species, "name"), message)
	else:
		if JS.seq((null if JS.nullish(source) else JS.getp(source, "effectType")), "Ability"):
			self.battle.add("-formechange", self, JS.getp(species, "name"), message, ("[from] ability: " + JS.getp(source, "name")))
		else:
			self.battle.add("-formechange", self, (JS.getp(self.illusion.species, "name") if self.illusion else JS.getp(species, "name")), message)
	if ((isPermanent) and (((not (JS.truthy(source))) or (not (JS.includes(["disguise", "iceface"], JS.getp(source, "id"))))))):
		if ((self.illusion) and (JS.truthy(source))):
			self.ability = ""
		var ability = (JS.getp(JS.getp(species, "abilities"), abilitySlot) if JS.truthy(JS.getp(JS.getp(species, "abilities"), abilitySlot)) else JS.getp(JS.getp(species, "abilities"), "0"))
		if ((JS.truthy(source)) or (not (JS.truthy(JS.getp(JS.getp(self.getAbility(), "flags"), "cantsuppress"))))):
			self.setAbility(ability, JS.NULL, JS.NULL, true)
		self.baseAbility = JS.invoke(PSDexMod.toID, [ability])
	if self.terastallized:
		self.knownType = true
		self.apparentType = self.terastallized
	return true

func updateMaxHp():
	if _dyn.has("updateMaxHp"):
		return JS.call_fn(_dyn["updateMaxHp"], self, [])
	var newBaseMaxHp = self.battle.statModify(JS.getp(self.species, "baseStats"), self.set_, "hp")
	if JS.seq(newBaseMaxHp, self.baseMaxhp):
		return null
	self.baseMaxhp = newBaseMaxHp
	var newMaxHP = (((2 * self.baseMaxhp)) if JS.truthy(JS.getp(self.volatiles, "dynamax")) else self.baseMaxhp)
	self.hp = (0 if (JS.to_num(self.hp) <= 0) else JS.max_(1, (newMaxHP - ((self.maxhp - self.hp)))))
	self.maxhp = newMaxHP
	if JS.truthy(self.hp):
		self.battle.add("-heal", self, self.getHealth, "[silent]")

func clearVolatile(includeSwitchFlags = null):
	if _dyn.has("clearVolatile"):
		return JS.call_fn(_dyn["clearVolatile"], self, [includeSwitchFlags])
	if includeSwitchFlags == null:
		includeSwitchFlags = true
	self.boosts = {"atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0, "accuracy": 0, "evasion": 0}
	self.moveSlots = JS.arr_slice(self.baseMoveSlots)
	self.transformed = false
	self.ability = self.baseAbility
	self.hpType = self.baseHpType
	self.hpPower = self.baseHpPower
	if JS.seq(self.canTerastallize, false):
		self.canTerastallize = self.teraType
	for _k1 in JS.keys(self.volatiles):
		var i = _k1
		if JS.truthy(JS.getp(JS.getp(self.volatiles, i), "linkedStatus")):
			self.removeLinkedVolatiles(JS.getp(JS.getp(self.volatiles, i), "linkedStatus"), JS.getp(JS.getp(self.volatiles, i), "linkedPokemon"))
	if (((JS.getp(self.species, "name") == "Eternatus-Eternamax")) and (JS.truthy(JS.getp(self.volatiles, "dynamax")))):
		self.volatiles = {"dynamax": JS.getp(self.volatiles, "dynamax")}
	else:
		self.volatiles = {}
	if includeSwitchFlags:
		self.switchFlag = false
		self.forceSwitchFlag = false
	self.lastMove = JS.NULL
	self.lastMoveEncore = JS.NULL
	self.lastMoveUsed = JS.NULL
	self.moveThisTurn = ""
	self.moveLastTurnResult = null
	self.moveThisTurnResult = null
	self.lastDamage = 0
	self.attackedBy = []
	self.hurtThisTurn = JS.NULL
	self.newlySwitched = true
	self.beingCalledBack = false
	self.volatileStaleness = null
	JS.del(self.abilityState, "started")
	JS.del(self.itemState, "started")
	self.setSpecies(self.baseSpecies)

func hasType(type = null):
	if _dyn.has("hasType"):
		return JS.call_fn(_dyn["hasType"], self, [type])
	var thisTypes = self.getTypes()
	if (JS.type_of(type) == "string"):
		return JS.includes(thisTypes, type)
	var _it1 = type
	var _i2 = 0
	while _i2 < _it1.size():
		var typeName = _it1[_i2]
		_i2 += 1
		if JS.includes(thisTypes, typeName):
			return true
	return false

func faint(source = null, effect = null):
	if _dyn.has("faint"):
		return JS.call_fn(_dyn["faint"], self, [source, effect])
	if source == null:
		source = JS.NULL
	if effect == null:
		effect = JS.NULL
	if ((self.fainted) or (self.faintQueued)):
		return 0
	var d = self.hp
	self.hp = 0
	self.switchFlag = false
	self.faintQueued = true
	self.battle.faintQueue.append({"target": self, "source": source, "effect": effect})
	return d

func damage(d = null, source = null, effect = null):
	if _dyn.has("damage"):
		return JS.call_fn(_dyn["damage"], self, [d, source, effect])
	if source == null:
		source = JS.NULL
	if effect == null:
		effect = JS.NULL
	if ((((not (JS.truthy(self.hp))) or (JS.is_nan_(d)))) or ((d <= 0))):
		return 0
	if (((d < 1)) and ((d > 0))):
		d = 1
	d = JS.call_fn(self.battle.trunc, self.battle, [d])
	self.hp = self.hp - d
	if (JS.to_num(self.hp) <= 0):
		d = d + self.hp
		self.faint(source, effect)
	return d

func tryTrap(isHidden = null):
	if _dyn.has("tryTrap"):
		return JS.call_fn(_dyn["tryTrap"], self, [isHidden])
	if isHidden == null:
		isHidden = false
	if not (self.runStatusImmunity("trapped")):
		return false
	if ((self.trapped) and (isHidden)):
		return true
	self.trapped = ("hidden" if isHidden else true)
	return true

func hasMove(moveid = null):
	if _dyn.has("hasMove"):
		return JS.call_fn(_dyn["hasMove"], self, [moveid])
	moveid = JS.invoke(PSDexMod.toID, [moveid])
	if (JS.substr(moveid, 0, 11) == "hiddenpower"):
		moveid = "hiddenpower"
	var _it1 = self.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if JS.seq(moveid, JS.getp(moveSlot, "id")):
			return moveid
	return false

func disableMove(moveid = null, isHidden = null, sourceEffect = null):
	if _dyn.has("disableMove"):
		return JS.call_fn(_dyn["disableMove"], self, [moveid, isHidden, sourceEffect])
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(self.battle.event))):
		sourceEffect = self.battle.effect
	moveid = JS.invoke(PSDexMod.toID, [moveid])
	var _it1 = self.moveSlots
	var _i2 = 0
	while _i2 < _it1.size():
		var moveSlot = _it1[_i2]
		_i2 += 1
		if ((JS.seq(JS.getp(moveSlot, "id"), moveid)) and ((not JS.seq(JS.getp(moveSlot, "disabled"), true)))):
			JS.setp(moveSlot, "disabled", ("hidden" if isHidden else true))
			JS.setp(moveSlot, "disabledSource", ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "name")) if ((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "name"))) else JS.getp(moveSlot, "move")))

func heal(d = null, source = null, effect = null):
	if _dyn.has("heal"):
		return JS.call_fn(_dyn["heal"], self, [d, source, effect])
	if source == null:
		source = JS.NULL
	if effect == null:
		effect = JS.NULL
	if not (JS.truthy(self.hp)):
		return false
	d = JS.call_fn(self.battle.trunc, self.battle, [d])
	if JS.is_nan_(d):
		return false
	if (d <= 0):
		return false
	if (JS.to_num(self.hp) >= JS.to_num(self.maxhp)):
		return false
	self.hp = self.hp + d
	if (JS.to_num(self.hp) > JS.to_num(self.maxhp)):
		d = d - (self.hp - self.maxhp)
		self.hp = self.maxhp
	return d

func sethp(d = null):
	if _dyn.has("sethp"):
		return JS.call_fn(_dyn["sethp"], self, [d])
	if not (JS.truthy(self.hp)):
		return 0
	d = JS.call_fn(self.battle.trunc, self.battle, [d])
	if JS.is_nan_(d):
		return null
	if (d < 1):
		d = 1
	d = d - self.hp
	self.hp = self.hp + d
	if (JS.to_num(self.hp) > JS.to_num(self.maxhp)):
		d = d - (self.hp - self.maxhp)
		self.hp = self.maxhp
	return d

func trySetStatus(status = null, source = null, sourceEffect = null):
	if _dyn.has("trySetStatus"):
		return JS.call_fn(_dyn["trySetStatus"], self, [status, source, sourceEffect])
	if source == null:
		source = JS.NULL
	if sourceEffect == null:
		sourceEffect = JS.NULL
	return self.setStatus((self.status if JS.truthy(self.status) else status), source, sourceEffect)

func cureStatus(silent = null):
	if _dyn.has("cureStatus"):
		return JS.call_fn(_dyn["cureStatus"], self, [silent])
	if silent == null:
		silent = false
	if ((not (JS.truthy(self.hp))) or (not (JS.truthy(self.status)))):
		return false
	self.battle.add("-curestatus", self, self.status, ("[silent]" if silent else "[msg]"))
	if ((JS.seq(self.status, "slp")) and (self.removeVolatile("nightmare"))):
		self.battle.add("-end", self, "Nightmare", "[silent]")
	self.setStatus("")
	return true

func setStatus(status = null, source = null, sourceEffect = null, ignoreImmunities = null):
	if _dyn.has("setStatus"):
		return JS.call_fn(_dyn["setStatus"], self, [status, source, sourceEffect, ignoreImmunities])
	if source == null:
		source = JS.NULL
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if ignoreImmunities == null:
		ignoreImmunities = false
	if not (JS.truthy(self.hp)):
		return false
	if ((not (self.isActive)) and (status)):
		return false
	status = self.battle.dex.conditions.get_(status)
	if JS.truthy(self.battle.event):
		if not (source):
			source = JS.getp(self.battle.event, "source")
		if not (JS.truthy(sourceEffect)):
			sourceEffect = self.battle.effect
	if not (source):
		source = self
	if JS.seq(self.status, JS.getp(status, "id")):
		if JS.seq((null if JS.nullish((sourceEffect)) else JS.getp((sourceEffect), "status")), self.status):
			self.battle.add("-fail", self, self.status)
		elif (null if JS.nullish((sourceEffect)) else JS.getp((sourceEffect), "status")):
			self.battle.add("-fail", source)
			self.battle.attrLastMove("[still]")
		return false
	if ((((not (ignoreImmunities)) and (JS.truthy(JS.getp(status, "id"))))) and (not ((((null if JS.nullish(source) else source.hasAbility("corrosion"))) and (JS.includes(["tox", "psn"], JS.getp(status, "id"))))))):
		if not (self.runStatusImmunity(("psn" if JS.seq(JS.getp(status, "id"), "tox") else JS.getp(status, "id")))):
			self.battle.debug("immune to status")
			if (null if JS.nullish((sourceEffect)) else JS.getp((sourceEffect), "status")):
				self.battle.add("-immune", self)
			return false
	var prevStatus = self.status
	var prevStatusState = self.statusState
	if JS.truthy(JS.getp(status, "id")):
		var result = self.battle.runEvent("SetStatus", self, source, sourceEffect, status)
		if not (result):
			self.battle.debug((("set status [" + JS.string(JS.getp(status, "id"))) + "] interrupted"))
			return result
	self.status = JS.getp(status, "id")
	self.statusState = self.battle.initEffectState({"id": JS.getp(status, "id"), "target": self})
	if source:
		JS.setp(self.statusState, "source", source)
	if JS.truthy(JS.getp(status, "duration")):
		JS.setp(self.statusState, "duration", JS.getp(status, "duration"))
	if JS.truthy(JS.getp(status, "durationCallback")):
		JS.setp(self.statusState, "duration", JS.call_fn(JS.getp(status, "durationCallback"), self.battle, [self, source, sourceEffect]))
	if ((JS.truthy(JS.getp(status, "id"))) and (not (JS.truthy(self.battle.singleEvent("Start", status, self.statusState, self, source, sourceEffect))))):
		self.battle.debug((("status start [" + JS.string(JS.getp(status, "id"))) + "] interrupted"))
		self.status = prevStatus
		self.statusState = prevStatusState
		return false
	if ((JS.truthy(JS.getp(status, "id"))) and (not (JS.truthy(self.battle.runEvent("AfterSetStatus", self, source, sourceEffect, status))))):
		return false
	return true

func clearStatus():
	if _dyn.has("clearStatus"):
		return JS.call_fn(_dyn["clearStatus"], self, [])
	if ((not (JS.truthy(self.hp))) or (not (JS.truthy(self.status)))):
		return false
	if ((JS.seq(self.status, "slp")) and (self.removeVolatile("nightmare"))):
		self.battle.add("-end", self, "Nightmare", "[silent]")
	self.setStatus("")
	return true

func getStatus():
	if _dyn.has("getStatus"):
		return JS.call_fn(_dyn["getStatus"], self, [])
	return self.battle.dex.conditions.getByID(self.status)

func eatItem(force = null, source = null, sourceEffect = null):
	if _dyn.has("eatItem"):
		return JS.call_fn(_dyn["eatItem"], self, [force, source, sourceEffect])
	if not (JS.truthy(self.item)):
		return false
	if ((((((not (JS.truthy(self.hp))) and ((not JS.seq(self.item, "jabocaberry"))))) and ((not JS.seq(self.item, "rowapberry"))))) or (not (self.isActive))):
		return false
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(self.battle.effect))):
		sourceEffect = self.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(self.battle.event) else JS.getp(self.battle.event, "target"))))):
		source = JS.getp(self.battle.event, "target")
	var item = self.getItem()
	if ((((JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")), "Item")) and ((not JS.seq(self.item, JS.getp(sourceEffect, "id")))))) and (JS.seq(source, self))):
		return false
	if ((JS.truthy(self.battle.runEvent("UseItem", self, JS.NULL, JS.NULL, item))) and (((force) or (JS.truthy(self.battle.runEvent("TryEatItem", self, JS.NULL, JS.NULL, item)))))):
		self.battle.add("-enditem", self, item, "[eat]")
		self.battle.singleEvent("Eat", item, self.itemState, self, source, sourceEffect)
		self.battle.runEvent("EatItem", self, source, sourceEffect, item)
		if PSPokemonMod.RESTORATIVE_BERRIES.has(JS.getp(item, "id")):
			var _sw1 = self.pendingStaleness
			if JS.seq(_sw1, "internal"):
				if (not JS.seq(self.staleness, "external")):
					self.staleness = "internal"
			elif JS.seq(_sw1, "external"):
				self.staleness = "external"
			self.pendingStaleness = null
		self.lastItem = self.item
		self.item = ""
		self.battle.clearEffectState(self.itemState)
		self.usedItemThisTurn = true
		self.ateBerry = true
		self.battle.runEvent("AfterUseItem", self, JS.NULL, JS.NULL, item)
		return true
	return false

func useItem(source = null, sourceEffect = null):
	if _dyn.has("useItem"):
		return JS.call_fn(_dyn["useItem"], self, [source, sourceEffect])
	if ((((not (JS.truthy(self.hp))) and (not (JS.getp(self.getItem(), "isGem"))))) or (not (self.isActive))):
		return false
	if not (JS.truthy(self.item)):
		return false
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(self.battle.effect))):
		sourceEffect = self.battle.effect
	if ((not (source)) and (JS.truthy((null if JS.nullish(self.battle.event) else JS.getp(self.battle.event, "target"))))):
		source = JS.getp(self.battle.event, "target")
	var item = self.getItem()
	if ((((JS.seq((null if JS.nullish(sourceEffect) else JS.getp(sourceEffect, "effectType")), "Item")) and ((not JS.seq(self.item, JS.getp(sourceEffect, "id")))))) and (JS.seq(source, self))):
		return false
	if JS.truthy(self.battle.runEvent("UseItem", self, JS.NULL, JS.NULL, item)):
		var _sw1 = JS.getp(item, "id")
		if JS.seq(_sw1, "redcard"):
			self.battle.add("-enditem", self, item, ("[of] " + JS.string(source)))
		else:
			if JS.getp(item, "isGem"):
				self.battle.add("-enditem", self, item, "[from] gem", ("[move] " + JS.getp(self.battle.activeMove, "name")))
			else:
				self.battle.add("-enditem", self, item)
		if JS.truthy(JS.getp(item, "boosts")):
			self.battle.boost(JS.getp(item, "boosts"), self, source, item)
		self.battle.singleEvent("Use", item, self.itemState, self, source, sourceEffect)
		self.lastItem = self.item
		self.item = ""
		self.battle.clearEffectState(self.itemState)
		self.usedItemThisTurn = true
		self.battle.runEvent("AfterUseItem", self, JS.NULL, JS.NULL, item)
		return true
	return false

func takeItem(source = null):
	if _dyn.has("takeItem"):
		return JS.call_fn(_dyn["takeItem"], self, [source])
	if not (source):
		source = self
	if ((JS.seq(self.battle.gen, 4)) and (((self.itemKnockedOff) or (source.itemKnockedOff)))):
		return false
	if not (JS.truthy(self.item)):
		return null
	var item = self.getItem()
	if JS.truthy(self.battle.runEvent("TakeItem", self, source, JS.NULL, item)):
		self.item = ""
		var oldItemState = self.itemState
		self.battle.clearEffectState(self.itemState)
		self.pendingStaleness = null
		self.battle.singleEvent("End", item, oldItemState, self)
		self.battle.runEvent("AfterTakeItem", self, JS.NULL, JS.NULL, item)
		return item
	return false

func setItem(item = null, source = null, effect = null):
	if _dyn.has("setItem"):
		return JS.call_fn(_dyn["setItem"], self, [item, source, effect])
	if ((not (JS.truthy(self.hp))) or (not (self.isActive))):
		return false
	if (JS.type_of(item) == "string"):
		item = self.battle.dex.items.get_(item)
	var effectid = (JS.getp(self.battle.effect, "id") if JS.truthy(self.battle.effect) else "")
	if PSPokemonMod.RESTORATIVE_BERRIES.has("leppaberry"):
		var inflicted = JS.includes(["trick", "switcheroo"], effectid)
		var _t1 = (source if (inflicted) else inflicted)
		var external = ((not source.isAlly(self)) if (_t1) else _t1)
		self.pendingStaleness = ("external" if external else "internal")
	else:
		self.pendingStaleness = null
	var oldItem = self.getItem()
	var oldItemState = self.itemState
	self.item = JS.getp(item, "id")
	self.itemState = self.battle.initEffectState({"id": JS.getp(item, "id"), "target": self})
	if JS.getp(oldItem, "exists"):
		self.battle.singleEvent("End", oldItem, oldItemState, self)
	if JS.truthy(JS.getp(item, "id")):
		self.battle.singleEvent("Start", item, self.itemState, self, source, effect)
	return true

func getItem():
	if _dyn.has("getItem"):
		return JS.call_fn(_dyn["getItem"], self, [])
	return self.battle.dex.items.getByID(self.item)

func hasItem(item = null):
	if _dyn.has("hasItem"):
		return JS.call_fn(_dyn["hasItem"], self, [item])
	if (item is Array):
		if not (JS.includes(JS.map(item, PSDexMod.toID), self.item)):
			return false
	else:
		if (not JS.seq(JS.invoke(PSDexMod.toID, [item]), self.item)):
			return false
	return (not self.ignoringItem())

func clearItem():
	if _dyn.has("clearItem"):
		return JS.call_fn(_dyn["clearItem"], self, [])
	return self.setItem("")

func setAbility(ability = null, source = null, sourceEffect = null, isFromFormeChange = null, isTransform = null):
	if _dyn.has("setAbility"):
		return JS.call_fn(_dyn["setAbility"], self, [ability, source, sourceEffect, isFromFormeChange, isTransform])
	if isFromFormeChange == null:
		isFromFormeChange = false
	if isTransform == null:
		isTransform = false
	if not (JS.truthy(self.hp)):
		return false
	if (JS.type_of(ability) == "string"):
		ability = self.battle.dex.abilities.get_(ability)
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(self.battle.effect))):
		sourceEffect = self.battle.effect
	var oldAbility = self.battle.dex.abilities.get_(self.ability)
	if not (isFromFormeChange):
		if ((JS.truthy(JS.getp(JS.getp(ability, "flags"), "cantsuppress"))) or (JS.truthy(JS.getp(JS.getp(self.getAbility(), "flags"), "cantsuppress")))):
			return false
	if ((not (isFromFormeChange)) and (not (isTransform))):
		var setAbilityEvent = self.battle.runEvent("SetAbility", self, source, sourceEffect, ability)
		if not (setAbilityEvent):
			return setAbilityEvent
	self.battle.singleEvent("End", oldAbility, self.abilityState, self, source)
	self.ability = JS.getp(ability, "id")
	self.abilityState = self.battle.initEffectState({"id": JS.getp(ability, "id"), "target": self})
	if ((((JS.truthy(sourceEffect)) and (not (isFromFormeChange)))) and (not (isTransform))):
		var _sw1 = JS.getp(sourceEffect, "id")
		if JS.seq(_sw1, "mummy") or JS.seq(_sw1, "lingeringaroma"):
			self.battle.add("-activate", source, JS.getp(sourceEffect, "fullname"), self, ("[ability] " + JS.getp(oldAbility, "name")))
		else:
			if source:
				self.battle.add("-ability", self, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")), ("[of] " + JS.string(source)))
			else:
				self.battle.add("-ability", self, JS.getp(ability, "name"), JS.getp(oldAbility, "name"), ("[from] " + JS.getp(sourceEffect, "fullname")))
	if ((((JS.truthy(JS.getp(ability, "id"))) and ((JS.to_num(self.battle.gen) > 3)))) and (((((not (isTransform)) or ((not JS.seq(JS.getp(oldAbility, "id"), JS.getp(ability, "id")))))) or ((JS.to_num(self.battle.gen) <= 4))))):
		self.battle.singleEvent("Start", ability, self.abilityState, self, source)
	return JS.getp(oldAbility, "id")

func getAbility():
	if _dyn.has("getAbility"):
		return JS.call_fn(_dyn["getAbility"], self, [])
	return self.battle.dex.abilities.getByID(self.ability)

func hasAbility(ability = null):
	if _dyn.has("hasAbility"):
		return JS.call_fn(_dyn["hasAbility"], self, [ability])
	if (ability is Array):
		if not (JS.includes(JS.map(ability, PSDexMod.toID), self.ability)):
			return false
	else:
		if (not JS.seq(JS.invoke(PSDexMod.toID, [ability]), self.ability)):
			return false
	return (not self.ignoringAbility())

func clearAbility():
	if _dyn.has("clearAbility"):
		return JS.call_fn(_dyn["clearAbility"], self, [])
	return self.setAbility("")

func getNature():
	if _dyn.has("getNature"):
		return JS.call_fn(_dyn["getNature"], self, [])
	return self.battle.dex.natures.get_(JS.getp(self.set_, "nature"))

func addVolatile(status = null, source = null, sourceEffect = null, linkedStatus = null):
	if _dyn.has("addVolatile"):
		return JS.call_fn(_dyn["addVolatile"], self, [status, source, sourceEffect, linkedStatus])
	if source == null:
		source = JS.NULL
	if sourceEffect == null:
		sourceEffect = JS.NULL
	if linkedStatus == null:
		linkedStatus = JS.NULL
	var result = null
	status = self.battle.dex.conditions.get_(status)
	if ((not (JS.truthy(self.hp))) and (not (JS.getp(status, "affectsFainted")))):
		return false
	if ((((linkedStatus) and (source))) and (not (JS.truthy(source.hp)))):
		return false
	if JS.truthy(self.battle.event):
		if not (source):
			source = JS.getp(self.battle.event, "source")
		if not (JS.truthy(sourceEffect)):
			sourceEffect = self.battle.effect
	if not (source):
		source = self
	if JS.truthy(JS.getp(self.volatiles, JS.getp(status, "id"))):
		if not (JS.truthy(JS.getp(status, "onRestart"))):
			return false
		return self.battle.singleEvent("Restart", status, JS.getp(self.volatiles, JS.getp(status, "id")), self, source, sourceEffect)
	if not (self.runStatusImmunity(JS.getp(status, "id"))):
		self.battle.debug("immune to volatile status")
		if (null if JS.nullish((sourceEffect)) else JS.getp((sourceEffect), "status")):
			self.battle.add("-immune", self)
		return false
	result = self.battle.runEvent("TryAddVolatile", self, source, sourceEffect, status)
	if not (JS.truthy(result)):
		self.battle.debug((("add volatile [" + JS.string(JS.getp(status, "id"))) + "] interrupted"))
		return result
	JS.setp(self.volatiles, JS.getp(status, "id"), self.battle.initEffectState({"id": JS.getp(status, "id"), "name": JS.getp(status, "name"), "target": self}))
	if source:
		JS.setp(JS.getp(self.volatiles, JS.getp(status, "id")), "source", source)
		JS.setp(JS.getp(self.volatiles, JS.getp(status, "id")), "sourceSlot", source.getSlot())
	if JS.truthy(sourceEffect):
		JS.setp(JS.getp(self.volatiles, JS.getp(status, "id")), "sourceEffect", sourceEffect)
	if JS.truthy(JS.getp(status, "duration")):
		JS.setp(JS.getp(self.volatiles, JS.getp(status, "id")), "duration", JS.getp(status, "duration"))
	if JS.truthy(JS.getp(status, "durationCallback")):
		JS.setp(JS.getp(self.volatiles, JS.getp(status, "id")), "duration", JS.call_fn(JS.getp(status, "durationCallback"), self.battle, [self, source, sourceEffect]))
	result = self.battle.singleEvent("Start", status, JS.getp(self.volatiles, JS.getp(status, "id")), self, source, sourceEffect)
	if not (JS.truthy(result)):
		JS.del(self.volatiles, JS.getp(status, "id"))
		return result
	if ((linkedStatus) and (source)):
		if not (JS.truthy(JS.getp(source.volatiles, JS.call_method(linkedStatus, "toString", [])))):
			source.addVolatile(linkedStatus, self, sourceEffect)
			JS.setp(JS.getp(source.volatiles, JS.call_method(linkedStatus, "toString", [])), "linkedPokemon", [self])
			JS.setp(JS.getp(source.volatiles, JS.call_method(linkedStatus, "toString", [])), "linkedStatus", status)
		else:
			JS.call_method(JS.getp(JS.getp(source.volatiles, JS.call_method(linkedStatus, "toString", [])), "linkedPokemon"), "push", [self])
		JS.setp(JS.getp(self.volatiles, JS.call_method(status, "toString", [])), "linkedPokemon", [source])
		JS.setp(JS.getp(self.volatiles, JS.call_method(status, "toString", [])), "linkedStatus", linkedStatus)
	return true

func getVolatile(status = null):
	if _dyn.has("getVolatile"):
		return JS.call_fn(_dyn["getVolatile"], self, [status])
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(self.volatiles, JS.getp(status, "id")))):
		return JS.NULL
	return status

func removeVolatile(status = null):
	if _dyn.has("removeVolatile"):
		return JS.call_fn(_dyn["removeVolatile"], self, [status])
	if not (JS.truthy(self.hp)):
		return false
	status = self.battle.dex.conditions.get_(status)
	if not (JS.truthy(JS.getp(self.volatiles, JS.getp(status, "id")))):
		return false
	var _t1 = JS.getp(self.volatiles, JS.getp(status, "id"))
	var linkedPokemon = JS.getp(_t1, "linkedPokemon")
	var linkedStatus = JS.getp(_t1, "linkedStatus")
	self.battle.singleEvent("End", status, JS.getp(self.volatiles, JS.getp(status, "id")), self)
	JS.del(self.volatiles, JS.getp(status, "id"))
	if JS.truthy(linkedPokemon):
		self.removeLinkedVolatiles(linkedStatus, linkedPokemon)
	return true

func removeLinkedVolatiles(linkedStatus = null, linkedPokemon = null):
	if _dyn.has("removeLinkedVolatiles"):
		return JS.call_fn(_dyn["removeLinkedVolatiles"], self, [linkedStatus, linkedPokemon])
	linkedStatus = JS.call_method(linkedStatus, "toString", [])
	var _it1 = linkedPokemon
	var _i2 = 0
	while _i2 < _it1.size():
		var linkedPoke = _it1[_i2]
		_i2 += 1
		var volatileData = JS.getp(linkedPoke.volatiles, linkedStatus)
		if not (JS.truthy(volatileData)):
			continue
		JS.call_method(JS.getp(volatileData, "linkedPokemon"), "splice", [JS.call_method(JS.getp(volatileData, "linkedPokemon"), "indexOf", [self]), 1])
		if JS.seq(JS.getp(JS.getp(volatileData, "linkedPokemon"), "length"), 0):
			linkedPoke.removeVolatile(linkedStatus)

func setType(newType = null, enforce = null):
	if _dyn.has("setType"):
		return JS.call_fn(_dyn["setType"], self, [newType, enforce])
	if enforce == null:
		enforce = false
	if not (enforce):
		if ((newType == "Stellar") if (JS.type_of(newType) == "string") else JS.includes(newType, "Stellar")):
			return false
		if (((((JS.to_num(self.battle.gen) >= 5)) and (((JS.seq(JS.getp(self.species, "num"), 493)) or (JS.seq(JS.getp(self.species, "num"), 773)))))) or (((JS.seq(self.battle.gen, 4)) and (self.hasAbility("multitype"))))):
			return false
		if self.terastallized:
			return false
	if not (JS.truthy(newType)):
		JS.throw_error(JS.error("Must pass type to setType", "Error"))
		return null
	self.types = (([newType] if (JS.type_of(newType) == "string") else newType))
	self.addedType = ""
	self.knownType = true
	self.apparentType = JS.join(self.types, "/")
	return true

func addType(newType = null):
	if _dyn.has("addType"):
		return JS.call_fn(_dyn["addType"], self, [newType])
	if self.terastallized:
		return false
	self.addedType = newType
	return true

func getTypes(excludeAdded = null, preterastallized = null):
	if _dyn.has("getTypes"):
		return JS.call_fn(_dyn["getTypes"], self, [excludeAdded, preterastallized])
	if ((((not (preterastallized)) and (self.terastallized))) and ((not (self.terastallized == "Stellar")))):
		return [self.terastallized]
	var types = self.battle.runEvent("Type", self, JS.NULL, JS.NULL, self.types)
	if not (JS.truthy(JS.getp(types, "length"))):
		JS.call_method(types, "push", [("Normal" if (JS.to_num(self.battle.gen) >= 5) else "???")])
	if ((not (excludeAdded)) and (self.addedType)):
		return JS.call_method(types, "concat", [self.addedType])
	return types

func isGrounded(negateImmunity = null):
	if _dyn.has("isGrounded"):
		return JS.call_fn(_dyn["isGrounded"], self, [negateImmunity])
	if negateImmunity == null:
		negateImmunity = false
	if JS.has_key(self.battle.field.pseudoWeather, "gravity"):
		return true
	if ((JS.has_key(self.volatiles, "ingrain")) and ((JS.to_num(self.battle.gen) >= 4))):
		return true
	if JS.has_key(self.volatiles, "smackdown"):
		return true
	var item = (("" if self.ignoringItem() else self.item))
	if JS.seq(item, "ironball"):
		return true
	if ((((not (negateImmunity)) and (self.hasType("Flying")))) and (not (((self.hasType("???")) and (JS.has_key(self.volatiles, "roost")))))):
		return false
	if ((self.hasAbility(["levitate", "eelevate"])) and (not (self.battle.suppressingAbility(self)))):
		return JS.NULL
	if JS.has_key(self.volatiles, "magnetrise"):
		return false
	if JS.has_key(self.volatiles, "telekinesis"):
		return false
	return (not JS.seq(item, "airballoon"))

func isSemiInvulnerable():
	if _dyn.has("isSemiInvulnerable"):
		return JS.call_fn(_dyn["isSemiInvulnerable"], self, [])
	var _t1 = (JS.getp(self.volatiles, "fly") if JS.truthy(JS.getp(self.volatiles, "fly")) else JS.getp(self.volatiles, "bounce"))
	var _t2 = (_t1 if JS.truthy(_t1) else JS.getp(self.volatiles, "dive"))
	var _t3 = (_t2 if JS.truthy(_t2) else JS.getp(self.volatiles, "dig"))
	var _t4 = (_t3 if JS.truthy(_t3) else JS.getp(self.volatiles, "phantomforce"))
	var _t5 = (_t4 if JS.truthy(_t4) else JS.getp(self.volatiles, "shadowforce"))
	return ((_t5 if JS.truthy(_t5) else self.isSkyDropped()))

func isSkyDropped():
	if _dyn.has("isSkyDropped"):
		return JS.call_fn(_dyn["isSkyDropped"], self, [])
	if JS.truthy(JS.getp(self.volatiles, "skydrop")):
		return true
	var _it1 = self.side.foe.active
	var _i2 = 0
	while _i2 < _it1.size():
		var foeActive = _it1[_i2]
		_i2 += 1
		if JS.seq((null if JS.nullish(JS.getp(foeActive.volatiles, "skydrop")) else JS.getp(JS.getp(foeActive.volatiles, "skydrop"), "source")), self):
			return true
	return false

func isProtected():
	if _dyn.has("isProtected"):
		return JS.call_fn(_dyn["isProtected"], self, [])
	return (not not (((((((((((((((((JS.truthy(JS.getp(self.volatiles, "protect"))) or (JS.truthy(JS.getp(self.volatiles, "detect"))))) or (JS.truthy(JS.getp(self.volatiles, "maxguard"))))) or (JS.truthy(JS.getp(self.volatiles, "kingsshield"))))) or (JS.truthy(JS.getp(self.volatiles, "spikyshield"))))) or (JS.truthy(JS.getp(self.volatiles, "banefulbunker"))))) or (JS.truthy(JS.getp(self.volatiles, "obstruct"))))) or (JS.truthy(JS.getp(self.volatiles, "silktrap"))))) or (JS.truthy(JS.getp(self.volatiles, "burningbulwark"))))))

func effectiveWeather(sourceEffect = null, message = null):
	if _dyn.has("effectiveWeather"):
		return JS.call_fn(_dyn["effectiveWeather"], self, [sourceEffect, message])
	if ((not (JS.truthy(sourceEffect))) and (JS.truthy(self.battle.effect))):
		sourceEffect = self.battle.effect
	var weather = self.battle.field.effectiveWeather()
	if (((((null if JS.nullish(self.battle.activePokemon) else self.battle.activePokemon.hasAbility("megasol"))) and (JS.truthy(sourceEffect)))) and (((((JS.seq(JS.getp(sourceEffect, "id"), "megasol")) or ((JS.getp(sourceEffect, "effectType") == "Move")))) or ((JS.getp(sourceEffect, "effectType") == "Weather"))))):
		if (((not JS.seq(weather, "sunnyday"))) and (message)):
			self.battle.add("-activate", self, "ability: Mega Sol")
		return "sunnyday"
	var _sw1 = weather
	if JS.seq(_sw1, "sunnyday") or JS.seq(_sw1, "raindance") or JS.seq(_sw1, "desolateland") or JS.seq(_sw1, "primordialsea"):
		if self.hasItem("utilityumbrella"):
			return ""
	return weather

func runEffectiveness(move = null):
	if _dyn.has("runEffectiveness"):
		return JS.call_fn(_dyn["runEffectiveness"], self, [move])
	var totalTypeMod = 0
	if ((self.terastallized) and ((JS.getp(move, "type") == "Stellar"))):
		totalTypeMod = 1
	else:
		var _it1 = self.getTypes()
		var _i2 = 0
		while _i2 < _it1.size():
			var type = _it1[_i2]
			_i2 += 1
			var typeMod = self.battle.dex.getEffectiveness(move, type)
			typeMod = self.battle.singleEvent("Effectiveness", move, JS.NULL, self, type, move, typeMod)
			totalTypeMod = JS.add(totalTypeMod, self.battle.runEvent("Effectiveness", self, type, move, typeMod))
	if (((((JS.getp(self.species, "name") == "Terapagos-Terastal")) and (self.hasAbility("Tera Shell")))) and (not (self.battle.suppressingAbility(self)))):
		if JS.seq(JS.getp(move, "hit"), 1):
			JS.del(self.abilityState, "resisted")
		if JS.truthy(JS.getp(self.abilityState, "resisted")):
			return -1
		if (((((((((JS.getp(move, "category") == "Status")) or (JS.seq(JS.getp(move, "id"), "struggle")))) or (not (self.runImmunity(move))))) or ((totalTypeMod < 0)))) or ((JS.to_num(self.hp) < JS.to_num(self.maxhp)))):
			return totalTypeMod
		self.battle.add("-activate", self, "ability: Tera Shell")
		JS.setp(self.abilityState, "resisted", true)
		return -1
	return totalTypeMod

func runImmunity(source = null, message = null):
	if _dyn.has("runImmunity"):
		return JS.call_fn(_dyn["runImmunity"], self, [source, message])
	if not (JS.truthy(source)):
		return true
	var type = (JS.getp(source, "type") if (not (JS.type_of(source) == "string")) else source)
	if (not (JS.type_of(source) == "string")):
		if ((JS.truthy(JS.getp(source, "ignoreImmunity"))) and (((JS.seq(JS.getp(source, "ignoreImmunity"), true)) or (JS.getp(JS.getp(source, "ignoreImmunity"), type))))):
			return true
	if ((not (type)) or ((type == "???"))):
		return true
	if not (self.battle.dex.types.isName(type)):
		JS.throw_error(JS.error(("Use runStatusImmunity for " + type), "Error"))
		return null
	var negateImmunity = (not JS.truthy(self.battle.runEvent("NegateImmunity", self, type)))
	var notImmune = (self.isGrounded(negateImmunity) if (type == "Ground") else ((negateImmunity) or (self.battle.dex.getImmunity(type, self))))
	if notImmune:
		return true
	if not (message):
		return false
	if JS.is_null(notImmune):
		if self.hasAbility("levitate"):
			self.battle.add("-immune", self, "[from] ability: Levitate")
		elif self.hasAbility("eelevate"):
			self.battle.add("-immune", self, "[from] ability: Eelevate")
		else:
			self.battle.add("-immune", self)
	else:
		self.battle.add("-immune", self)
	return false

func runStatusImmunity(type = null, message = null):
	if _dyn.has("runStatusImmunity"):
		return JS.call_fn(_dyn["runStatusImmunity"], self, [type, message])
	if self.fainted:
		return false
	if not (type):
		return true
	if not (self.battle.dex.getImmunity(type, self)):
		self.battle.debug("natural status immunity")
		if message:
			self.battle.add("-immune", self)
		return false
	var immunity = self.battle.runEvent("Immunity", self, JS.NULL, JS.NULL, type)
	if not (JS.truthy(immunity)):
		self.battle.debug("artificial status immunity")
		if ((message) and ((not JS.is_null(immunity)))):
			self.battle.add("-immune", self)
		return false
	return true

func destroy():
	if _dyn.has("destroy"):
		return JS.call_fn(_dyn["destroy"], self, [])
	JS.setp((self), "battle", JS.NULL)
	JS.setp((self), "side", JS.NULL)

