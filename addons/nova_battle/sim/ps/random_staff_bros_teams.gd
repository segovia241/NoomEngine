class_name PSRandomStaffBrosTeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/mods/gen9ssb/random-teams.ts (RandomStaffBrosTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

func randomStaffBrosTeam(options = null):
	if options == null:
		options = {}
	self.enforceNoDirectCustomBanlistChanges()
	var team = []
	var debug = []
	var ruleTable = self.dex.formats.getRuleTable(self.format)
	var meme = ((JS.call_method(ruleTable, "has", ["dynamaxclause"])) and (not (JS.truthy(debug.size()))))
	var afd = ((((not (JS.call_method(ruleTable, "has", ["dynamaxclause"]))) and (JS.call_method(ruleTable, "has", ["zmoveclause"])))) and (not (JS.truthy(debug.size()))))
	var _f1 = func(x = null):
		return (not (x == "Stellar"))
	var monotype = (self.forceMonotype if (self.forceMonotype) else ((self.sample(JS.filter(self.dex.types.names(), _f1)) if JS.call_method(ruleTable, "has", ["sametypeclause"]) else false)))
	var pool = (JS.keys(PSModsGen9ssbRandomTeamsMod.afdSSBSets) if meme else JS.keys(PSModsGen9ssbRandomTeamsMod.ssbSets))
	if JS.truthy(debug.size()):
		while (debug.size() < 6):
			var staff = self.sampleNoReplace(pool)
			if ((JS.includes(debug, staff)) or (JS.getp(JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, staff), "skip"))):
				continue
			debug.append(staff)
		pool = debug
	if ((((((monotype) and (not (JS.truthy(debug.size()))))) and (not (afd)))) and (not (meme))):
		var _f2 = func(x_2 = null):
			return JS.includes(JS.getp(self.dex.species.get_(JS.getp(JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, x_2), "species")), "types"), monotype)
		pool = JS.filter(pool, _f2)
	if JS.truthy((null if JS.nullish(JS.getp(JS.global_obj, "Config")) else (null if JS.nullish(JS.getp(JS.getp(JS.global_obj, "Config"), "disabledssbsets")) else JS.getp(JS.getp(JS.getp(JS.global_obj, "Config"), "disabledssbsets"), "length")))):
		var _f3 = func(x_3 = null):
			return (not JS.truthy(JS.call_method(JS.getp(JS.getp(JS.global_obj, "Config"), "disabledssbsets"), "includes", [JS.call_fn(self.dex.toID, self.dex, [x_3])])))
		pool = JS.filter(pool, _f3)
	var typePool = {}
	var depth = 0
	while ((JS.truthy(pool.size())) and ((team.size() < JS.to_num(self.maxTeamSize)))):
		if (depth >= 200):
			JS.throw_error(JS.error("Infinite loop in Super Staff Bros team generation.", "Error"))
			return null
		depth = depth + 1
		var name_ = (self.sample(pool) if meme else ("April" if afd else self.sampleNoReplace(pool)))
		var ssbSet = (JS.call_fn(self.dex.deepClone, self.dex, [JS.getp(PSModsGen9ssbRandomTeamsMod.afdSSBSets, name_)]) if meme else JS.call_fn(self.dex.deepClone, self.dex, [JS.getp(PSModsGen9ssbRandomTeamsMod.ssbSets, name_)]))
		if JS.getp(ssbSet, "skip"):
			continue
		if not (((((((JS.truthy(debug.size())) or (monotype))) or (meme))) or (afd))):
			var species = self.dex.species.get_(JS.getp(ssbSet, "species"))
			var weaknesses = []
			var _it4 = self.dex.types.names()
			var _i5 = 0
			while _i5 < _it4.size():
				var type = _it4[_i5]
				_i5 += 1
				var typeMod = self.dex.getEffectiveness(type, JS.getp(species, "types"))
				if (typeMod > 0):
					weaknesses.append(type)
			var rejected = false
			var _it6 = weaknesses
			var _i7 = 0
			while _i7 < _it6.size():
				var type_2 = _it6[_i7]
				_i7 += 1
				if (JS.getp(typePool, type_2) == null):
					JS.setp(typePool, type_2, 0)
				if (JS.to_num(JS.getp(typePool, type_2)) >= 3):
					rejected = true
					break
			if JS.seq(JS.getp(ssbSet, "ability"), "Wonder Guard"):
				if not (JS.truthy(JS.getp(typePool, "wonderguard"))):
					JS.setp(typePool, "wonderguard", 1)
				else:
					rejected = true
			if rejected:
				continue
			var _it8 = weaknesses
			var _i9 = 0
			while _i9 < _it8.size():
				var type_3 = _it8[_i9]
				_i9 += 1
				JS.setp(typePool, type_3, JS.to_num(JS.getp(typePool, type_3)) + 1)
		var teraType = null
		if JS.truthy(JS.getp(ssbSet, "teraType")):
			teraType = (self.sample(self.dex.types.names()) if JS.seq(JS.getp(ssbSet, "teraType"), "Any") else self.sampleIfArray(JS.getp(ssbSet, "teraType")))
		var moves = []
		while (((moves.size() < 3)) and ((JS.getp(ssbSet, "moves").size() > 0))):
			var move = self.sampleNoReplace(JS.getp(ssbSet, "moves"))
			if (move is Array):
				move = self.sampleNoReplace(move)
			moves.append(JS.getp(self.dex.moves.get_(move), "name"))
		moves.append(JS.getp(self.dex.moves.get_(JS.getp(ssbSet, "signatureMove")), "name"))
		var ivs = JS.merge([{"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31}, JS.getp(ssbSet, "ivs")])
		var _f10 = func(x_4 = null):
			return self.dex.moves.get_(x_4)
		var _f11 = func(x_5 = null):
			return (JS.getp(x_5, "category") == "Physical")
		if not (JS.some(JS.map(moves, _f10), _f11)):
			JS.setp(ivs, "atk", 0)
		var _t13 = self.sampleIfArray(JS.getp(ssbSet, "item"))
		var _t14 = self.sampleIfArray(JS.getp(ssbSet, "ability"))
		var _t15 = ((self.sampleNoReplace(JS.getp(ssbSet, "nature")) if (JS.getp(ssbSet, "nature") is Array) else JS.getp(ssbSet, "nature")) if JS.truthy(JS.getp(ssbSet, "nature")) else "Serious")
		var _t16 = (self.sampleIfArray(JS.getp(ssbSet, "gender")) if JS.truthy(JS.getp(ssbSet, "gender")) else self.sample(["M", "F", "N"]))
		var _t17 = (JS.merge([{"hp": 0, "atk": 0, "def": 0, "spa": 0, "spd": 0, "spe": 0}, JS.getp(ssbSet, "evs")]) if JS.truthy(JS.getp(ssbSet, "evs")) else {"hp": 84, "atk": 84, "def": 84, "spa": 84, "spd": 84, "spe": 84})
		var _t12 = (self.adjustLevel if JS.truthy(self.adjustLevel) else JS.getp(ssbSet, "level"))
		var set_ = {"name": name_, "species": JS.getp(ssbSet, "species"), "item": _t13, "ability": _t14, "moves": moves, "nature": _t15, "gender": _t16, "evs": _t17, "ivs": ivs, "level": (_t12 if JS.truthy(_t12) else 100), "happiness": (JS.getp(ssbSet, "happiness") if (JS.type_of(JS.getp(ssbSet, "happiness")) == "number") else 255), "shiny": (self.randomChance(1, JS.getp(ssbSet, "shiny")) if (JS.type_of(JS.getp(ssbSet, "shiny")) == "number") else (not not (JS.getp(ssbSet, "shiny"))))}
		if (JS.getp(set_, "name") == "Felucia"):
			var cmIndex = JS.index_of(JS.getp(set_, "moves"), "Calm Mind")
			if (((cmIndex >= 0)) and (JS.includes(JS.getp(set_, "moves"), "Night Shade"))):
				JS.setp(JS.getp(set_, "moves"), cmIndex, self.sample(["Thief", "Toxic"]))
		if (((JS.getp(set_, "name") == "Frostyicelad")) and (JS.getp(set_, "shiny"))):
			var moveIndex = JS.max_(JS.index_of(JS.getp(set_, "moves"), "Dire Claw"), JS.index_of(JS.getp(set_, "moves"), "Meteor Mash"), JS.index_of(JS.getp(set_, "moves"), "Bitter Malice"))
			if (moveIndex >= 0):
				JS.setp(JS.getp(set_, "moves"), moveIndex, "Fishious Rend")
				teraType = "Water"
		if teraType:
			JS.setp(set_, "teraType", teraType)
		team.append(set_)
		if ((JS.seq(team.size(), self.maxTeamSize)) and ((JS.getp(set_, "ability") == "Illusion"))):
			JS.setp(team, (self.maxTeamSize - 1), JS.getp(team, (self.maxTeamSize - 2)))
			JS.setp(team, (self.maxTeamSize - 2), set_)
	return team

