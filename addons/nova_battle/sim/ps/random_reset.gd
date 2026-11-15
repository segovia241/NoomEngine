class_name PSRandomReset
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/random-battles/gen9resetmons/teams.ts (RandomReset).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

const _CTOR_FIELDS_PSRandomReset = {"randomSets": true}

func _init(a1 = null, a2 = null) -> void:
	if PSObject._skip_init:
		return
	super(a1, a2)
	self.randomSets = JS.require("data/random-battles/gen9resetmons/random-sets.json")

func randomSet(s = null, teamDetails = null, isLead = null, isDoubles = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	if isDoubles == null:
		isDoubles = false
	var species = self.dex.species.get_(s)
	var forme = self.getForme(species)
	var sets = JS.getp(JS.getp(JS.getp(self, "randomSets"), JS.getp(species, "id")), "sets")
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
	var item = ""
	var evs = {"hp": 85, "atk": 85, "def": 85, "spa": 85, "spd": 85, "spe": 85}
	var ivs = {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}
	var types = JSSet.new(JS.getp(species, "types"))
	var abilities_2 = JS.getp(set__2, "abilities")
	var moves = self.randomMoveset(types, abilities_2, teamDetails, species, isLead, movePool, teraType, role, isDoubles)
	var counter = self.queryMoves(moves, species, teraType, abilities_2)
	ability[0] = self.getAbility(types, moves, abilities_2, counter, teamDetails, species, isLead, isDoubles, teraType, role)
	item = (JS.getp(JS.getp(set__2, "items"), 0) if JS.truthy(JS.getp(set__2, "items")) else "Life Orb")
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
	return {"name": JS.getp(species, "baseSpecies"), "species": forme, "speciesId": JS.getp(species, "id"), "gender": ((JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M")))), "shiny": false, "level": level, "moves": JS.array_from(moves), "ability": ability[0], "evs": evs, "ivs": ivs, "item": item, "teraType": teraType, "role": role}

func randomResetTeam():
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
	var typeCount = {}
	var typeComboCount = {}
	var teamDetails = {}
	var pokemonList = JS.keys(self.randomSets)
	var CAPTiers = ["CAP", "CAP NFE", "CAP LC"]
	var _f2 = func(mon = null):
		return JS.includes(CAPTiers, JS.getp(self.dex.species.get_(mon), "tier"))
	if (JS.filter(pokemonList, _f2).size() >= 6):
		if JS.call_method(ruleTable, "has", ["+tag:cap"]):
			var _f3 = func(mon_2 = null):
				return JS.includes(CAPTiers, JS.getp(self.dex.species.get_(mon_2), "tier"))
			pokemonList = JS.filter(pokemonList, _f3)
		else:
			var _f4 = func(mon_3 = null):
				return (not JS.includes(CAPTiers, JS.getp(self.dex.species.get_(mon_3), "tier")))
			pokemonList = JS.filter(pokemonList, _f4)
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
		if ((JS.includes(["ogerpon", "ogerponhearthflame", "terapagos"], JS.getp(species, "id"))) and (JS.truthy(JS.getp(teamDetails, "teraBlast")))):
			continue
		if (((JS.getp(species, "baseSpecies") == "Entophasm")) and ((pokemon.size() >= ((self.maxTeamSize - 1))))):
			continue
		var types = JS.getp(species, "types")
		var typeCombo = JS.join(JS.sort(JS.arr_slice(types)))
		var set_ = self.randomSet(species, teamDetails, false, isDoubles)
		pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species, "baseSpecies"), 1)
		var _it6 = types
		var _i7 = 0
		while _i7 < _it6.size():
			var typeName = _it6[_i7]
			_i7 += 1
			if JS.has_key(typeCount, typeName):
				JS.setp(typeCount, typeName, JS.to_num(JS.getp(typeCount, typeName)) + 1)
			else:
				JS.setp(typeCount, typeName, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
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
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

