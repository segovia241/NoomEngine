class_name PSRandomGen1Teams
extends PSRandomGen2Teams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen1/teams.ts (RandomGen1Teams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var randomData = null
const _CTOR_FIELDS_PSRandomGen1Teams = {"randomData": true}

func _init(a1 = null, a2 = null) -> void:
	if PSObject._skip_init:
		return
	super(a1, a2)
	self.randomData = JS.require("data/random-battles/gen1/data.json")

func randomCCTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var team = []
	var randomN = self.randomNPokemon(self.maxTeamSize, self.forceMonotype)
	var _it1 = randomN
	var _i2 = 0
	while _i2 < _it1.size():
		var pokemon = _it1[_i2]
		_i2 += 1
		var species = self.dex.species.get_(pokemon)
		var mbstmin = 1307
		var stats = JS.getp(species, "baseStats")
		var mbst = ((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 30) + 63) + 100)) + 10)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 30) + 63) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "def")) * 2) + 30) + 63) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 30) + 63) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 30) + 63) + 100)) + 5)
		mbst = mbst + ((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 30) + 63) + 100)) + 5)
		var level = null
		if JS.truthy(self.adjustLevel):
			level = self.adjustLevel
		else:
			level = JS.floor_(JS.div((100 * mbstmin), mbst))
			while (level < 100):
				mbst = JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "hp")) * 2) + 30) + 63) + 100)) * level), 100) + 10))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "atk")) * 2) + 30) + 63) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "def")) * 2) + 30) + 63) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_(JS.div((((JS.div(((((((JS.to_num(JS.getp(stats, "spa")) * 2) + 30) + 63) + 100)) * level), 100) + 5)) * level), 100))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spd")) * 2) + 30) + 63) + 100)) * level), 100) + 5))
				mbst = mbst + JS.floor_((JS.div(((((((JS.to_num(JS.getp(stats, "spe")) * 2) + 30) + 63) + 100)) * level), 100) + 5))
				if (mbst >= mbstmin):
					break
				level = level + 1
		var ivs = {"hp": 0, "atk": self.random(16), "def": self.random(16), "spa": self.random(16), "spd": 0, "spe": self.random(16)}
		JS.setp(ivs, "hp", (((((JS.mod(JS.getp(ivs, "atk"), 2)) * 16) + ((JS.mod(JS.getp(ivs, "def"), 2)) * 8)) + ((JS.mod(JS.getp(ivs, "spe"), 2)) * 4)) + ((JS.mod(JS.getp(ivs, "spa"), 2)) * 2)))
		JS.setp(ivs, "atk", JS.to_num(JS.getp(ivs, "atk")) * 2)
		JS.setp(ivs, "def", JS.to_num(JS.getp(ivs, "def")) * 2)
		JS.setp(ivs, "spa", JS.to_num(JS.getp(ivs, "spa")) * 2)
		JS.setp(ivs, "spd", JS.getp(ivs, "spa"))
		JS.setp(ivs, "spe", JS.to_num(JS.getp(ivs, "spe")) * 2)
		var evs = {"hp": 255, "atk": 255, "def": 255, "spa": 255, "spd": 255, "spe": 255}
		var pool = ([] + JS.iter(self.dex.species.getMovePool(JS.getp(species, "id"))))
		team.append({"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "moves": self.multipleSamplesNoReplace(pool, 4), "gender": false, "ability": "No Ability", "evs": evs, "ivs": ivs, "item": "", "level": level, "happiness": 0, "shiny": false, "nature": "Serious"})
	return team

func randomTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var seed_ = JS.call_method(self.prng, "getSeed", [])
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var pokemon = []
	var isMonotype = ((not (not (self.forceMonotype))) or (JS.call_method(ruleTable, "has", ["sametypeclause"])))
	var typePool = self.dex.types.names()
	var type = (self.forceMonotype if (self.forceMonotype) else self.sample(typePool))
	var rejectedButNotInvalidPool = []
	var typeCount = {}
	var weaknessCount = {"Electric": 0, "Psychic": 0, "Water": 0, "Ice": 0, "Ground": 0, "Fire": 0}
	var numMaxLevelPokemon = 0
	var pokemonPool = JS.keys(JS.getp(self.getPokemonPool(type, pokemon, isMonotype, JS.keys(self.randomData)), 0))
	while ((JS.truthy(pokemonPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var species = self.dex.species.get_(self.sampleNoReplace(pokemonPool))
		if not (JS.getp(species, "exists")):
			continue
		if ((JS.seq(JS.getp(species, "id"), "ditto")) and (self.battleHasDitto)):
			continue
		var _t1 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t1 if JS.truthy(_t1) else 1)
		var skip = false
		if ((not (isMonotype)) and (not (self.forceMonotype))):
			var _it2 = JS.getp(species, "types")
			var _i3 = 0
			while _i3 < _it2.size():
				var typeName = _it2[_i3]
				_i3 += 1
				if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
					skip = true
					break
			if skip:
				rejectedButNotInvalidPool.append(JS.getp(species, "id"))
				continue
		var pokemonWeaknesses = []
		for _k4 in JS.keys(weaknessCount):
			var typeName_2 = _k4
			var increaseCount = ((self.dex.getImmunity(typeName_2, species)) and ((self.dex.getEffectiveness(typeName_2, species) > 0)))
			if not (increaseCount):
				continue
			if (JS.to_num(JS.getp(weaknessCount, typeName_2)) >= (2 * limitFactor)):
				skip = true
				break
			pokemonWeaknesses.append(typeName_2)
		if skip:
			rejectedButNotInvalidPool.append(JS.getp(species, "id"))
			continue
		if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
			rejectedButNotInvalidPool.append(JS.getp(species, "id"))
			continue
		pokemon.append(self.randomSet(species))
		var _it5 = JS.getp(species, "types")
		var _i6 = 0
		while _i6 < _it5.size():
			var typeName_3 = _it5[_i6]
			_i6 += 1
			if JS.truthy(JS.getp(typeCount, typeName_3)):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		var _it7 = pokemonWeaknesses
		var _i8 = 0
		while _i8 < _it7.size():
			var weakness = _it7[_i8]
			_i8 += 1
			JS.setp(weaknessCount, weakness, JS.to_num(JS.getp(weaknessCount, weakness)) + 1)
		if JS.seq(self.getLevel(species), 100):
			numMaxLevelPokemon = numMaxLevelPokemon + 1
		if JS.seq(JS.getp(species, "id"), "ditto"):
			self.battleHasDitto = true
	while (((pokemon.size() < JS.to_num(self.maxTeamSize))) and (JS.truthy(rejectedButNotInvalidPool.size()))):
		var species_2 = self.sampleNoReplace(rejectedButNotInvalidPool)
		pokemon.append(self.randomSet(species_2))
	if (((((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12)))) and (not (isMonotype))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

func getLevel(species = null, _unused1 = null):
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	if JS.truthy(JS.getp(JS.getp(self.randomData, JS.getp(species, "id")), "level")):
		return JS.getp(JS.getp(self.randomData, JS.getp(species, "id")), "level")
	return 80

func randomSet(species = null, _unused1 = null, _unused2 = null, _unused3 = null):
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	species = self.dex.species.get_(species)
	if not (JS.getp(species, "exists")):
		species = self.dex.species.get_("pikachu")
	var data = JS.getp(self.randomData, JS.getp(species, "id"))
	var _t1 = (null if JS.nullish(JS.getp(data, "moves")) else JS.call_method(JS.getp(data, "moves"), "slice", []))
	var movePool = (_t1 if JS.truthy(_t1) else [])
	var moves = JSSet.new()
	if ((((JS.truthy(JS.getp(data, "comboMoves"))) and ((JS.getp(data, "comboMoves").size() <= JS.to_num(self.maxMoveCount))))) and (self.randomChance(1, 2))):
		var _it2 = JS.getp(data, "comboMoves")
		var _i3 = 0
		while _i3 < _it2.size():
			var m = _it2[_i3]
			_i3 += 1
			moves.add(m)
	if (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(JS.getp(data, "exclusiveMoves")))):
		moves.add(self.sample(JS.getp(data, "exclusiveMoves")))
	if (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(JS.getp(data, "essentialMoves")))):
		var _it4 = JS.getp(data, "essentialMoves")
		var _i5 = 0
		while _i5 < _it4.size():
			var moveid = _it4[_i5]
			_i5 += 1
			moves.add(moveid)
			if JS.seq(moves.size, self.maxMoveCount):
				break
	while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
		while (((JS.to_num(moves.size) < JS.to_num(self.maxMoveCount))) and (JS.truthy(movePool.size()))):
			var moveid_2 = self.sampleNoReplace(movePool)
			moves.add(moveid_2)
	var level = self.getLevel(species)
	var evs = {"hp": 255, "atk": 255, "def": 255, "spa": 255, "spd": 255, "spe": 255}
	var ivs = {"hp": 30, "atk": 30, "def": 30, "spa": 30, "spd": 30, "spe": 30}
	if moves.has("substitute"):
		while (JS.to_num(JS.getp(evs, "hp")) > 3):
			var hp = JS.floor_((JS.div((JS.floor_(((((2 * JS.getp(JS.getp(species, "baseStats"), "hp")) + JS.getp(ivs, "hp")) + JS.floor_(JS.div(JS.getp(evs, "hp"), 4))) + 100)) * level), 100) + 10))
			if (not JS.seq(JS.mod(hp, 4), 0)):
				break
			JS.setp(evs, "hp", JS.getp(evs, "hp") - 4)
	var _f6 = func(m_2 = null):
		var move = self.dex.moves.get_(m_2)
		if ((JS.truthy(JS.getp(move, "damageCallback"))) or (JS.truthy(JS.getp(move, "damage")))):
			return true
		return (not (JS.getp(move, "category") == "Physical"))
	var noAttackStatMoves = JS.every(([] + JS.iter(moves)), _f6)
	if ((((((noAttackStatMoves) and (not (moves.has("mimic"))))) and (not (moves.has("transform"))))) and (not (JS.call_method(ruleTable, "has", ["forceofthefallenmod"])))):
		JS.setp(evs, "atk", 0)
		JS.setp(ivs, "atk", 2)
	var shuffledMoves = JS.array_from(moves)
	JS.call_method(self.prng, "shuffle", [shuffledMoves])
	return {"name": JS.getp(species, "name"), "species": JS.getp(species, "name"), "moves": shuffledMoves, "ability": "No Ability", "evs": evs, "ivs": ivs, "item": "", "level": level, "shiny": false, "gender": false}

func randomHCTeam():
	self.enforceNoDirectCustomBanlistChanges()
	var team = []
	var movePool = ([] + JS.iter(self.dex.moves.all()))
	var typesPool = ([] + ["Bird"] + JS.iter(self.dex.types.names()))
	var randomN = self.randomNPokemon(self.maxTeamSize)
	var hackmonsCup = {}
	var _it1 = randomN
	var _i2 = 0
	while _i2 < _it1.size():
		var forme = _it1[_i2]
		_i2 += 1
		var species = self.dex.species.get_(forme)
		if not (JS.truthy(JS.getp(hackmonsCup, JS.getp(species, "id")))):
			JS.setp(hackmonsCup, JS.getp(species, "id"), {"types": [self.sample(typesPool), self.sample(typesPool)], "baseStats": {"hp": PSUtils.clampIntRange(self.random(256), 1), "atk": PSUtils.clampIntRange(self.random(256), 1), "def": PSUtils.clampIntRange(self.random(256), 1), "spa": PSUtils.clampIntRange(self.random(256), 1), "spd": 0, "spe": PSUtils.clampIntRange(self.random(256), 1)}})
			if ((self.forceMonotype) and (not (JS.includes(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "types"), self.forceMonotype)))):
				JS.setp(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "types"), 1, self.forceMonotype)
			JS.setp(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "baseStats"), "spd", JS.getp(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "baseStats"), "spa"))
		if JS.seq(JS.getp(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "types"), 0), JS.getp(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "types"), 1)):
			JS.splice(JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "types"), 1, 1, [])
		var moves = []
		while true:
			var move = self.sampleNoReplace(movePool)
			if (((((JS.to_num(JS.getp(move, "gen")) <= JS.to_num(self.gen))) and (not (JS.truthy(JS.getp(move, "isNonstandard")))))) and (not (JS.truthy(JS.call_method(JS.getp(move, "name"), "startsWith", ["Hidden Power "]))))):
				moves.append(JS.getp(move, "id"))
			if not ((moves.size() < JS.to_num(self.maxMoveCount))):
				break
		var evs = {"hp": self.random(256), "atk": self.random(256), "def": self.random(256), "spa": self.random(256), "spd": 0, "spe": self.random(256)}
		JS.setp(evs, "spd", JS.getp(evs, "spa"))
		var ivs = {"hp": 0, "atk": self.random(16), "def": self.random(16), "spa": self.random(16), "spd": 0, "spe": self.random(16)}
		JS.setp(ivs, "hp", (((((JS.mod(JS.getp(ivs, "atk"), 2)) * 16) + ((JS.mod(JS.getp(ivs, "def"), 2)) * 8)) + ((JS.mod(JS.getp(ivs, "spe"), 2)) * 4)) + ((JS.mod(JS.getp(ivs, "spa"), 2)) * 2)))
		for _k3 in JS.keys(ivs):
			var iv = _k3
			if (((iv == "hp")) or ((iv == "spd"))):
				continue
			JS.setp(ivs, iv, JS.to_num(JS.getp(ivs, iv)) * 2)
		JS.setp(ivs, "spd", JS.getp(ivs, "spa"))
		var mbstmin = 425
		var baseStats = JS.getp(JS.getp(hackmonsCup, JS.getp(species, "id")), "baseStats")
		var _f4 = func(statName = null, lvl = null):
			if JS.truthy(lvl):
				return JS.floor_((JS.div((JS.floor_((JS.add((2 * JS.to_num(JS.getp(baseStats, statName))), JS.getp(ivs, statName)) + JS.floor_(JS.div(JS.getp(evs, statName), 4)))) * lvl), 100) + 5))
			return (JS.floor_((JS.add((2 * JS.to_num(JS.getp(baseStats, statName))), JS.getp(ivs, statName)) + JS.floor_(JS.div(JS.getp(evs, statName), 4)))) + 5)
		var calcStat = _f4
		var mbst = 0
		var _it5 = JS.keys(baseStats)
		var _i6 = 0
		while _i6 < _it5.size():
			var statName_2 = _it5[_i6]
			_i6 += 1
			mbst = mbst + JS.invoke(calcStat, [statName_2])
			if (statName_2 == "hp"):
				mbst = mbst + 5
		var level = null
		if JS.truthy(self.adjustLevel):
			level = self.adjustLevel
		else:
			level = JS.floor_(JS.div((100 * mbstmin), mbst))
			while (level < 100):
				var _it7 = JS.keys(baseStats)
				var _i8 = 0
				while _i8 < _it7.size():
					var statName_3 = _it7[_i8]
					_i8 += 1
					mbst = mbst + JS.invoke(calcStat, [statName_3, level])
					if (statName_3 == "hp"):
						mbst = mbst + 5
				if (mbst >= mbstmin):
					break
				level = level + 1
			if (level > 100):
				level = 100
		team.append({"name": JS.getp(species, "baseSpecies"), "species": JS.getp(species, "name"), "gender": JS.getp(species, "gender"), "item": "", "ability": "No Ability", "moves": moves, "evs": evs, "ivs": ivs, "nature": "", "level": level, "shiny": false, "hc": JS.getp(hackmonsCup, JS.getp(species, "id"))})
	return team

