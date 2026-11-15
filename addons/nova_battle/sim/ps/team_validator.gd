class_name PSTeamValidator
extends PSObject
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/sim/team-validator.ts (TeamValidator).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var format = null
var dex = null
var gen = null
var ruleTable = null
var minSourceGen = null
var toID = null
const _CTOR_FIELDS_PSTeamValidator = {"dex": true, "format": true, "gen": true, "minSourceGen": true, "ruleTable": true, "toID": true}

func _init(format = null, dex = null) -> void:
	if PSObject._skip_init:
		return
	if dex == null:
		dex = PSDexMod.Dex
	self.format = dex.formats.get_(format)
	if (not (JS.getp(self.format, "effectType") == "Format")):
		JS.throw_error(JS.error(("format '" + JS.string(format) + "' should be a 'Format', but was a '" + JS.getp(self.format, "effectType") + "'"), "Error"))
		return
	self.dex = dex.forFormat(self.format)
	self.gen = self.dex.gen
	self.ruleTable = self.dex.formats.getRuleTable(self.format)
	self.minSourceGen = self.ruleTable.minSourceGen
	self.toID = PSDexMod.toID

func validateTeam(team = null, options = null):
	if options == null:
		options = {}
	if ((JS.truthy(team)) and (JS.truthy(JS.getp(self.format, "validateTeam")))):
		var _t1 = JS.call_fn(JS.getp(self.format, "validateTeam"), self, [team, options])
		return (_t1 if JS.truthy(_t1) else JS.NULL)
	return self.baseValidateTeam(team, options)

func baseValidateTeam(team = null, options = null):
	if options == null:
		options = {}
	var format = self.format
	var dex = self.dex
	var problems = []
	var ruleTable = self.ruleTable
	if JS.getp(format, "team"):
		if JS.truthy(team):
			return ["This format doesn't let you use your own team.", "If you're not using a custom client, please report this as a bug. If you are, remember to use `/utm null` before starting a game in this format."]
		var testTeamSeed = PSPRNG.generateSeed()
		if true: # try
			var testTeamGenerator = PSTeamsMod.Teams.getGenerator(format, testTeamSeed)
			JS.call_method(testTeamGenerator, "getTeam", [options])
		return JS.NULL
	if not (JS.truthy(team)):
		return ["This format requires you to use your own team.", "If you're not using a custom client, please report this as a bug."]
	if not ((team is Array)):
		JS.throw_error(JS.error("Invalid team data", "Error"))
		return null
	if (team.size() < JS.to_num(ruleTable.minTeamSize)):
		problems.append(("You must bring at least " + JS.string(ruleTable.minTeamSize) + " Pokémon (your team has " + JS.string(team.size()) + ")."))
	if (team.size() > JS.to_num(ruleTable.maxTeamSize)):
		return [("You may only bring up to " + JS.string(ruleTable.maxTeamSize) + " Pokémon (your team has " + JS.string(team.size()) + ").")]
	if (team.size() > 24):
		problems.append("Your team has more than than 24 Pokémon, which the simulator can't handle.")
		return problems
	var teamHas = {}
	var lgpeStarterCount = 0
	var deoxysType = null
	var _it1 = team
	var _i2 = 0
	while _i2 < _it1.size():
		var set_ = _it1[_i2]
		_i2 += 1
		if not (JS.truthy(set_)):
			return ["You sent invalid team data. If you're not using a custom client, please report this as a bug."]
		var setProblems = JS.NULL
		if JS.truthy((null if JS.nullish(JS.getp(options, "skipSets")) else JS.getp(JS.getp(options, "skipSets"), JS.getp(set_, "name")))):
			for _k3 in JS.keys(JS.getp(JS.getp(options, "skipSets"), JS.getp(set_, "name"))):
				var i = _k3
				JS.setp(teamHas, i, (((JS.getp(teamHas, i) if JS.truthy(JS.getp(teamHas, i)) else 0)) + 1))
		else:
			setProblems = JS.call_fn(((JS.getp(format, "validateSet") if JS.truthy(JS.getp(format, "validateSet")) else Callable(self, "validateSet"))), self, [set_, teamHas])
		if (((JS.getp(set_, "species") == "Pikachu-Starter")) or ((JS.getp(set_, "species") == "Eevee-Starter"))):
			lgpeStarterCount = lgpeStarterCount + 1
			if ((JS.seq(lgpeStarterCount, 2)) and (ruleTable.isBanned("nonexistent"))):
				problems.append("You can only have one of Pikachu-Starter or Eevee-Starter on a team.")
		if ((JS.seq(dex.gen, 3)) and (JS.getp(set_, "species").begins_with("Deoxys"))):
			if not (deoxysType):
				deoxysType = JS.getp(set_, "species")
			elif (((not JS.seq(deoxysType, JS.getp(set_, "species")))) and (ruleTable.isBanned("nonexistent"))):
				return ["You cannot have more than one type of Deoxys forme.", "(Each game in Gen 3 supports only one forme of Deoxys.)"]
		if JS.truthy(setProblems):
			problems = JS.concat(problems, [setProblems])
		if JS.getp(options, "removeNicknames"):
			var useCrossSpeciesNicknames = ((JS.getp(format, "name").contains("Cross Evolution")) or (JS.call_method(ruleTable, "has", ["franticfusionsmod"])))
			var species = dex.species.get_(JS.getp(set_, "species"))
			var crossSpecies = null
			var _t4 = (useCrossSpeciesNicknames)
			if _t4:
				crossSpecies = dex.species.get_(JS.getp(set_, "name"))
				_t4 = JS.getp((crossSpecies), "exists")
			if _t4:
				JS.setp(set_, "name", JS.getp(crossSpecies, "name"))
			else:
				JS.setp(set_, "name", JS.getp(species, "baseSpecies"))
				if (JS.getp(species, "baseSpecies") == "Unown"):
					JS.setp(set_, "species", "Unown")
	var _it5 = JS.iter(ruleTable.complexTeamBans.values())
	var _i6 = 0
	while _i6 < _it5.size():
		var _t7 = _it5[_i6]
		var rule = JS.getp(_t7, 0)
		var source = JS.getp(_t7, 1)
		var limit = JS.getp(_t7, 2)
		var bans = JS.getp(_t7, 3)
		_i6 += 1
		var count = 0
		var _it8 = bans
		var _i9 = 0
		while _i9 < _it8.size():
			var ban = _it8[_i9]
			_i9 += 1
			if (JS.to_num(JS.getp(teamHas, ban)) > 0):
				count = count + (JS.getp(teamHas, ban) if JS.truthy(limit) else 1)
		if ((JS.truthy(limit)) and ((count > limit))):
			var clause = ((" by " + source) if source else "")
			problems.append(("You are limited to " + JS.string(limit) + " of " + rule + clause + "."))
		elif ((not (JS.truthy(limit))) and ((count >= bans.size()))):
			var clause_2 = ((" by " + source) if source else "")
			problems.append(("Your team has the combination of " + rule + ", which is banned" + clause_2 + "."))
	var _it10 = JS.iter(JS.call_method(ruleTable, "keys", []))
	var _i11 = 0
	while _i11 < _it10.size():
		var rule_2 = _it10[_i11]
		_i11 += 1
		if "!+-*".contains(JS.char_at(rule_2, 0)):
			continue
		var subformat = dex.formats.get_(rule_2)
		if ((JS.truthy(JS.getp(subformat, "onValidateTeam"))) and (JS.call_method(ruleTable, "has", [JS.getp(subformat, "id")]))):
			var _t12 = JS.call_fn(JS.getp(subformat, "onValidateTeam"), self, [team, format, teamHas])
			problems = JS.concat(problems, [(_t12 if JS.truthy(_t12) else [])])
	if JS.truthy(JS.getp(format, "onValidateTeam")):
		var _t13 = JS.call_fn(JS.getp(format, "onValidateTeam"), self, [team, format, teamHas])
		problems = JS.concat(problems, [(_t13 if JS.truthy(_t13) else [])])
	if not (JS.truthy(problems.size())):
		return JS.NULL
	return problems

func getEventOnlyData(species = null, noRecurse = null):
	var dex = self.dex
	var learnset = dex.species.getLearnsetData(JS.getp(species, "id"))
	if not ((null if JS.nullish(learnset) else JS.getp(learnset, "eventOnly"))):
		if noRecurse:
			return JS.NULL
		return self.getEventOnlyData(dex.species.get_(JS.getp(species, "prevo")), true)
	if ((not (JS.truthy(JS.getp(learnset, "eventData")))) and (JS.getp(species, "forme"))):
		return self.getEventOnlyData(dex.species.get_(JS.getp(species, "baseSpecies")), true)
	if not (JS.truthy(JS.getp(learnset, "eventData"))):
		JS.throw_error(JS.error(("Event-only species " + JS.getp(species, "name") + " has no eventData table"), "Error"))
		return null
	return {"species": species, "eventData": JS.getp(learnset, "eventData")}

func getValidationSpecies(set_ = null):
	var dex = self.dex
	var ruleTable = self.ruleTable
	var species = dex.species.get_(JS.getp(set_, "species"))
	var item = dex.items.get_(JS.getp(set_, "item"))
	var ability = dex.abilities.get_(JS.getp(set_, "ability"))
	var outOfBattleSpecies = species
	var tierSpecies = species
	if ((JS.seq(JS.getp(ability, "id"), "battlebond")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]), "greninja"))):
		outOfBattleSpecies = dex.species.get_("greninjabond")
		if JS.call_method(ruleTable, "has", ["obtainableformes"]):
			tierSpecies = outOfBattleSpecies
	if ((JS.seq(JS.getp(ability, "id"), "owntempo")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]), "rockruff"))):
		outOfBattleSpecies = dex.species.get_("rockruffdusk")
		if JS.call_method(ruleTable, "has", ["obtainableformes"]):
			tierSpecies = outOfBattleSpecies
	if JS.call_method(ruleTable, "has", ["obtainableformes"]):
		var canMegaEvo = (((JS.to_num(dex.gen) <= 7)) or (JS.call_method(ruleTable, "has", ["+tag:past"])))
		if (null if JS.nullish(JS.getp(item, "megaStone")) else JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name"))):
			tierSpecies = dex.species.get_(JS.getp(JS.getp(item, "megaStone"), JS.getp(species, "name")))
		elif ((JS.seq(JS.getp(item, "id"), "redorb")) and (JS.seq(JS.getp(species, "id"), "groudon"))):
			tierSpecies = dex.species.get_("Groudon-Primal")
		elif ((JS.seq(JS.getp(item, "id"), "blueorb")) and (JS.seq(JS.getp(species, "id"), "kyogre"))):
			tierSpecies = dex.species.get_("Kyogre-Primal")
		elif ((((((canMegaEvo) and (JS.seq(JS.getp(species, "id"), "rayquaza")))) and (JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), "dragonascent")))) and (not (JS.call_method(ruleTable, "has", ["megarayquazaclause"])))):
			tierSpecies = dex.species.get_("Rayquaza-Mega")
		elif ((JS.seq(JS.getp(item, "id"), "rustedsword")) and (JS.seq(JS.getp(species, "id"), "zacian"))):
			tierSpecies = dex.species.get_("Zacian-Crowned")
		elif ((JS.seq(JS.getp(item, "id"), "rustedshield")) and (JS.seq(JS.getp(species, "id"), "zamazenta"))):
			tierSpecies = dex.species.get_("Zamazenta-Crowned")
	return {"outOfBattleSpecies": outOfBattleSpecies, "tierSpecies": tierSpecies}

func validateSet(set_ = null, teamHas = null):
	var format = self.format
	var dex = self.dex
	var ruleTable = self.ruleTable
	var problems = []
	if not (JS.truthy(set_)):
		return ["This is not a Pokemon."]
	var species = dex.species.get_(JS.getp(set_, "species"))
	JS.setp(set_, "species", JS.getp(species, "name"))
	if ((JS.getp(set_, "species").to_lower().ends_with("-gmax")) and ((not JS.seq(JS.getp(self.format, "id"), "gen8megamax")))):
		JS.setp(set_, "species", JS.str_slice(JS.getp(set_, "species"), 0, -5))
		species = dex.species.get_(JS.getp(set_, "species"))
		if (null if JS.nullish(JS.getp(set_, "name")) else JS.getp(set_, "name").ends_with("-Gmax")):
			JS.setp(set_, "name", JS.getp(species, "baseSpecies"))
		JS.setp(set_, "gigantamax", true)
	if ((JS.getp(set_, "name")) and ((JS.getp(set_, "name").length() > 18))):
		if JS.seq(JS.getp(set_, "name"), JS.getp(set_, "species")):
			JS.setp(set_, "name", JS.getp(species, "baseSpecies"))
		else:
			problems.append((JS.getp(set_, "species") + "'s nickname \"" + JS.getp(set_, "name") + "\" is too long."))
			problems.append((("(It's " + JS.string(JS.getp(set_, "name").length()) + " characters long, but should be 18 or less. ") + "Some characters, like emojis, may count as more than one.)"))
	JS.setp(set_, "name", dex.getName(JS.getp(set_, "name")))
	var item = dex.items.get_(PSUtils.getString(JS.getp(set_, "item")))
	JS.setp(set_, "item", JS.getp(item, "name"))
	var ability = dex.abilities.get_(PSUtils.getString(JS.getp(set_, "ability")))
	JS.setp(set_, "ability", JS.getp(ability, "name"))
	var nature = dex.natures.get_(PSUtils.getString(JS.getp(set_, "nature")))
	JS.setp(set_, "nature", JS.getp(nature, "name"))
	if not ((JS.getp(set_, "moves") is Array)):
		JS.setp(set_, "moves", [])
	JS.setp(set_, "name", (JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(species, "baseSpecies")))
	var name_ = JS.getp(set_, "species")
	if (((not JS.seq(JS.getp(set_, "species"), JS.getp(set_, "name")))) and ((not JS.seq(JS.getp(species, "baseSpecies"), JS.getp(set_, "name"))))):
		name_ = (JS.getp(set_, "name") + " (" + JS.getp(set_, "species") + ")")
	if not (JS.truthy(JS.getp(set_, "level"))):
		JS.setp(set_, "level", ruleTable.defaultLevel)
	var adjustLevel = ruleTable.adjustLevel
	if ((JS.truthy(ruleTable.adjustLevelDown)) and ((JS.to_num(JS.getp(set_, "level")) >= JS.to_num(ruleTable.adjustLevelDown)))):
		adjustLevel = ruleTable.adjustLevelDown
	if ((JS.seq(JS.getp(set_, "level"), adjustLevel)) or (((JS.seq(JS.getp(set_, "level"), 100)) and ((JS.to_num(ruleTable.maxLevel) < 100))))):
		JS.setp(set_, "level", ruleTable.maxLevel)
	if (JS.to_num(JS.getp(set_, "level")) < JS.to_num(ruleTable.minLevel)):
		problems.append((name_ + " (level " + JS.string(JS.getp(set_, "level")) + ") is below the minimum level of " + JS.string(ruleTable.minLevel) + ruleTable.blame("minlevel")))
	if (JS.to_num(JS.getp(set_, "level")) > JS.to_num(ruleTable.maxLevel)):
		problems.append((name_ + " (level " + JS.string(JS.getp(set_, "level")) + ") is above the maximum level of " + JS.string(ruleTable.maxLevel) + ruleTable.blame("maxlevel")))
	var setHas = {}
	if not (JS.truthy(JS.getp(set_, "evs"))):
		JS.setp(set_, "evs", PSTeamValidator.fillStats(JS.NULL, (252 if JS.is_null(ruleTable.evLimit) else 0)))
	if not (JS.truthy(JS.getp(set_, "ivs"))):
		JS.setp(set_, "ivs", PSTeamValidator.fillStats(JS.NULL, 31))
	if JS.call_method(ruleTable, "has", ["obtainableformes"]):
		JS.push(problems, JS.iter(self.validateForme(set_)))
		species = dex.species.get_(JS.getp(set_, "species"))
	var setSources = self.allSources(species)
	var _it1 = JS.iter(ruleTable)
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var rule = JS.getp(_t3, 0)
		_i2 += 1
		if "!+-*".contains(JS.char_at(rule, 0)):
			continue
		var subformat = dex.formats.get_(rule)
		if ((JS.truthy(JS.getp(subformat, "onChangeSet"))) and (JS.call_method(ruleTable, "has", [JS.getp(subformat, "id")]))):
			var _t4 = JS.call_fn(JS.getp(subformat, "onChangeSet"), self, [set_, format, setHas, teamHas])
			problems = JS.concat(problems, [(_t4 if JS.truthy(_t4) else [])])
	if JS.truthy(JS.getp(format, "onChangeSet")):
		var _t5 = JS.call_fn(JS.getp(format, "onChangeSet"), self, [set_, format, setHas, teamHas])
		problems = JS.concat(problems, [(_t5 if JS.truthy(_t5) else [])])
	species = dex.species.get_(JS.getp(set_, "species"))
	item = dex.items.get_(JS.getp(set_, "item"))
	ability = dex.abilities.get_(JS.getp(set_, "ability"))
	if not (JS.includes(["M", "F"], JS.getp(set_, "gender"))):
		JS.setp(set_, "gender", "")
	if (((JS.to_num(self.gen) <= 5)) or (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
		JS.setp(set_, "gender", (JS.getp(species, "gender") if (JS.getp(species, "gender")) else JS.getp(set_, "gender")))
	var _t6 = self.getValidationSpecies(set_)
	var outOfBattleSpecies = JS.getp(_t6, "outOfBattleSpecies")
	var tierSpecies = JS.getp(_t6, "tierSpecies")
	if ((JS.seq(JS.getp(ability, "id"), "battlebond")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]), "greninja"))):
		if JS.call_method(ruleTable, "has", ["obtainablemisc"]):
			if ((JS.getp(set_, "gender")) and ((not (JS.getp(set_, "gender") == "M")))):
				problems.append("Battle Bond Greninja must be male.")
			JS.setp(set_, "gender", "M")
	if ((((JS.seq(JS.getp(species, "id"), "melmetal")) and (JS.getp(set_, "gigantamax")))) and (JS.truthy(JS.getp(self.dex.species.getLearnsetData(JS.getp(species, "id")), "eventData")))):
		setSources.sourcesBefore = 0
		setSources.sources = ["8S0 melmetal"]
	if not (JS.getp(species, "exists")):
		return [("The Pokemon \"" + JS.getp(set_, "species") + "\" does not exist.")]
	if ((JS.truthy(JS.getp(item, "id"))) and (not (JS.getp(item, "exists")))):
		return [("\"" + JS.getp(set_, "item") + "\" is an invalid item.")]
	if ((JS.truthy(JS.getp(ability, "id"))) and (not (JS.getp(ability, "exists")))):
		if (JS.to_num(dex.gen) < 3):
			ability = dex.abilities.get_("")
			JS.setp(set_, "ability", "")
		else:
			return [("\"" + JS.getp(set_, "ability") + "\" is an invalid ability.")]
	if ((JS.truthy(JS.getp(nature, "id"))) and (not (JS.getp(nature, "exists")))):
		if (JS.to_num(dex.gen) < 3):
			nature = dex.natures.get_("")
			JS.setp(set_, "nature", "")
		else:
			problems.append(("\"" + JS.getp(set_, "nature") + "\" is an invalid nature."))
	if (((not (JS.getp(set_, "happiness") == null))) and (JS.is_nan_(JS.getp(set_, "happiness")))):
		problems.append((name_ + " has an invalid happiness value."))
	if JS.getp(set_, "hpType"):
		var type = dex.types.get_(JS.getp(set_, "hpType"))
		if ((not (JS.getp(type, "exists"))) or (JS.includes(["normal", "fairy", "stellar"], JS.getp(type, "id")))):
			problems.append((name_ + "'s Hidden Power type (" + JS.getp(set_, "hpType") + ") is invalid."))
		else:
			JS.setp(set_, "hpType", JS.getp(type, "name"))
	if ((((((JS.seq(self.gen, 9)) and (not (dex.currentMod.begins_with("champions"))))) and (not (JS.call_method(ruleTable, "has", ["terastalclause"]))))) or (JS.call_method(ruleTable, "has", ["bonustypemod"]))):
		var _t7 = (JS.getp(set_, "teraType") if (JS.getp(set_, "teraType")) else JS.getp(species, "requiredTeraType"))
		var teraType = (_t7 if (_t7) else JS.getp(JS.getp(species, "types"), 0))
		var type_2 = dex.types.get_(teraType)
		if ((not (JS.getp(type_2, "exists"))) or (JS.getp(type_2, "isNonstandard"))):
			problems.append((name_ + "'s Terastal type (" + teraType + ") is invalid."))
		elif ((((JS.getp(species, "requiredTeraType")) and ((not JS.seq(JS.getp(species, "requiredTeraType"), JS.getp(type_2, "name")))))) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
			problems.append((JS.getp(species, "name") + "'s Terastal type needs to be " + JS.getp(species, "requiredTeraType") + "."))
		var problem = self.checkTeraType(set_, type_2, setHas)
		if problem:
			problems.append(problem)
		JS.setp(set_, "teraType", JS.getp(type_2, "name"))
	else:
		JS.del(set_, "teraType")
	var problem_2 = self.checkSpecies(set_, species, tierSpecies, setHas)
	if problem_2:
		problems.append(problem_2)
	problem_2 = self.checkItem(set_, item, setHas)
	if problem_2:
		problems.append(problem_2)
	var _it8 = JS.getp(species, "types")
	var _i9 = 0
	while _i9 < _it8.size():
		var typeName = _it8[_i9]
		_i9 += 1
		problem_2 = self.checkType(set_, dex.types.get_(typeName), setHas)
		if problem_2:
			problems.append(problem_2)
	if JS.call_method(ruleTable, "has", ["obtainablemisc"]):
		if ((((JS.seq(dex.gen, 4)) and (JS.seq(JS.getp(item, "id"), "griseousorb")))) and ((not JS.seq(JS.getp(species, "num"), 487)))):
			JS.push(problems, [(JS.getp(set_, "name") + " cannot hold the Griseous Orb."), "(In Gen 4, only Giratina could hold the Griseous Orb)."])
		if (((JS.to_num(dex.gen) <= 1)) or ((dex.currentMod == "gen7letsgo"))):
			if JS.truthy(JS.getp(item, "id")):
				JS.setp(set_, "item", "")
	var rockHeadBasculin = false
	if not (JS.getp(set_, "ability")):
		JS.setp(set_, "ability", "No Ability")
	if JS.call_method(ruleTable, "has", ["obtainableabilities"]):
		if (((JS.to_num(dex.gen) <= 2)) or ((dex.currentMod == "gen7letsgo"))):
			JS.setp(set_, "ability", "No Ability")
		else:
			if ((not (JS.getp(ability, "name"))) or ((JS.getp(ability, "name") == "No Ability"))):
				problems.append((name_ + " needs to have an ability."))
			elif not (JS.includes(JS.values(JS.getp(species, "abilities")), JS.getp(ability, "name"))):
				if JS.seq(JS.getp(JS.getp(tierSpecies, "abilities"), 0), JS.getp(ability, "name")):
					JS.setp(set_, "ability", JS.getp(JS.getp(species, "abilities"), 0))
				else:
					problems.append((name_ + " can't have " + JS.getp(set_, "ability") + "."))
			if JS.seq(JS.getp(ability, "name"), JS.getp(JS.getp(species, "abilities"), "H")):
				setSources.isHidden = true
				var unreleasedHidden = JS.getp(species, "unreleasedHidden")
				if ((JS.seq(unreleasedHidden, "Past")) and ((JS.to_num(self.minSourceGen) < JS.to_num(dex.gen)))):
					unreleasedHidden = false
				if ((unreleasedHidden) and (JS.call_method(ruleTable, "has", ["-unreleased"]))):
					problems.append((name_ + "'s Hidden Ability is unreleased."))
				elif ((((JS.seq(dex.gen, 7)) and (JS.includes(["entei", "suicune", "raikou"], JS.getp(species, "id"))))) and ((JS.to_num(self.minSourceGen) > 1))):
					problems.append((name_ + "'s Hidden Ability is only available from Virtual Console, which is not allowed in this format."))
				elif ((((JS.seq(dex.gen, 6)) and ((JS.getp(ability, "name") == "Symbiosis")))) and (((JS.getp(set_, "species").ends_with("Orange")) or (JS.getp(set_, "species").ends_with("White"))))):
					problems.append((name_ + "'s Hidden Ability is unreleased for the Orange and White forms."))
				elif ((((JS.seq(dex.gen, 5)) and ((JS.to_num(JS.getp(set_, "level")) < 10)))) and (((JS.getp(species, "maleOnlyHidden")) or ((JS.getp(species, "gender") == "N"))))):
					problems.append((name_ + " must be at least level 10 to have a Hidden Ability."))
				if JS.getp(species, "maleOnlyHidden"):
					if ((JS.getp(set_, "gender")) and ((not (JS.getp(set_, "gender") == "M")))):
						problems.append((name_ + " must be male to have a Hidden Ability."))
					JS.setp(set_, "gender", "M")
					setSources.sources = ["5D"]
			else:
				setSources.isHidden = false
			if (((((dex.currentMod == "gen5bw1")) and (JS.seq(JS.getp(species, "id"), "basculinbluestriped")))) and ((JS.getp(set_, "ability") == "Rock Head"))):
				var eventData = {"generation": 5, "level": 25, "gender": "M", "ivs": {"hp": 20, "atk": 31, "def": 20, "spa": 20, "spd": 20, "spe": 20}, "nature": "Adamant"}
				var eventProblems = self.validateEvent(set_, setSources, eventData, species, " to have Rock Head", "from an in-game trade")
				if JS.truthy(eventProblems):
					JS.push(problems, JS.iter(eventProblems))
				rockHeadBasculin = true
	ability = dex.abilities.get_(JS.getp(set_, "ability"))
	problem_2 = self.checkAbility(set_, ability, setHas)
	if problem_2:
		problems.append(problem_2)
	if (JS.to_num(dex.gen) <= 2):
		JS.setp(set_, "nature", "")
	elif not (JS.getp(set_, "nature")):
		JS.setp(set_, "nature", "Serious")
	nature = dex.natures.get_(JS.getp(set_, "nature"))
	problem_2 = self.checkNature(set_, nature, setHas)
	if problem_2:
		problems.append(problem_2)
	if ((JS.getp(set_, "shiny")) and (JS.seq(dex.gen, 1))):
		JS.setp(set_, "shiny", false)
	if ((JS.truthy(JS.getp(set_, "moves"))) and ((JS.getp(set_, "moves") is Array))):
		var _f10 = func(val = null):
			return val
		JS.setp(set_, "moves", JS.filter(JS.getp(set_, "moves"), _f10))
	if not (JS.truthy((null if JS.nullish(JS.getp(set_, "moves")) else JS.getp(set_, "moves").size()))):
		problems.append((name_ + " has no moves (it must have at least one to be usable)."))
		JS.setp(set_, "moves", [])
	if (JS.getp(set_, "moves").size() > JS.to_num(ruleTable.maxMoveCount)):
		problems.append((name_ + " has " + JS.string(JS.getp(set_, "moves").size()) + " moves, which is more than the limit of " + JS.string(ruleTable.maxMoveCount) + "."))
		return problems
	var pokemonGoProblems = self.validatePokemonGo(outOfBattleSpecies, set_, setSources)
	if ruleTable.isBanned("nonexistent"):
		JS.push(problems, JS.iter(self.validateStats(set_, species, setSources, pokemonGoProblems)))
	var moveLegalityWhitelist = {}
	var _it11 = JS.getp(set_, "moves")
	var _i12 = 0
	while _i12 < _it11.size():
		var moveName = _it11[_i12]
		_i12 += 1
		if not (moveName):
			continue
		var move = dex.moves.get_(PSUtils.getString(moveName))
		if not (JS.getp(move, "exists")):
			return [("\"" + JS.getp(move, "name") + "\" is an invalid move.")]
		problem_2 = self.checkMove(set_, move, setHas)
		if problem_2:
			var allowedByOM = null
			if ((problem_2.contains("hacking or glitches")) and (JS.call_method(ruleTable, "has", ["omunobtainablemoves"]))):
				problem_2 = (name_ + "'s " + problem_2)
				allowedByOM = (not self.omCheckCanLearn(move, outOfBattleSpecies, setSources, set_, problem_2))
			if not (allowedByOM):
				problems.append(problem_2)
			else:
				JS.setp(moveLegalityWhitelist, JS.getp(move, "id"), true)
	var learnsetSpecies = dex.species.getLearnsetData(JS.getp(outOfBattleSpecies, "id"))
	var isFromRBYEncounter = false
	if ((((JS.seq(self.gen, 1)) and (JS.call_method(ruleTable, "has", ["obtainablemisc"])))) and (not (JS.call_method(self.ruleTable, "has", ["allowtradeback"])))):
		var lowestEncounterLevel = null
		var _it13 = (JS.getp(learnsetSpecies, "encounters") if JS.truthy(JS.getp(learnsetSpecies, "encounters")) else [])
		var _i14 = 0
		while _i14 < _it13.size():
			var encounter = _it13[_i14]
			_i14 += 1
			if (not JS.seq(JS.getp(encounter, "generation"), 1)):
				continue
			if not (JS.truthy(JS.getp(encounter, "level"))):
				continue
			if ((JS.truthy(lowestEncounterLevel)) and ((JS.to_num(JS.getp(encounter, "level")) > lowestEncounterLevel))):
				continue
			lowestEncounterLevel = JS.getp(encounter, "level")
		if JS.truthy(lowestEncounterLevel):
			if (JS.to_num(JS.getp(set_, "level")) < lowestEncounterLevel):
				problems.append((name_ + " is not obtainable at levels below " + JS.string(lowestEncounterLevel) + " in Gen 1."))
			isFromRBYEncounter = true
	var isUnderleveled = null
	var requiredLevel = null
	if ((not (isFromRBYEncounter)) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
		var evoSpecies = species
		while JS.getp(evoSpecies, "prevo"):
			if ((JS.truthy(JS.getp(evoSpecies, "evoLevel"))) and ((JS.to_num(JS.getp(set_, "level")) < JS.to_num(JS.getp(evoSpecies, "evoLevel"))))):
				isUnderleveled = JS.getp(evoSpecies, "name")
				requiredLevel = JS.getp(evoSpecies, "evoLevel")
				break
			evoSpecies = dex.species.get_(JS.getp(evoSpecies, "prevo"))
	var moveProblems = null
	if JS.call_method(ruleTable, "has", ["obtainablemoves"]):
		moveProblems = self.validateMoves(outOfBattleSpecies, JS.getp(set_, "moves"), setSources, set_, name_, moveLegalityWhitelist)
		JS.push(problems, JS.iter(moveProblems))
		var incompatibleMoves = setSources.goIncompatibleMoves
		if ((JS.truthy(pokemonGoProblems)) and (JS.truthy(incompatibleMoves))):
			if JS.truthy((null if JS.nullish(incompatibleMoves) else incompatibleMoves.size())):
				pokemonGoProblems.append(((name_ + "'s move" + ("" if JS.seq(incompatibleMoves.size(), 1) else "s") + " " + JS.join(incompatibleMoves, ", ") + " ") + (("is" if JS.seq(incompatibleMoves.size(), 1) else "are") + " incompatible with a Pokemon GO origin.")))
			else:
				pokemonGoProblems.append((name_ + " has moves which are incompatible with a Pokemon GO origin."))
	var eventOnlyData = null
	if ((((not (JS.truthy(setSources.sourcesBefore))) and (JS.truthy(setSources.sources.size())))) or (isUnderleveled)):
		var checkGoLegality = false
		var skippedEggSource = true
		var legalSources = []
		if ((isUnderleveled) and (not (JS.truthy(setSources.sources.size())))):
			var evoSpecies_2 = species
			while JS.getp(evoSpecies_2, "prevo"):
				var eventData_2 = JS.getp(dex.species.getLearnsetData(JS.getp(evoSpecies_2, "id")), "eventData")
				if JS.truthy(eventData_2):
					var eventIndex = 0
					while (eventIndex < eventData_2.size()):
						var eventLevel = JS.getp(JS.getp(eventData_2, eventIndex), "level")
						if ((JS.truthy(eventLevel)) and ((JS.to_num(JS.getp(set_, "level")) >= eventLevel))):
							setSources.sources.append((JS.string(JS.getp(JS.getp(eventData_2, eventIndex), "generation")) + "S" + JS.string(eventIndex) + " " + JS.string(JS.getp(evoSpecies_2, "id"))))
						eventIndex = eventIndex + 1
				if JS.seq(JS.getp(evoSpecies_2, "name"), isUnderleveled):
					break
				evoSpecies_2 = dex.species.get_(JS.getp(evoSpecies_2, "prevo"))
		else:
			checkGoLegality = true
		var _it15 = setSources.sources
		var _i16 = 0
		while _i16 < _it15.size():
			var source = _it15[_i16]
			_i16 += 1
			if isUnderleveled:
				if (JS.char_at(source, 1) == "S"):
					var eventSpecies = JS.getp(dex.species.get_(JS.substr(source, 3)), "baseSpecies")
					var underleveledSpecies = JS.getp(dex.species.get_(isUnderleveled), "baseSpecies")
					if (((not JS.seq(eventSpecies, JS.getp(species, "baseSpecies")))) and ((not JS.seq(eventSpecies, underleveledSpecies)))):
						continue
				elif (not (source == "8V")):
					continue
			if ((JS.includes(["2E", "3E"], JS.substr(source, 0, 2))) and ((JS.to_num(JS.getp(set_, "level")) < 5))):
				continue
			skippedEggSource = false
			if self.validateSource(set_, source, setSources, outOfBattleSpecies):
				continue
			legalSources.append(source)
		if ((checkGoLegality) and (not (JS.includes(legalSources, "8V")))):
			setSources.isFromPokemonGo = false
		if (((((not JS.seq(setSources.isFromPokemonGo, false))) and (JS.truthy(pokemonGoProblems)))) and (not (JS.truthy(pokemonGoProblems.size())))):
			if not (JS.truthy(legalSources.size())):
				setSources.isFromPokemonGo = true
			if not (JS.includes(legalSources, "8V")):
				legalSources.append("8V")
		if JS.truthy(legalSources.size()):
			setSources.sources = legalSources
		elif isUnderleveled:
			problems.append((name_ + " must be at least level " + JS.string(requiredLevel) + " to be evolved."))
			var _f17 = func(source_2 = null):
				return (JS.char_at(source_2, 1) == "S")
			var firstEventSource = JS.find(setSources.sources, _f17)
			if firstEventSource:
				var eventProblems_2 = self.validateSource(set_, firstEventSource, setSources, outOfBattleSpecies, " to be underleveled")
				if JS.truthy(eventProblems_2):
					JS.push(problems, JS.iter(eventProblems_2))
			if JS.truthy((null if JS.nullish(pokemonGoProblems) else JS.getp(pokemonGoProblems, "length"))):
				problems.append("It failed to validate as a Pokemon from Pokemon GO because:")
				var _it18 = pokemonGoProblems
				var _i19 = 0
				while _i19 < _it18.size():
					var pokemonGoProblem = _it18[_i19]
					_i19 += 1
					problems.append(pokemonGoProblem)
		else:
			var nonEggSource = JS.NULL
			var _it20 = setSources.sources
			var _i21 = 0
			while _i21 < _it20.size():
				var source_3 = _it20[_i21]
				_i21 += 1
				if (not (JS.char_at(source_3, 1) == "E")):
					nonEggSource = source_3
					break
			if not (nonEggSource):
				if skippedEggSource:
					problems.append((name_ + " is from a Gen 2 or 3 egg, which cannot be obtained at levels below 5."))
				else:
					problems.append((name_ + " can't get its egg move combination (" + JS.join(setSources.limitedEggMoves, ", ") + ") from any possible father."))
					problems.append("(Is this incorrect? If so, post the chainbreeding instructions in Bug Reports)")
			else:
				if ((((JS.seq(JS.getp(species, "id"), "mew")) and (JS.truthy(pokemonGoProblems)))) and (not (JS.truthy(pokemonGoProblems.size())))):
					setSources.isFromPokemonGo = true
				else:
					if (setSources.sources.size() > 1):
						problems.append((name_ + " has an event-exclusive move that it doesn't qualify for (only one of several ways to get the move will be listed):"))
					var eventProblems_3 = self.validateSource(set_, nonEggSource, setSources, outOfBattleSpecies, " because it has a move only available")
					if JS.truthy(eventProblems_3):
						JS.push(problems, JS.iter(eventProblems_3))
					if ((JS.seq(JS.getp(species, "id"), "mew")) and (JS.truthy((null if JS.nullish(pokemonGoProblems) else JS.getp(pokemonGoProblems, "length"))))):
						problems.append("Additionally, it failed to validate as a Pokemon from Pokemon GO because:")
						var _it22 = pokemonGoProblems
						var _i23 = 0
						while _i23 < _it22.size():
							var pokemonGoProblem_2 = _it22[_i23]
							_i23 += 1
							problems.append(pokemonGoProblem_2)
	else:
		var _t24 = (JS.call_method(ruleTable, "has", ["obtainablemisc"]))
		if _t24:
			eventOnlyData = self.getEventOnlyData(outOfBattleSpecies)
			_t24 = JS.truthy(eventOnlyData)
		if _t24:
			var eventSpecies_2 = JS.getp(eventOnlyData, "species")
			var eventData_3 = JS.getp(eventOnlyData, "eventData")
			if ((JS.call_method(ruleTable, "has", ["fullarceusclause"])) and ((JS.getp(eventSpecies_2, "baseSpecies") == "Arceus"))):
				eventData_3 = ([] + JS.iter(eventData_3) + [{"generation": 4, "level": 80, "moves": ["refresh", "futuresight", "recover", "hyperbeam"]}])
			var legal = false
			var _it25 = eventData_3
			var _i26 = 0
			while _i26 < _it25.size():
				var event = _it25[_i26]
				_i26 += 1
				if self.validateEvent(set_, setSources, event, eventSpecies_2):
					continue
				setSources.eventOnlyMinSourceGen = JS.getp(event, "generation")
				legal = true
				break
			if ((((((not (legal)) and ((JS.to_num(JS.getp(species, "gen")) <= 2)))) and ((JS.to_num(dex.gen) >= 7)))) and (not (self.validateSource(set_, "7V", setSources, species)))):
				legal = true
			if not (legal):
				if ((not (JS.truthy(pokemonGoProblems))) or (JS.truthy((null if JS.nullish(pokemonGoProblems) else pokemonGoProblems.size())))):
					if JS.seq(eventData_3.size(), 1):
						problems.append((JS.getp(species, "name") + " is only obtainable from an event - it needs to match its event:"))
					else:
						problems.append((JS.getp(species, "name") + " is only obtainable from events - it needs to match one of its events:"))
					var _it27 = JS.iter(JS.entries_of(eventData_3))
					var _i28 = 0
					while _i28 < _it27.size():
						var _t29 = _it27[_i28]
						var i = JS.getp(_t29, 0)
						var event_2 = JS.getp(_t29, 1)
						_i28 += 1
						if (((JS.to_num(JS.getp(event_2, "generation")) <= JS.to_num(dex.gen))) and ((((JS.to_num(JS.getp(event_2, "generation")) >= JS.to_num(self.minSourceGen))) or ((JS.to_num(dex.gen) > 8))))):
							var eventInfo = event_2
							var eventNum = (i + 1)
							var eventName = ((" #" + JS.string(eventNum)) if (eventData_3.size() > 1) else "")
							var eventProblems_4 = self.validateEvent(set_, setSources, eventInfo, eventSpecies_2, " to be", ("from its event" + eventName))
							if JS.truthy(eventProblems_4):
								JS.push(problems, JS.iter(eventProblems_4))
					if JS.truthy((null if JS.nullish(pokemonGoProblems) else JS.getp(pokemonGoProblems, "length"))):
						problems.append("Additionally, it failed to validate as a Pokemon from Pokemon GO because:")
						var _it30 = pokemonGoProblems
						var _i31 = 0
						while _i31 < _it30.size():
							var pokemonGoProblem_3 = _it30[_i31]
							_i31 += 1
							problems.append(pokemonGoProblem_3)
				else:
					setSources.isFromPokemonGo = true
	var pokemonGoOnlySpecies = ["meltan", "melmetal", "gimmighoulroaming"]
	if ((JS.call_method(ruleTable, "has", ["obtainablemisc"])) and (JS.includes(pokemonGoOnlySpecies, JS.getp(species, "id")))):
		if JS.truthy((null if JS.nullish(pokemonGoProblems) else JS.getp(pokemonGoProblems, "length"))):
			problems.append((name_ + " is only obtainable from Pokemon GO, and failed to validate because:"))
			var _it32 = pokemonGoProblems
			var _i33 = 0
			while _i33 < _it32.size():
				var pokemonGoProblem_4 = _it32[_i33]
				_i33 += 1
				problems.append(pokemonGoProblem_4)
	if JS.call_method(ruleTable, "has", ["obtainablemoves"]):
		if ((((((JS.seq(JS.getp(species, "id"), "keldeo")) and (JS.includes(JS.getp(set_, "moves"), "secretsword")))) and ((JS.to_num(self.minSourceGen) > 5)))) and ((JS.to_num(dex.gen) <= 7))):
			problems.append((name_ + " has Secret Sword, which is only compatible with Keldeo-Ordinary obtained from Gen 5."))
		var requiresGen3Source = (setSources.maxSourceGen() <= 3)
		if ((((((requiresGen3Source) and (JS.seq(JS.getp(dex.abilities.get_(JS.getp(set_, "ability")), "gen"), 4)))) and (not (JS.getp(species, "prevo"))))) and ((JS.to_num(dex.gen) <= 5))):
			problems.append((name_ + " has a Gen 4 ability and isn't evolved - it can't use moves from Gen 3."))
		var canUseAbilityPatch = (((JS.to_num(dex.gen) >= 8)) and ((not (JS.getp(format, "mod") == "gen8dlc1"))))
		if ((((setSources.isHidden) and (not (canUseAbilityPatch)))) and ((setSources.maxSourceGen() < 5))):
			problems.append((name_ + " has a Hidden Ability - it can't use moves from before Gen 5."))
		var _f34 = func(source_4 = null):
			return (JS.char_at(source_4, 1) == "E")
		if ((((((((JS.getp(species, "maleOnlyHidden")) and (setSources.isHidden))) or (rockHeadBasculin))) and ((JS.to_num(setSources.sourcesBefore) < 5)))) and (JS.every(setSources.sources, _f34))):
			problems.append((name_ + " has an unbreedable Hidden Ability - it can't use egg moves."))
	if JS.truthy(teamHas):
		for _k35 in JS.keys(setHas):
			var i_2 = _k35
			if JS.has_key(teamHas, i_2):
				JS.setp(teamHas, i_2, JS.to_num(JS.getp(teamHas, i_2)) + 1)
			else:
				JS.setp(teamHas, i_2, 1)
	var _it36 = JS.iter(ruleTable.complexBans.values())
	var _i37 = 0
	while _i37 < _it36.size():
		var _t38 = _it36[_i37]
		var rule_2 = JS.getp(_t38, 0)
		var source_5 = JS.getp(_t38, 1)
		var limit = JS.getp(_t38, 2)
		var bans = JS.getp(_t38, 3)
		_i37 += 1
		var count = 0
		var _it39 = bans
		var _i40 = 0
		while _i40 < _it39.size():
			var ban = _it39[_i40]
			_i40 += 1
			if JS.getp(setHas, ban):
				count = count + 1
		if ((JS.truthy(limit)) and ((count > limit))):
			var clause = ((" by " + source_5) if source_5 else "")
			problems.append((name_ + " is limited to " + JS.string(limit) + " of " + rule_2 + clause + "."))
		elif ((not (JS.truthy(limit))) and ((count >= bans.size()))):
			var clause_2 = ((" by " + source_5) if source_5 else "")
			if (source_5 == "Obtainable Moves"):
				problems.append((name_ + " has the combination of " + rule_2 + ", which is impossible to obtain legitimately."))
			else:
				problems.append((name_ + " has the combination of " + rule_2 + ", which is banned" + clause_2 + "."))
	var _it41 = JS.iter(ruleTable)
	var _i42 = 0
	while _i42 < _it41.size():
		var _t43 = _it41[_i42]
		var rule_3 = JS.getp(_t43, 0)
		_i42 += 1
		if "!+-*".contains(JS.char_at(rule_3, 0)):
			continue
		var subformat_2 = dex.formats.get_(rule_3)
		if ((JS.truthy(JS.getp(subformat_2, "onValidateSet"))) and (JS.call_method(ruleTable, "has", [JS.getp(subformat_2, "id")]))):
			var _t44 = JS.call_fn(JS.getp(subformat_2, "onValidateSet"), self, [set_, format, setHas, teamHas])
			problems = JS.concat(problems, [(_t44 if JS.truthy(_t44) else [])])
	if JS.truthy(JS.getp(format, "onValidateSet")):
		var _t45 = JS.call_fn(JS.getp(format, "onValidateSet"), self, [set_, format, setHas, teamHas])
		problems = JS.concat(problems, [(_t45 if JS.truthy(_t45) else [])])
	var nameSpecies = dex.species.get_(JS.getp(set_, "name"))
	if ((JS.getp(nameSpecies, "exists")) and (JS.seq(JS.getp(nameSpecies, "name").to_lower(), JS.getp(set_, "name").to_lower()))):
		if JS.seq(JS.getp(nameSpecies, "baseSpecies"), JS.getp(species, "baseSpecies")):
			JS.setp(set_, "name", JS.getp(species, "baseSpecies"))
		elif (((((not JS.seq(JS.getp(nameSpecies, "name"), JS.getp(species, "name")))) and ((not JS.seq(JS.getp(nameSpecies, "name"), JS.getp(species, "baseSpecies")))))) and (JS.call_method(ruleTable, "has", ["nicknameclause"]))):
			problems.append((name_ + " must not be nicknamed a different Pokémon species than what it actually is."))
	if not (JS.truthy(problems.size())):
		if (((JS.to_num(self.gen) > 5)) and (not (JS.call_method(ruleTable, "has", ["obtainablemisc"])))):
			if not (JS.getp(set_, "gender")):
				JS.setp(set_, "gender", "N")
		if JS.truthy(adjustLevel):
			JS.setp(set_, "level", adjustLevel)
		return JS.NULL
	return problems

func validateStats(set_ = null, species = null, setSources = null, pokemonGoProblems = null):
	var ruleTable = self.ruleTable
	var dex = self.dex
	var allowAVs = (not JS.call_method(ruleTable, "has", ["lgpenormalrules"]))
	var useStatPoints = dex.currentMod.begins_with("champions")
	var evLimit = ruleTable.evLimit
	var canBottleCap = (((JS.to_num(dex.gen) >= 7)) and ((((JS.to_num(JS.getp(set_, "level")) >= JS.to_num(((100 if (JS.to_num(dex.gen) < 9) else 50))))) or (not (JS.call_method(ruleTable, "has", ["obtainablemisc"]))))))
	if not (JS.truthy(JS.getp(set_, "evs"))):
		JS.setp(set_, "evs", PSTeamValidator.fillStats(JS.NULL, (252 if JS.is_null(evLimit) else 0)))
	if not (JS.truthy(JS.getp(set_, "ivs"))):
		JS.setp(set_, "ivs", PSTeamValidator.fillStats(JS.NULL, 31))
	var problems = []
	var name_ = (JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species"))
	var _f1 = func(stat = null):
		return JS.seq(stat, 31)
	var maxedIVs = JS.every(JS.values(JS.getp(set_, "ivs")), _f1)
	if ((useStatPoints) and (not (maxedIVs))):
		problems.append((name_ + "'s IVs are not maxed out, but this format requires all IVs to be 31."))
	var _it2 = JS.getp(set_, "moves")
	var _i3 = 0
	while _i3 < _it2.size():
		var moveName = _it2[_i3]
		_i3 += 1
		var move = dex.moves.get_(moveName)
		if ((JS.seq(JS.getp(move, "id"), "hiddenpower")) and ((not (JS.getp(move, "type") == "Normal")))):
			if not (JS.getp(set_, "hpType")):
				JS.setp(set_, "hpType", JS.getp(move, "type"))
			elif (((not JS.seq(JS.getp(set_, "hpType"), JS.getp(move, "type")))) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
				problems.append((name_ + "'s Hidden Power type " + JS.getp(set_, "hpType") + " is incompatible with Hidden Power " + JS.getp(move, "type")))
	if ((((JS.getp(set_, "hpType")) and (maxedIVs))) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
		if (JS.to_num(dex.gen) <= 2):
			var HPdvs = JS.getp(dex.types.get_(JS.getp(set_, "hpType")), "HPdvs")
			JS.setp(set_, "ivs", {"hp": 30, "atk": 30, "def": 30, "spa": 30, "spd": 30, "spe": 30})
			var statName = null
			for _k4 in JS.keys(HPdvs):
				statName = _k4
				JS.setp(JS.getp(set_, "ivs"), statName, (JS.to_num(JS.getp(HPdvs, statName)) * 2))
			JS.setp(JS.getp(set_, "ivs"), "hp", -1)
		elif not (canBottleCap):
			JS.setp(set_, "ivs", PSTeamValidator.fillStats(JS.getp(dex.types.get_(JS.getp(set_, "hpType")), "HPivs"), 31))
	var _f5 = func(m = null):
		return JS.seq(JS.getp(dex.moves.get_(m), "id"), "hiddenpower")
	if ((not (JS.getp(set_, "hpType"))) and (JS.some(JS.getp(set_, "moves"), _f5))):
		JS.setp(set_, "hpType", JS.getp(dex.getHiddenPower(JS.getp(set_, "ivs")), "type"))
	var cantBreedNorEvolve = ((((((JS.getp(JS.getp(species, "eggGroups"), 0) == "Undiscovered")) and (not (JS.getp(species, "prevo"))))) and (not (JS.getp(species, "nfe")))))
	var isLegendary = ((((((cantBreedNorEvolve) and (not (JS.includes(JS.getp(species, "tags"), "Paradox"))))) and (not (JS.includes(["Pikachu", "Unown", "Dracozolt", "Arctozolt", "Dracovish", "Arctovish", "Gouging Fire", "Raging Bolt", "Iron Boulder", "Iron Crown", "Terapagos"], JS.getp(species, "baseSpecies")))))) or (JS.includes(["Manaphy", "Cosmog", "Cosmoem", "Solgaleo", "Lunala"], JS.getp(species, "baseSpecies"))))
	var diancieException = (((JS.getp(species, "name") == "Diancie")) and (not (JS.getp(set_, "shiny"))))
	var has3PerfectIVs = (((((setSources.minSourceGen() >= 6)) and (isLegendary))) and (not (diancieException)))
	if ((JS.seq(JS.getp(set_, "hpType"), "Fighting")) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
		if has3PerfectIVs:
			problems.append((name_ + " must not have Hidden Power Fighting because it starts with 3 perfect IVs because it's a Gen 6+ legendary."))
	if ((has3PerfectIVs) and (JS.call_method(ruleTable, "has", ["obtainablemisc"]))):
		var perfectIVs = 0
		for _k6 in JS.keys(JS.getp(set_, "ivs")):
			var stat_2 = _k6
			if (JS.to_num(JS.getp(JS.getp(set_, "ivs"), stat_2)) >= 31):
				perfectIVs = perfectIVs + 1
		if (perfectIVs < 3):
			if ((not (JS.truthy(pokemonGoProblems))) or (JS.truthy((null if JS.nullish(pokemonGoProblems) else pokemonGoProblems.size())))):
				var reason = (((" and this format requires Gen " + JS.string(dex.gen) + " Pokémon") if JS.seq(self.minSourceGen, 6) else " in Gen 6 or later"))
				problems.append((name_ + " must have at least three perfect IVs because it's a legendary" + reason + "."))
				if JS.truthy((null if JS.nullish(pokemonGoProblems) else JS.getp(pokemonGoProblems, "length"))):
					problems.append("Additionally, it failed to validate as a Pokemon from Pokemon GO because:")
					var _it7 = pokemonGoProblems
					var _i8 = 0
					while _i8 < _it7.size():
						var pokemonGoProblem = _it7[_i8]
						_i8 += 1
						problems.append(pokemonGoProblem)
			else:
				setSources.isFromPokemonGo = true
	if ((JS.getp(set_, "hpType")) and (not (canBottleCap))):
		var ivHpType = JS.getp(dex.getHiddenPower(JS.getp(set_, "ivs")), "type")
		if (not JS.seq(JS.getp(set_, "hpType"), ivHpType)):
			problems.append((name_ + " has Hidden Power " + JS.getp(set_, "hpType") + ", but its IVs are for Hidden Power " + ivHpType + "."))
	elif JS.getp(set_, "hpType"):
		if not (self.possibleBottleCapHpType(JS.getp(set_, "hpType"), JS.getp(set_, "ivs"))):
			problems.append((name_ + " has Hidden Power " + JS.getp(set_, "hpType") + ", but its IVs don't allow this even with (Bottle Cap) Hyper Training."))
	if (JS.to_num(dex.gen) <= 2):
		var ivs = JS.getp(set_, "ivs")
		var atkDV = JS.floor_(JS.div(JS.getp(ivs, "atk"), 2))
		var defDV = JS.floor_(JS.div(JS.getp(ivs, "def"), 2))
		var speDV = JS.floor_(JS.div(JS.getp(ivs, "spe"), 2))
		var spcDV = JS.floor_(JS.div(JS.getp(ivs, "spa"), 2))
		var expectedHpDV = (((((JS.mod(atkDV, 2)) * 8) + ((JS.mod(defDV, 2)) * 4)) + ((JS.mod(speDV, 2)) * 2)) + (JS.mod(spcDV, 2)))
		if JS.seq(JS.getp(ivs, "hp"), -1):
			JS.setp(ivs, "hp", (expectedHpDV * 2))
		var hpDV = JS.floor_(JS.div(JS.getp(ivs, "hp"), 2))
		if (not JS.seq(expectedHpDV, hpDV)):
			problems.append((name_ + " has an HP DV of " + JS.string(hpDV) + ", but its Atk, Def, Spe, and Spc DVs give it an HP DV of " + JS.string(expectedHpDV) + "."))
		if (not JS.seq(JS.getp(ivs, "spa"), JS.getp(ivs, "spd"))):
			if JS.seq(dex.gen, 2):
				problems.append((name_ + " has different SpA and SpD DVs, which is not possible in Gen 2."))
			else:
				JS.setp(ivs, "spd", JS.getp(ivs, "spa"))
		if (((JS.to_num(dex.gen) > 1)) and (not (JS.getp(species, "gender")))):
			var genderThreshold = (JS.getp(JS.getp(species, "genderRatio"), "F") * 16)
			var expectedGender = (("M" if (atkDV >= genderThreshold) else "F"))
			if ((JS.getp(set_, "gender")) and ((not JS.seq(JS.getp(set_, "gender"), expectedGender)))):
				problems.append((name_ + " is " + JS.getp(set_, "gender") + ", but it has an Atk DV of " + JS.string(atkDV) + ", which makes its gender " + expectedGender + "."))
			else:
				JS.setp(set_, "gender", expectedGender)
		if (((((((JS.getp(set_, "species") == "Marowak")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(set_, "item")]), "thickclub")))) and (JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), "swordsdance")))) and (JS.seq(JS.getp(set_, "level"), 100))):
			JS.setp(JS.getp(set_, "ivs"), "atk", (JS.floor_(JS.div(JS.getp(JS.getp(set_, "ivs"), "atk"), 2)) * 2))
			if (((JS.to_num(JS.getp(JS.getp(set_, "evs"), "atk")) > 0)) and ((JS.to_num(JS.getp(JS.getp(set_, "evs"), "atk")) <= 255))):
				JS.setp(JS.getp(set_, "evs"), "atk", JS.min_(JS.getp(JS.getp(set_, "evs"), "atk"), ((4 * ((90 - JS.getp(JS.getp(set_, "ivs"), "atk")))) + JS.mod(JS.getp(JS.getp(set_, "evs"), "atk"), 4))))
		if (JS.to_num(dex.gen) > 1):
			var expectedShiny = (not not (((((((JS.seq(defDV, 10)) and (JS.seq(speDV, 10)))) and (JS.seq(spcDV, 10)))) and ((JS.mod(atkDV, 4) >= 2)))))
			if ((expectedShiny) and (not (JS.getp(set_, "shiny")))):
				problems.append((name_ + " is not shiny, which does not match its DVs."))
			elif ((not (expectedShiny)) and (JS.getp(set_, "shiny"))):
				problems.append((name_ + " is shiny, which does not match its DVs (its DVs must all be 10, except Atk which must be 2, 3, 6, 7, 10, 11, 14, or 15)."))
		JS.setp(set_, "nature", "Serious")
	for _k9 in JS.keys(JS.getp(set_, "evs")):
		var stat_3 = _k9
		if (JS.to_num(JS.getp(JS.getp(set_, "evs"), stat_3)) < 0):
			var statValue = ("Awakening Values" if allowAVs else ("Stat Points" if useStatPoints else "EVs"))
			problems.append((name_ + " has less than 0 " + statValue + " in " + JS.getp(PSDexMod.Dex.stats.names, stat_3) + "."))
	if (dex.currentMod == "gen7letsgo"):
		for _k10 in JS.keys(JS.getp(set_, "evs")):
			var stat_4 = _k10
			if (((JS.to_num(JS.getp(JS.getp(set_, "evs"), stat_4)) > 0)) and (not (allowAVs))):
				problems.append((name_ + " has Awakening Values but this format doesn't allow them."))
				break
			elif (JS.to_num(JS.getp(JS.getp(set_, "evs"), stat_4)) > 200):
				problems.append((name_ + " has more than 200 Awakening Values in " + JS.getp(PSDexMod.Dex.stats.names, stat_4) + "."))
	elif useStatPoints:
		for _k11 in JS.keys(JS.getp(set_, "evs")):
			var stat_5 = _k11
			if (JS.to_num(JS.getp(JS.getp(set_, "evs"), stat_5)) > 32):
				problems.append((name_ + " has more than 32 Stat Points in " + JS.getp(PSDexMod.Dex.stats.names, stat_5) + "."))
	else:
		for _k12 in JS.keys(JS.getp(set_, "evs")):
			var stat_6 = _k12
			if (JS.to_num(JS.getp(JS.getp(set_, "evs"), stat_6)) > 255):
				problems.append((name_ + " has more than 255 EVs in " + JS.getp(PSDexMod.Dex.stats.names, stat_6) + "."))
		if (JS.to_num(dex.gen) <= 2):
			if (not JS.seq(JS.getp(JS.getp(set_, "evs"), "spa"), JS.getp(JS.getp(set_, "evs"), "spd"))):
				if JS.seq(dex.gen, 2):
					problems.append((name_ + " has different SpA and SpD EVs, which is not possible in Gen 2."))
				else:
					JS.setp(JS.getp(set_, "evs"), "spd", JS.getp(JS.getp(set_, "evs"), "spa"))
	var totalEV = 0
	for _k13 in JS.keys(JS.getp(set_, "evs")):
		var stat_7 = _k13
		totalEV = totalEV + JS.getp(JS.getp(set_, "evs"), stat_7)
	if not (JS.getp(self.format, "debug")):
		if (((((JS.to_num(JS.getp(set_, "level")) > 1)) and ((not JS.seq(evLimit, 0))))) and (JS.seq(totalEV, 0))):
			if useStatPoints:
				if (JS.getp(set_, "nature") == "Serious"):
					problems.append((name_ + " has exactly 0 Stat Points - did you forget to invest it? (If this was intentional, change your Nature to a different neutral Nature, which won't change its stats but will tell us that it wasn't a mistake)."))
			else:
				problems.append((name_ + " has exactly 0 EVs - did you forget to EV it? (If this was intentional, add exactly 1 to one of your EVs, which won't change its stats but will tell us that it wasn't a mistake)."))
		elif ((not (JS.includes([508, 510], evLimit))) and (JS.includes([508, 510], totalEV))):
			problems.append((name_ + " has exactly " + JS.string(totalEV) + " EVs, but this format does not restrict you to 510 EVs (If this was intentional, add exactly 1 to one of your EVs, which won't change its stats but will tell us that it wasn't a mistake)."))
		if ((((((((JS.seq(JS.getp(set_, "level"), 50)) and ((not JS.seq(ruleTable.maxLevel, 50))))) and (not (JS.truthy(ruleTable.maxTotalLevel))))) and ((not JS.seq(evLimit, 0))))) and (JS.seq(JS.mod(totalEV, 4), 0))):
			problems.append((name_ + " is level 50, but this format allows level " + JS.string(ruleTable.maxLevel) + " Pokémon. (If this was intentional, add exactly 1 to one of your EVs, which won't change its stats but will tell us that it wasn't a mistake)."))
	if (((not JS.is_null(evLimit))) and ((totalEV > evLimit))):
		var statName_2 = ("Stat Points" if useStatPoints else "EVs")
		if not (JS.truthy(evLimit)):
			problems.append((name_ + " has " + statName_2 + ", which is not allowed by this format."))
		else:
			problems.append((name_ + " has " + JS.string(totalEV) + " total " + statName_2 + ", which is more than this format's limit of " + JS.string(evLimit) + "."))
	return problems

func possibleBottleCapHpType(type = null, ivs = null):
	if not (type):
		return true
	if JS.includes(["Dark", "Dragon", "Grass", "Ghost", "Poison"], type):
		if JS.seq(JS.mod(JS.getp(ivs, "spe"), 2), 0):
			return false
	if JS.includes(["Psychic", "Fire", "Rock", "Fighting"], type):
		if (((not JS.seq(JS.getp(ivs, "spe"), 31))) and (JS.seq(JS.mod(JS.getp(ivs, "spe"), 2), 1))):
			return false
	if (type == "Dark"):
		if JS.seq(JS.mod(JS.getp(ivs, "atk"), 2), 0):
			return false
	if JS.includes(["Ice", "Water"], type):
		if ((JS.seq(JS.mod(JS.getp(ivs, "spe"), 2), 0)) and (JS.seq(JS.mod(JS.getp(ivs, "atk"), 2), 0))):
			return false
	return true

func validateSource(set_ = null, source = null, setSources = null, species = null, because = null):
	var eventData = null
	var eventSpecies = species
	if (JS.char_at(source, 1) == "S"):
		var splitSource = JS.split(JS.substr(source, (3 if (JS.char_at(source, 2) == "T") else 2)), " ")
		var dex = ((self.dex.mod("gen2") if JS.seq(self.dex.gen, 1) else self.dex))
		eventSpecies = dex.species.get_(JS.getp(splitSource, 1))
		var eventLsetData = self.dex.species.getLearnsetData(JS.getp(eventSpecies, "id"))
		eventData = (null if JS.nullish(JS.getp(eventLsetData, "eventData")) else JS.getp(JS.getp(eventLsetData, "eventData"), JS.parse_int(JS.getp(splitSource, 0))))
		if not (JS.truthy(eventData)):
			JS.throw_error(JS.error((JS.getp(eventSpecies, "name") + " from " + JS.getp(species, "name") + " doesn't have data for event " + source), "Error"))
			return null
	elif (source == "7V"):
		var isMew = JS.seq(JS.getp(species, "id"), "mew")
		var isCelebi = JS.seq(JS.getp(species, "id"), "celebi")
		var g7speciesName = (JS.getp(species, "prevo") if (((JS.to_num(JS.getp(species, "gen")) > 2)) and (JS.getp(species, "prevo"))) else JS.getp(species, "id"))
		var isHidden = (not not (JS.getp(JS.getp(self.dex.mod("gen7").species.get_(g7speciesName), "abilities"), "H")))
		eventData = {"generation": 2, "level": (5 if isMew else (30 if isCelebi else 3)), "perfectIVs": (5 if ((isMew) or (isCelebi)) else 3), "isHidden": isHidden, "shiny": (null if isMew else 1), "pokeball": "pokeball", "from": "Gen 1-2 Virtual Console transfer"}
	elif (source == "8V"):
		var isMew_2 = JS.seq(JS.getp(species, "id"), "mew")
		eventData = {"generation": 8, "perfectIVs": (3 if isMew_2 else null), "shiny": (null if isMew_2 else 1), "from": "Gen 7 Let's Go! HOME transfer"}
	elif (JS.char_at(source, 1) == "D"):
		eventData = {"generation": 5, "level": 10, "from": "Gen 5 Dream World", "isHidden": (not not (JS.getp(JS.getp(self.dex.mod("gen5").species.get_(JS.getp(species, "id")), "abilities"), "H")))}
	elif (JS.char_at(source, 1) == "E"):
		if self.findEggMoveFathers(source, species, setSources, 2):
			return null
		if because:
			JS.throw_error(JS.error("Wrong place to get an egg incompatibility message", "Error"))
			return null
		return true
	else:
		JS.throw_error(JS.error(("Unidentified source " + source + " passed to validateSource"), "Error"))
		return null
	return self.validateEvent(set_, setSources, eventData, eventSpecies, because)

func findEggMoveFathers(source = null, species = null, setSources = null, recurse = null, getAll = null, pokemonBlacklist = null):
	if not (JS.truthy(pokemonBlacklist)):
		pokemonBlacklist = []
	if not (JS.includes(pokemonBlacklist, JS.getp(species, "id"))):
		pokemonBlacklist.append(JS.getp(species, "id"))
	var eggGen = JS.max_(JS.parse_int(JS.char_at(source, 0)), 2)
	var fathers = []
	if ((((((not (getAll)) and ((eggGen >= 6)))) and (not (JS.truthy(setSources.levelUpEggMoves))))) and (not (JS.getp(species, "mother")))):
		return true
	var eggMoves = setSources.limitedEggMoves
	if JS.seq(eggGen, 3):
		var _f1 = func(eggMove = null):
			return (not (null if JS.nullish(setSources.pomegEggMoves) else JS.call_method(setSources.pomegEggMoves, "includes", [eggMove])))
		eggMoves = (null if JS.nullish(eggMoves) else JS.call_method(eggMoves, "filter", [_f1]))
	if not (JS.truthy(eggMoves)):
		return (["*"] if getAll else true)
	if ((((not (getAll)) and ((eggMoves.size() <= 1)))) and (not (JS.truthy(setSources.levelUpEggMoves)))):
		return true
	if ((JS.truthy(setSources.levelUpEggMoves)) and ((eggGen >= 6))):
		eggMoves = setSources.levelUpEggMoves
	var dex = (self.dex.mod("gen2") if JS.seq(self.dex.gen, 1) else self.dex)
	var eggGroups = [JS.getp(species, "eggGroups")]
	if ((JS.seq(JS.getp(species, "id"), "nidoqueen")) or (JS.seq(JS.getp(species, "id"), "nidorina"))):
		eggGroups[0] = JS.getp(dex.species.get_("nidoranf"), "eggGroups")
	elif JS.seq(JS.getp(species, "id"), "shedinja"):
		eggGroups[0] = JS.getp(dex.species.get_("nincada"), "eggGroups")
	elif (not JS.seq(dex, self.dex)):
		eggGroups[0] = JS.getp(dex.species.get_(JS.getp(species, "id")), "eggGroups")
	if (JS.getp(eggGroups[0], 0) == "Undiscovered"):
		eggGroups[0] = JS.getp(dex.species.get_(JS.getp(JS.getp(species, "evos"), 0)), "eggGroups")
	if (((JS.getp(eggGroups[0], 0) == "Undiscovered")) or (not (JS.truthy(eggGroups[0].size())))):
		JS.throw_error(JS.error((JS.getp(species, "name") + " has no egg groups for source " + source), "Error"))
		return null
	if ((((not (getAll)) and (JS.includes(eggGroups[0], "Field")))) and (not (JS.getp(self.dex.species.get_("Smeargle"), "isNonstandard")))):
		return true
	var _it2 = dex.species.all()
	var _i3 = 0
	while _i3 < _it2.size():
		var father = _it2[_i3]
		_i3 += 1
		if JS.getp(father, "isNonstandard"):
			continue
		if (JS.to_num(JS.getp(father, "gen")) > eggGen):
			continue
		if (((JS.getp(father, "gender") == "N")) or ((JS.getp(father, "gender") == "F"))):
			continue
		if not (JS.truthy(JS.getp(dex.species.getLearnsetData(JS.getp(father, "id")), "learnset"))):
			continue
		if ((JS.includes(pokemonBlacklist, JS.getp(father, "id"))) and (not (JS.includes(["dragonite", "snorlax"], JS.getp(father, "id"))))):
			continue
		if JS.truthy(JS.getp(father, "evos").size()):
			var evolvedFather = dex.species.get_(JS.getp(JS.getp(father, "evos"), 0))
			if (((JS.to_num(JS.getp(evolvedFather, "gen")) <= eggGen)) and ((not (JS.getp(evolvedFather, "gender") == "F")))):
				continue
		var _f4 = func(eggGroup = null):
			return JS.includes(eggGroups[0], eggGroup)
		if not (JS.some(JS.getp(father, "eggGroups"), _f4)):
			continue
		if not (self.fatherCanLearn(species, father, eggMoves, eggGen, pokemonBlacklist, recurse)):
			continue
		if not (getAll):
			return true
		fathers.append(JS.getp(father, "id"))
	if not (getAll):
		return false
	return (JS.NULL if ((not (JS.truthy(fathers.size()))) and ((eggGen < 6))) else fathers)

func fatherCanLearn(baseSpecies = null, species = null, moves = null, eggGen = null, pokemonBlacklist = null, recurse = null):
	if not (JS.truthy(JS.getp(self.dex.species.getLearnsetData(JS.getp(species, "id")), "learnset"))):
		return false
	if JS.seq(JS.getp(species, "id"), "smeargle"):
		return true
	var canBreedWithSmeargle = ((JS.includes(JS.getp(species, "eggGroups"), "Field")) and (not (JS.getp(self.dex.species.get_("Smeargle"), "isNonstandard"))))
	var allEggSources = PSPokemonSources.new()
	allEggSources.sourcesBefore = eggGen
	var _it1 = moves
	var _i2 = 0
	while _i2 < _it1.size():
		var move = _it1[_i2]
		_i2 += 1
		var eggSources = PSPokemonSources.new()
		var _it3 = self.dex.species.getFullLearnset(JS.getp(species, "id"))
		var _i4 = 0
		while _i4 < _it3.size():
			var _t5 = _it3[_i4]
			var learnset = JS.getp(_t5, "learnset")
			var curSpecies = JS.getp(_t5, "species")
			_i4 += 1
			var eggPokemon = (JS.getp(curSpecies, "id") if JS.getp(curSpecies, "prevo") else "")
			if JS.truthy(JS.getp(learnset, move)):
				var _it6 = JS.getp(learnset, move)
				var _i7 = 0
				while _i7 < _it6.size():
					var moveSource = _it6[_i7]
					_i7 += 1
					if (((eggGen > 8)) and ((JS.parse_int(JS.char_at(moveSource, 0)) <= 8))):
						continue
					if (JS.parse_int(JS.char_at(moveSource, 0)) > eggGen):
						continue
					var canLearnFromSmeargle = (((JS.char_at(moveSource, 1) == "E")) and (canBreedWithSmeargle))
					if ((not ("ESDV".contains(JS.char_at(moveSource, 1)))) or (canLearnFromSmeargle)):
						eggSources.addGen(JS.parse_int(JS.char_at(moveSource, 0)))
						break
					else:
						if (JS.char_at(moveSource, 1) == "E"):
							eggSources.add((moveSource + JS.string(eggPokemon)), move)
							if ((JS.seq(eggGen, 2)) and (JS.seq(JS.getp(self.dex.moves.getByID(move), "gen"), 1))):
								eggSources.add(("1ET" + JS.string(eggPokemon)), move)
						else:
							eggSources.add((moveSource + JS.string(eggPokemon)))
			if JS.seq(eggSources.sourcesBefore, eggGen):
				break
		if JS.seq(eggSources.sourcesBefore, eggGen):
			continue
		if ((not (JS.truthy(eggSources.sourcesBefore))) and (not (JS.truthy(eggSources.sources.size())))):
			return false
		var _f8 = func(source = null):
			return (JS.char_at(source, 1) == "E")
		var onlyEggSources = JS.filter(eggSources.sources, _f8)
		if (((((((eggGen >= 3)) and (JS.truthy(onlyEggSources.size())))) and (JS.is_null(eggSources.limitedEggMoves)))) and (JS.truthy(eggSources.sourcesBefore))):
			eggSources.possiblyLimitedEggMoves = [JS.invoke(PSDexMod.toID, [(JS.string(eggSources.sourcesBefore) + JS.string(move))])]
		allEggSources.intersectWith(eggSources)
		if not (JS.truthy(allEggSources.size())):
			return false
	pokemonBlacklist.append(JS.getp(species, "id"))
	if ((JS.truthy(allEggSources.limitedEggMoves)) and ((allEggSources.limitedEggMoves.size() > 1))):
		if (recurse <= 0):
			return false
		var hasOtherEggGroup = false
		var _it9 = JS.getp(species, "eggGroups")
		var _i10 = 0
		while _i10 < _it9.size():
			var fatherEggGroup = _it9[_i10]
			_i10 += 1
			if not (JS.includes(JS.getp(baseSpecies, "eggGroups"), fatherEggGroup)):
				hasOtherEggGroup = true
				break
		var hasLessEggMoves = (allEggSources.limitedEggMoves.size() < moves.size())
		if ((not (hasOtherEggGroup)) and (not (hasLessEggMoves))):
			return false
		var setSources = PSPokemonSources.new()
		setSources.limitedEggMoves = allEggSources.limitedEggMoves
		return self.findEggMoveFathers(JS.getp(allEggSources.sources, 0), species, setSources, (recurse - 1), false, ([] if hasLessEggMoves else pokemonBlacklist))
	return true

func motherCanLearn(species = null, move = null):
	if not (JS.truthy(species)):
		return false
	var fullLearnset = self.dex.species.getFullLearnset(species)
	var _it1 = fullLearnset
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var learnset = JS.getp(_t3, "learnset")
		_i2 += 1
		if JS.truthy(JS.getp(learnset, move)):
			return true
	return false

func validateForme(set_ = null):
	var dex = self.dex
	var name_ = (JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(set_, "species"))
	var problems = []
	var item = dex.items.get_(JS.getp(set_, "item"))
	var species = dex.species.get_(JS.getp(set_, "species"))
	if (JS.getp(species, "name") == "Necrozma-Ultra"):
		var whichMoves = (((1 if JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), "sunsteelstrike") else 0)) + ((2 if JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), "moongeistbeam") else 0)))
		if (not (JS.getp(item, "name") == "Ultranecrozium Z")):
			problems.append("Necrozma-Ultra must start the battle holding Ultranecrozium Z.")
		elif JS.seq(whichMoves, 1):
			JS.setp(set_, "species", "Necrozma-Dusk-Mane")
			JS.setp(set_, "ability", "Prism Armor")
		elif JS.seq(whichMoves, 2):
			JS.setp(set_, "species", "Necrozma-Dawn-Wings")
			JS.setp(set_, "ability", "Prism Armor")
		else:
			problems.append("Necrozma-Ultra must start the battle as Necrozma-Dusk-Mane or Necrozma-Dawn-Wings holding Ultranecrozium Z. Please specify which Necrozma it should start as.")
	elif (JS.getp(species, "baseSpecies") == "Zygarde"):
		if (((JS.getp(species, "name") == "Zygarde-Complete")) or ((JS.getp(species, "name") == "Zygarde-Mega"))):
			problems.append((JS.getp(species, "name") + " must start the battle as Zygarde or Zygarde-10% with Power Construct. Please specify which Zygarde it should start as."))
		if ((JS.seq(JS.getp(item, "id"), "zygardite")) and ((not (JS.getp(set_, "ability") == "Power Construct")))):
			problems.append("Zygarde holding Zygardite can only Mega Evolve with the Power Construct ability.")
	elif (JS.getp(species, "baseSpecies") == "Terapagos"):
		JS.setp(set_, "species", "Terapagos")
		JS.setp(set_, "ability", "Tera Shift")
	elif JS.truthy(JS.getp(species, "battleOnly")):
		if ((JS.getp(species, "requiredAbility")) and ((not JS.seq(JS.getp(set_, "ability"), JS.getp(species, "requiredAbility"))))):
			problems.append((JS.getp(species, "name") + " transforms in-battle with " + JS.getp(species, "requiredAbility") + ", please fix its ability."))
		if JS.truthy(JS.getp(species, "requiredItems")):
			if not (JS.includes(JS.getp(species, "requiredItems"), JS.getp(item, "name"))):
				problems.append((JS.getp(species, "name") + " transforms in-battle with " + JS.join(JS.getp(species, "requiredItems"), " or ") + ", please fix its item."))
		if ((JS.getp(species, "requiredMove")) and (not (JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), JS.invoke(PSDexMod.toID, [JS.getp(species, "requiredMove")]))))):
			problems.append((JS.getp(species, "name") + " transforms in-battle with " + JS.getp(species, "requiredMove") + ", please fix its moves."))
		if (not (JS.type_of(JS.getp(species, "battleOnly")) == "string")):
			JS.throw_error(JS.error((JS.getp(species, "name") + " should have a string battleOnly"), "Error"))
			return null
		JS.setp(set_, "species", JS.getp(species, "battleOnly"))
	else:
		if JS.getp(species, "requiredAbility"):
			JS.throw_error(JS.error(("Species " + JS.getp(species, "name") + " has a required ability despite not being a battle-only forme; it should just be in its abilities table."), "Error"))
			return null
		if ((JS.truthy(JS.getp(species, "requiredItems"))) and (not (JS.includes(JS.getp(species, "requiredItems"), JS.getp(item, "name"))))):
			if (((JS.to_num(dex.gen) >= 8)) and ((((JS.getp(species, "baseSpecies") == "Arceus")) or ((JS.getp(species, "baseSpecies") == "Silvally"))))):
				JS.push(problems, [(name_ + " needs to hold " + JS.join(JS.getp(species, "requiredItems"), " or ") + "."), "(It will revert to its Normal forme if you remove the item or give it a different item.)"])
			else:
				var baseSpecies = self.dex.species.get_(JS.getp(species, "changesFrom"))
				JS.push(problems, [(name_ + " needs to hold " + JS.join(JS.getp(species, "requiredItems"), " or ") + " to be in its " + JS.getp(species, "forme") + " forme."), ("(It will revert to its " + (JS.getp(baseSpecies, "baseForme") if (JS.getp(baseSpecies, "baseForme")) else "base") + " forme if you remove the item or give it a different item.)")])
		if ((JS.getp(species, "requiredMove")) and (not (JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), JS.invoke(PSDexMod.toID, [JS.getp(species, "requiredMove")]))))):
			var baseSpecies_2 = self.dex.species.get_(JS.getp(species, "changesFrom"))
			JS.push(problems, [(name_ + " needs to know the move " + JS.getp(species, "requiredMove") + " to be in its " + JS.getp(species, "forme") + " forme."), ("(It will revert to its " + JS.getp(baseSpecies_2, "baseForme") + " forme if it forgets the move.)")])
		if ((JS.getp(item, "forcedForme")) and (JS.seq(JS.getp(species, "name"), JS.getp(dex.species.get_(JS.getp(item, "forcedForme")), "baseSpecies")))):
			JS.setp(set_, "species", JS.getp(item, "forcedForme"))
	if (JS.getp(species, "name") == "Pikachu-Cosplay"):
		var cosplay = {"meteormash": "Pikachu-Rock-Star", "iciclecrash": "Pikachu-Belle", "drainingkiss": "Pikachu-Pop-Star", "electricterrain": "Pikachu-PhD", "flyingpress": "Pikachu-Libre"}
		var _it1 = JS.getp(set_, "moves")
		var _i2 = 0
		while _i2 < _it1.size():
			var moveid = _it1[_i2]
			_i2 += 1
			if JS.has_key(cosplay, moveid):
				JS.setp(set_, "species", JS.getp(cosplay, moveid))
				break
	if (((((JS.getp(species, "name") == "Keldeo")) and (JS.includes(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), "secretsword")))) and ((JS.to_num(dex.gen) >= 8))):
		JS.setp(set_, "species", "Keldeo-Resolute")
	var crowned = {"Zacian-Crowned": "behemothblade", "Zamazenta-Crowned": "behemothbash"}
	if JS.has_key(crowned, JS.getp(species, "name")):
		var behemothMove = JS.index_of(JS.map(JS.getp(set_, "moves"), PSDexMod.toID), JS.getp(crowned, JS.getp(species, "name")))
		if (behemothMove >= 0):
			JS.setp(JS.getp(set_, "moves"), behemothMove, "ironhead")
	if (((JS.getp(species, "baseSpecies") == "Hoopa")) and ((JS.to_num(dex.gen) >= 9))):
		var moves = JS.map(JS.getp(set_, "moves"), PSDexMod.toID)
		var hyperspaceHole = JS.index_of(moves, "hyperspacehole")
		var hyperspaceFury = JS.index_of(moves, "hyperspacefury")
		if (((JS.getp(species, "name") == "Hoopa")) and ((hyperspaceFury >= 0))):
			problems.append("In Generation 9, Hoopa cannot run Hyperspace Fury because it gets replaced with Hyperspace Hole upon changing forme.")
		elif (((JS.getp(species, "name") == "Hoopa-Unbound")) and ((hyperspaceHole >= 0))):
			problems.append("In Generation 9, Hoopa-Unbound cannot run Hyperspace Hole because it gets replaced with Hyperspace Fury upon changing forme.")
	if (((JS.getp(species, "baseSpecies") == "Greninja")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(set_, "ability")]), "battlebond"))):
		JS.setp(set_, "species", "Greninja-Bond")
	if (((JS.getp(species, "baseSpecies") == "Rockruff")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(set_, "ability")]), "owntempo"))):
		JS.setp(set_, "species", "Rockruff-Dusk")
	if (((JS.getp(species, "baseSpecies") == "Unown")) and (JS.seq(dex.gen, 2))):
		var resultBinary = ""
		var _it3 = ["atk", "def", "spe", "spa"]
		var _i4 = 0
		while _i4 < _it3.size():
			var iv = _it3[_i4]
			_i4 += 1
			resultBinary = resultBinary + JS.str_slice(JS.pad_start(JS.call_method(JS.getp(JS.getp(set_, "ivs"), iv), "toString", [2]), 5, "0"), 1, 3)
		var resultDecimal = JS.floor_(JS.div(JS.parse_int(resultBinary, 2), 10))
		var expectedLetter = JS.from_char_code((resultDecimal + 65))
		var unownLetter = (JS.getp(species, "forme") if (JS.getp(species, "forme")) else "A")
		if (not JS.seq(unownLetter, expectedLetter)):
			problems.append(("Unown has forme " + unownLetter + ", but its DVs give it the forme " + expectedLetter + "."))
	return problems

func checkSpecies(set_ = null, species = null, tierSpecies = null, setHas = null):
	var dex = self.dex
	var ruleTable = self.ruleTable
	if ((((JS.seq(JS.getp(tierSpecies, "id"), "zamazentacrowned")) and (JS.seq(JS.getp(species, "id"), "zamazenta")))) or (((JS.seq(JS.getp(tierSpecies, "id"), "zaciancrowned")) and (JS.seq(JS.getp(species, "id"), "zacian"))))):
		species = tierSpecies
	JS.setp(setHas, ("pokemon:" + JS.string(JS.getp(species, "id"))), true)
	JS.setp(setHas, ("basepokemon:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]))), true)
	var isMega = false
	if (not JS.seq(tierSpecies, species)):
		JS.setp(setHas, ("pokemon:" + JS.string(JS.getp(tierSpecies, "id"))), true)
		if ((JS.getp(tierSpecies, "isMega")) or (JS.getp(tierSpecies, "isPrimal"))):
			JS.setp(setHas, "tag:mega", true)
			isMega = true
	var isGmax = false
	if ((JS.getp(tierSpecies, "canGigantamax")) and (JS.getp(set_, "gigantamax"))):
		JS.setp(setHas, (("pokemon:" + JS.string(JS.getp(tierSpecies, "id"))) + "gmax"), true)
		JS.setp(setHas, "tag:gigantamax", true)
		isGmax = true
	if (((JS.getp(tierSpecies, "baseSpecies") == "Greninja")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(set_, "ability")]), "battlebond"))):
		JS.setp(setHas, "pokemon:greninjabond", true)
	if (((JS.getp(tierSpecies, "baseSpecies") == "Rockruff")) and (JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(set_, "ability")]), "owntempo"))):
		JS.setp(setHas, "pokemon:rockruffdusk", true)
	var tier = JS.getp(tierSpecies, "tier")
	var tierTag = ("tag:" + JS.string(JS.invoke(PSDexMod.toID, [tier])))
	JS.setp(setHas, tierTag, true)
	var doublesTier = ("DNU" if (JS.getp(tierSpecies, "doublesTier") == "(DUU)") else JS.getp(tierSpecies, "doublesTier"))
	var doublesTierTag = ("tag:" + JS.string(JS.invoke(PSDexMod.toID, [doublesTier])))
	JS.setp(setHas, doublesTierTag, true)
	var ndTier = JS.getp(tierSpecies, "natDexTier")
	var ndTierTag = ("tag:nd" + JS.string(JS.invoke(PSDexMod.toID, [ndTier])))
	JS.setp(setHas, ndTierTag, true)
	if ((not (JS.getp(tierSpecies, "canGigantamax"))) and (JS.getp(set_, "gigantamax"))):
		return (JS.getp(tierSpecies, "name") + " cannot Gigantamax but is flagged as being able to.")
	var banReason = ruleTable.check(("pokemon:" + JS.string(JS.getp(species, "id"))))
	if banReason:
		return (JS.getp(species, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	if (not JS.seq(tierSpecies, species)):
		banReason = ruleTable.check(("pokemon:" + JS.string(JS.getp(tierSpecies, "id"))))
		if banReason:
			return (JS.getp(tierSpecies, "name") + " is " + banReason + ".")
		if JS.seq(banReason, ""):
			return JS.NULL
	if isMega:
		banReason = ruleTable.check("tag:mega", setHas)
		if banReason:
			return ("Mega evolutions are " + banReason + ".")
	if isGmax:
		var _t1 = ruleTable.check((("pokemon:" + JS.string(JS.getp(tierSpecies, "id"))) + "gmax"))
		banReason = (_t1 if (_t1) else ruleTable.check("tag:gigantamax", setHas))
		if banReason:
			return ("Gigantamaxing " + JS.getp(species, "name") + " is " + banReason + ".")
	banReason = ruleTable.check(("basepokemon:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]))))
	if banReason:
		return (JS.getp(species, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		var baseSpecies = dex.species.get_(JS.getp(species, "baseSpecies"))
		if JS.seq(JS.getp(baseSpecies, "isNonstandard"), JS.getp(species, "isNonstandard")):
			return JS.NULL
	var tagProblem = self.checkTagRules(set_, tierSpecies, setHas)
	if (not (tagProblem == null)):
		return tagProblem
	if ((JS.getp(tierSpecies, "gmaxUnreleased")) and (JS.getp(set_, "gigantamax"))):
		banReason = ruleTable.check("tag:unobtainable")
		if banReason:
			return (JS.getp(tierSpecies, "name") + " is flagged as gigantamax, but it cannot gigantamax without hacking or glitches.")
		if JS.seq(banReason, ""):
			return JS.NULL
	banReason = ruleTable.check("tag:allpokemon")
	if banReason:
		return (JS.getp(species, "name") + " is not in the list of allowed pokemon.")
	return JS.NULL

func checkTagRules(set_ = null, thing = null, setHas = null):
	var dex = self.dex
	var ruleTable = self.ruleTable
	var displayName = (((JS.getp(set_, "name") if JS.seq(JS.getp(set_, "name"), JS.getp(thing, "name")) else (JS.getp(set_, "name") + " (" + JS.getp(thing, "name") + ")"))) if (JS.getp(thing, "effectType") == "Pokemon") else ((JS.getp(set_, "name") + "'s " + JS.getp(thing, "effectType").to_lower() + " " + JS.getp(thing, "name"))))
	var _t1 = JS.call_method(JS.getp(PSTags.Tags, "nonexistent"), "genericFilter", [thing])
	var nonexistentCheck = (ruleTable.check("nonexistent", setHas) if (_t1) else _t1)
	var _it2 = ruleTable.tagRules
	var _i3 = 0
	while _i3 < _it2.size():
		var _t4 = _it2[_i3]
		var type = JS.getp(_t4, 0)
		var match_ = JS.getp(_t4, 1)
		_i3 += 1
		if (type == "*"):
			continue
		var tagMatches = ruleTable.matchesTagRule(match_, thing)
		if not (tagMatches):
			continue
		var existenceTag = (((JS.type_of(match_) == "string")) and (JS.includes(PSTeamValidatorMod.EXISTENCE_TAGS, match_)))
		if (type == "+"):
			if ((not (existenceTag)) and (nonexistentCheck)):
				continue
			return JS.NULL
		if existenceTag:
			nonexistentCheck = "banned"
			break
		var banReason = (ruleTable.check(("tag:" + JS.string(match_))) if (JS.type_of(match_) == "string") else ruleTable.check(("numtag:" + JS.string(JS.getp(match_, 0)) + JS.getp(match_, 1) + JS.string(JS.getp(match_, 2)))))
		return (displayName + " " + ruleTable.describeTagRule(match_) + ", which is " + (banReason if (banReason) else "banned") + ".")
	if nonexistentCheck:
		if JS.seq(JS.getp(thing, "isNonstandard"), "Unobtainable"):
			if (JS.getp(thing, "effectType") == "Move"):
				return (displayName + " is not obtainable without hacking or glitches" + ((" in Gen " + JS.string(dex.gen)) if (((JS.to_num(dex.gen) >= 9)) and ((JS.to_num(JS.getp(thing, "gen")) < JS.to_num(dex.gen)))) else "") + ".")
			return (displayName + " is not obtainable without hacking or glitches.")
		if (((JS.getp(thing, "effectType") == "Pokemon")) and (JS.getp(thing, "placeholderFor"))):
			return (displayName + " is a placeholder for a Gigantamax sprite, not a real Pokémon. (This message is likely a validator bug.)")
		if (((JS.getp(thing, "effectType") == "Move")) and (JS.seq(JS.getp(thing, "isNonstandard"), "Gmax"))):
			return (displayName + " is a placeholder for the Gigantamax version of " + JS.getp(thing, "isMax") + ". It can't actually exist on a normal moveset.")
		if ((JS.seq(JS.getp(thing, "isNonstandard"), "Past")) or (JS.seq(JS.getp(thing, "isNonstandard"), "Future"))):
			return (displayName + " does not exist in Gen " + JS.string(dex.gen) + ".")
		if JS.seq(JS.getp(thing, "isNonstandard"), "CAP"):
			return (displayName + " is made up for Smogon CAP and does not exist in this game.")
		if JS.seq(JS.getp(thing, "isNonstandard"), "LGPE"):
			return (displayName + " does not exist in this game, only in Let's Go Pikachu/Eevee.")
		if JS.seq(JS.getp(thing, "isNonstandard"), "Legends"):
			return (displayName + " does not exist in this game, only in Pokémon Legends: Arceus/Z-A.")
		return (displayName + " does not exist in this game.")
	if JS.seq(nonexistentCheck, ""):
		return JS.NULL
	return null

func checkItem(set_ = null, item = null, setHas = null):
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("item:" + JS.string(JS.getp(item, "id"))), true)
	var banReason = ruleTable.check(("item:" + JS.string(((JS.getp(item, "id") if JS.truthy(JS.getp(item, "id")) else "noitem")))))
	if banReason:
		if not (JS.truthy(JS.getp(item, "id"))):
			return (JS.getp(set_, "name") + " not holding an item is " + banReason + ".")
		return (JS.getp(set_, "name") + "'s item " + JS.getp(item, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	if not (JS.truthy(JS.getp(item, "id"))):
		return JS.NULL
	banReason = ruleTable.check("tag:allitems")
	if banReason:
		return (JS.getp(set_, "name") + "'s item " + JS.getp(item, "name") + " is not in the list of allowed items.")
	var tagProblem = self.checkTagRules(set_, item, setHas)
	if (not (tagProblem == null)):
		return tagProblem
	return JS.NULL

func checkMove(set_ = null, move = null, setHas = null):
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("move:" + JS.string(JS.getp(move, "id"))), true)
	var banReason = ruleTable.check(("move:" + JS.string(JS.getp(move, "id"))))
	if banReason:
		return (JS.getp(set_, "name") + "'s move " + JS.getp(move, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	banReason = ruleTable.check("tag:allmoves")
	if banReason:
		return (JS.getp(set_, "name") + "'s move " + JS.getp(move, "name") + " is not in the list of allowed moves.")
	var tagProblem = self.checkTagRules(set_, move, setHas)
	if (not (tagProblem == null)):
		return tagProblem
	return JS.NULL

func checkType(set_ = null, type = null, setHas = null):
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("type:" + JS.string(JS.getp(type, "id"))), true)
	var banReason = ruleTable.check(("type:" + JS.string(JS.getp(type, "id"))))
	if banReason:
		return (JS.getp(set_, "name") + "'s type " + JS.getp(type, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	return JS.NULL

func checkTeraType(set_ = null, teraType = null, setHas = null):
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("teratype:" + JS.string(JS.getp(teraType, "id"))), true)
	var banReason = ruleTable.check(("teratype:" + JS.string(JS.getp(teraType, "id"))))
	if banReason:
		return (JS.getp(set_, "name") + "'s Tera type " + JS.getp(teraType, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	return JS.NULL

func checkAbility(set_ = null, ability = null, setHas = null):
	var dex = self.dex
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("ability:" + JS.string(JS.getp(ability, "id"))), true)
	if JS.call_method(JS.getp(self.format, "id"), "startsWith", ["gen9pokebilities"]):
		var species = dex.species.get_(JS.getp(set_, "species"))
		var _f1 = func(key = null):
			return (((not (key == "S"))) and ((((not (key == "H"))) or (not (JS.getp(species, "unreleasedHidden"))))))
		var _f2 = func(key_2 = null):
			return JS.getp(JS.getp(species, "abilities"), key_2)
		var unSeenAbilities = JS.map(JS.filter(JS.keys(JS.getp(species, "abilities")), _f1), _f2)
		if (not JS.seq(JS.getp(ability, "id"), JS.call_fn(self.toID, self, [JS.getp(JS.getp(species, "abilities"), "S")]))):
			var _it3 = unSeenAbilities
			var _i4 = 0
			while _i4 < _it3.size():
				var abilityName = _it3[_i4]
				_i4 += 1
				JS.setp(setHas, ("ability:" + JS.string(JS.invoke(PSDexMod.toID, [abilityName]))), true)
	var banReason = ruleTable.check(("ability:" + JS.string(JS.getp(ability, "id"))))
	if banReason:
		return (JS.getp(set_, "name") + "'s ability " + JS.getp(ability, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	banReason = ruleTable.check("tag:allabilities")
	if banReason:
		return (JS.getp(set_, "name") + "'s ability " + JS.getp(ability, "name") + " is not in the list of allowed abilities.")
	if JS.getp(ability, "isNonstandard"):
		banReason = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(ability, "isNonstandard")]))))
		if banReason:
			return (JS.getp(set_, "name") + "'s ability " + JS.getp(ability, "name") + " is tagged " + JS.getp(ability, "isNonstandard") + ", which is " + banReason + ".")
		if JS.seq(banReason, ""):
			return JS.NULL
		banReason = ruleTable.check("nonexistent", setHas)
		if banReason:
			if JS.includes(["Past", "Future"], JS.getp(ability, "isNonstandard")):
				return (JS.getp(set_, "name") + "'s ability " + JS.getp(ability, "name") + " does not exist in Gen " + JS.string(dex.gen) + ".")
			return (JS.getp(set_, "name") + "'s ability " + JS.getp(ability, "name") + " does not exist in this game.")
		if JS.seq(banReason, ""):
			return JS.NULL
	return JS.NULL

func checkNature(set_ = null, nature = null, setHas = null):
	var dex = self.dex
	var ruleTable = self.ruleTable
	JS.setp(setHas, ("nature:" + JS.string(JS.getp(nature, "id"))), true)
	var banReason = ruleTable.check(("nature:" + JS.string(JS.getp(nature, "id"))))
	if banReason:
		return (JS.getp(set_, "name") + "'s nature " + JS.getp(nature, "name") + " is " + banReason + ".")
	if JS.seq(banReason, ""):
		return JS.NULL
	banReason = ruleTable.check("allnatures")
	if banReason:
		return (JS.getp(set_, "name") + "'s nature " + JS.getp(nature, "name") + " is not in the list of allowed natures.")
	if JS.getp(nature, "isNonstandard"):
		banReason = ruleTable.check(("tag:" + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(nature, "isNonstandard")]))))
		if banReason:
			return (JS.getp(set_, "name") + "'s nature " + JS.getp(nature, "name") + " is tagged " + JS.getp(nature, "isNonstandard") + ", which is " + banReason + ".")
		if JS.seq(banReason, ""):
			return JS.NULL
		banReason = ruleTable.check("nonexistent", setHas)
		if banReason:
			if JS.includes(["Past", "Future"], JS.getp(nature, "isNonstandard")):
				return (JS.getp(set_, "name") + "'s nature " + JS.getp(nature, "name") + " does not exist in Gen " + JS.string(dex.gen) + ".")
			return (JS.getp(set_, "name") + "'s nature " + JS.getp(nature, "name") + " does not exist in this game.")
		if JS.seq(banReason, ""):
			return JS.NULL
	return JS.NULL

func validateEvent(set_ = null, setSources = null, eventData = null, eventSpecies = null, because = null, from = null):
	if because == null:
		because = ""
	if from == null:
		from = "from an event"
	var dex = self.dex
	var name_ = JS.getp(set_, "species")
	var species = dex.species.get_(JS.getp(set_, "species"))
	var maxSourceGen = (PSUtils.clampIntRange((dex.gen + 1), 1, 8) if JS.call_method(self.ruleTable, "has", ["allowtradeback"]) else dex.gen)
	if not (eventSpecies):
		eventSpecies = species
	if ((((JS.getp(set_, "name")) and ((not JS.seq(JS.getp(set_, "species"), JS.getp(set_, "name")))))) and ((not JS.seq(JS.getp(species, "baseSpecies"), JS.getp(set_, "name"))))):
		name_ = (JS.getp(set_, "name") + " (" + JS.getp(set_, "species") + ")")
	var fastReturn = (not because)
	if JS.getp(eventData, "from"):
		from = ("from " + JS.getp(eventData, "from"))
	var etc = (because + " " + from)
	var problems = []
	if (((JS.to_num(dex.gen) < 8)) and ((JS.to_num(self.minSourceGen) > JS.to_num(JS.getp(eventData, "generation"))))):
		if fastReturn:
			return true
		problems.append(("This format requires Pokemon from gen " + JS.string(self.minSourceGen) + " or later and " + name_ + " is from gen " + JS.string(JS.getp(eventData, "generation")) + etc + "."))
	if (maxSourceGen < JS.to_num(JS.getp(eventData, "generation"))):
		if fastReturn:
			return true
		problems.append(("This format is in gen " + JS.string(dex.gen) + " and " + name_ + " is from gen " + JS.string(JS.getp(eventData, "generation")) + etc + "."))
	if ((JS.getp(eventData, "japan")) and ((not (dex.currentMod == "gen1jpn")))):
		if fastReturn:
			return true
		problems.append((name_ + " has moves from Japan-only events, but this format simulates International Yellow/Crystal which can't trade with Japanese games."))
	if ((JS.truthy(JS.getp(eventData, "level"))) and ((JS.to_num(((JS.getp(set_, "level") if JS.truthy(JS.getp(set_, "level")) else 0))) < JS.to_num(JS.getp(eventData, "level"))))):
		if fastReturn:
			return true
		problems.append((name_ + " must be at least level " + JS.string(JS.getp(eventData, "level")) + etc + "."))
	if ((((((JS.seq(dex.gen, 3)) or (JS.seq(dex.gen, 4)))) and (JS.seq(JS.getp(eventData, "level"), 100)))) and (JS.truthy(JS.getp(set_, "evs")))):
		var statName = null
		for _k1 in JS.keys(JS.getp(set_, "evs")):
			statName = _k1
			var ev = JS.getp(JS.getp(set_, "evs"), statName)
			if (ev > 100):
				problems.append((name_ + " can't have more than 100 EVs in any stat, because it is only obtainable from level 100 events. Level 100 Pokemon can only gain EVs from vitamins (Carbos etc), which are capped at 100 EVs."))
			if not (((JS.seq(JS.mod(ev, 10), 0)) or (((JS.seq(JS.mod(ev, 10), 8)) and (JS.seq(JS.mod(ev, 4), 0)))))):
				problems.append((name_ + " can only have EVs that are multiples of 10, because it is only obtainable from level 100 events. Level 100 Pokemon can only gain EVs from vitamins (Carbos etc), which boost in multiples of 10."))
	if ((((JS.seq(JS.getp(eventData, "shiny"), true)) and (not (JS.getp(set_, "shiny"))))) or (((not (JS.truthy(JS.getp(eventData, "shiny")))) and (JS.getp(set_, "shiny"))))):
		if fastReturn:
			return true
		var shinyReq = (" be shiny" if JS.getp(eventData, "shiny") else " not be shiny")
		problems.append((name_ + " must" + shinyReq + etc + "."))
	if JS.getp(eventData, "gender"):
		if ((JS.getp(set_, "gender")) and ((not JS.seq(JS.getp(eventData, "gender"), JS.getp(set_, "gender"))))):
			if fastReturn:
				return true
			problems.append((name_ + "'s gender must be " + JS.getp(eventData, "gender") + etc + "."))
	var canMint = (JS.to_num(dex.gen) > 7)
	if ((((JS.getp(eventData, "nature")) and ((not JS.seq(JS.getp(eventData, "nature"), JS.getp(set_, "nature")))))) and (not (canMint))):
		if fastReturn:
			return true
		problems.append((name_ + " must have a " + JS.getp(eventData, "nature") + " nature" + etc + " - Mints are only available starting gen 8."))
	var requiredIVs = 0
	if JS.truthy(JS.getp(eventData, "ivs")):
		var canBottleCap = (((JS.to_num(dex.gen) >= 7)) and ((JS.to_num(JS.getp(set_, "level")) >= JS.to_num(((100 if (JS.to_num(dex.gen) < 9) else 50))))))
		if not (JS.truthy(JS.getp(set_, "ivs"))):
			JS.setp(set_, "ivs", {"hp": 31, "atk": 31, "def": 31, "spa": 31, "spd": 31, "spe": 31})
		var statName_2 = null
		for _k2 in JS.keys(JS.getp(eventData, "ivs")):
			statName_2 = _k2
			if ((canBottleCap) and (JS.seq(JS.getp(JS.getp(set_, "ivs"), statName_2), 31))):
				continue
			if (not JS.seq(JS.getp(JS.getp(set_, "ivs"), statName_2), JS.getp(JS.getp(eventData, "ivs"), statName_2))):
				if fastReturn:
					return true
				problems.append((name_ + " must have " + JS.string(JS.getp(JS.getp(eventData, "ivs"), statName_2)) + " " + JS.getp(PSDexMod.Dex.stats.names, statName_2) + " IVs" + etc + "."))
		if canBottleCap:
			if (JS.keys(JS.getp(eventData, "ivs")).size() >= 6):
				var requiredHpType = JS.getp(dex.getHiddenPower(JS.getp(eventData, "ivs")), "type")
				if ((JS.getp(set_, "hpType")) and ((not JS.seq(JS.getp(set_, "hpType"), requiredHpType)))):
					if fastReturn:
						return true
					problems.append((name_ + " can only have Hidden Power " + requiredHpType + etc + "."))
				JS.setp(set_, "hpType", requiredHpType)
	else:
		requiredIVs = (JS.getp(eventData, "perfectIVs") if JS.truthy(JS.getp(eventData, "perfectIVs")) else 0)
	if ((JS.truthy(requiredIVs)) and (JS.truthy(JS.getp(set_, "ivs")))):
		var perfectIVs = 0
		var statName_3 = null
		for _k3 in JS.keys(JS.getp(set_, "ivs")):
			statName_3 = _k3
			if (JS.to_num(JS.getp(JS.getp(set_, "ivs"), statName_3)) >= 31):
				perfectIVs = perfectIVs + 1
		if (perfectIVs < requiredIVs):
			if fastReturn:
				return true
			if JS.truthy(JS.getp(eventData, "perfectIVs")):
				problems.append((name_ + " must have at least " + JS.string(requiredIVs) + " perfect IVs" + etc + "."))
		if (((((JS.to_num(dex.gen) >= 3)) and ((requiredIVs >= 3)))) and (JS.seq(JS.getp(set_, "hpType"), "Fighting"))):
			if fastReturn:
				return true
			problems.append((name_ + " can't use Hidden Power Fighting because it must have at least three perfect IVs" + etc + "."))
		elif (((((((JS.to_num(dex.gen) >= 3)) and ((requiredIVs >= 5)))) and (JS.getp(set_, "hpType")))) and (not (JS.includes(["Dark", "Dragon", "Electric", "Steel", "Ice"], JS.getp(set_, "hpType"))))):
			if fastReturn:
				return true
			problems.append((name_ + " can only use Hidden Power Dark/Dragon/Electric/Steel/Ice because it must have at least 5 perfect IVs" + etc + "."))
	var ruleTable = self.ruleTable
	if JS.call_method(ruleTable, "has", ["obtainablemoves"]):
		var ssMaxSourceGen = setSources.maxSourceGen()
		var tradebackEligible = ((JS.seq(dex.gen, 2)) and (((JS.seq(JS.getp(species, "gen"), 1)) or (JS.seq(JS.getp(eventSpecies, "gen"), 1)))))
		if ((((JS.truthy(ssMaxSourceGen)) and ((JS.to_num(JS.getp(eventData, "generation")) > ssMaxSourceGen)))) and (not (tradebackEligible))):
			if fastReturn:
				return true
			problems.append((name_ + " must not have moves only learnable in gen " + JS.string(ssMaxSourceGen) + etc + "."))
		if ((JS.seq(JS.getp(eventData, "from"), "Gen 5 Dream World")) and ((JS.to_num(setSources.dreamWorldMoveCount) > 1))):
			problems.append((name_ + " can only have one Dream World move."))
	if JS.call_method(ruleTable, "has", ["obtainableabilities"]):
		if (((((JS.to_num(dex.gen) <= 5)) and (JS.seq((null if JS.nullish(JS.getp(eventData, "abilities")) else JS.getp(JS.getp(eventData, "abilities"), "length")), 1)))) and (not (JS.getp(eventData, "isHidden")))):
			if JS.seq(JS.getp(species, "name"), JS.getp(eventSpecies, "name")):
				var requiredAbility = JS.getp(dex.abilities.get_(JS.getp(JS.getp(eventData, "abilities"), 0)), "name")
				if (not JS.seq(JS.getp(set_, "ability"), requiredAbility)):
					if fastReturn:
						return true
					problems.append((name_ + " must have " + requiredAbility + etc + "."))
			else:
				var ability1 = dex.abilities.get_(JS.getp(JS.getp(eventSpecies, "abilities"), "1"))
				if ((JS.truthy(JS.getp(ability1, "gen"))) and ((JS.to_num(JS.getp(eventData, "generation")) >= JS.to_num(JS.getp(ability1, "gen"))))):
					var requiredAbilitySlot = ((1 if JS.seq(JS.invoke(PSDexMod.toID, [JS.getp(JS.getp(eventData, "abilities"), 0)]), JS.getp(ability1, "id")) else 0))
					var requiredAbility_2 = JS.getp(dex.abilities.get_((JS.getp(JS.getp(species, "abilities"), requiredAbilitySlot) if (JS.getp(JS.getp(species, "abilities"), requiredAbilitySlot)) else JS.getp(JS.getp(species, "abilities"), "0"))), "name")
					if (not JS.seq(JS.getp(set_, "ability"), requiredAbility_2)):
						var originalAbility = JS.getp(dex.abilities.get_(JS.getp(JS.getp(eventData, "abilities"), 0)), "name")
						if fastReturn:
							return true
						problems.append((name_ + " must have " + requiredAbility_2 + because + " from a " + originalAbility + " " + JS.getp(eventSpecies, "name") + " event."))
		if JS.getp(JS.getp(species, "abilities"), "H"):
			var isHidden = (JS.seq(JS.getp(set_, "ability"), JS.getp(JS.getp(species, "abilities"), "H")))
			if ((((not (isHidden)) and (JS.getp(eventData, "isHidden")))) and ((JS.to_num(dex.gen) <= 8))):
				if fastReturn:
					return true
				problems.append((name_ + " must have its Hidden Ability" + etc + "."))
			var canUseAbilityPatch = (((JS.to_num(dex.gen) >= 8)) and ((not (JS.getp(self.format, "mod") == "gen8dlc1"))))
			if ((((isHidden) and (not (JS.getp(eventData, "isHidden"))))) and (not (canUseAbilityPatch))):
				if fastReturn:
					return true
				problems.append((name_ + " must not have its Hidden Ability" + etc + "."))
	if JS.truthy(problems.size()):
		return problems
	if JS.getp(eventData, "gender"):
		JS.setp(set_, "gender", JS.getp(eventData, "gender"))

func allSources(species = null):
	var minSourceGen = self.minSourceGen
	if (((JS.to_num(self.dex.gen) >= 3)) and ((minSourceGen < 3))):
		minSourceGen = 3
	if species:
		minSourceGen = JS.max_(minSourceGen, JS.getp(species, "gen"))
	var maxSourceGen = (PSUtils.clampIntRange((self.dex.gen + 1), 1, 8) if JS.call_method(self.ruleTable, "has", ["allowtradeback"]) else self.dex.gen)
	return PSPokemonSources.new(maxSourceGen, minSourceGen)

func validateMoves(species = null, moves = null, setSources = null, set_ = null, name_ = null, moveLegalityWhitelist = null):
	if name_ == null:
		name_ = JS.getp(species, "name")
	if moveLegalityWhitelist == null:
		moveLegalityWhitelist = {}
	var dex = self.dex
	var ruleTable = self.ruleTable
	var problems = []
	var checkCanLearn = (((null if JS.nullish(ruleTable.checkCanLearn) else JS.getp(ruleTable.checkCanLearn, 0)) if JS.truthy((null if JS.nullish(ruleTable.checkCanLearn) else JS.getp(ruleTable.checkCanLearn, 0))) else Callable(self, "checkCanLearn")))
	var _it1 = moves
	var _i2 = 0
	while _i2 < _it1.size():
		var moveName = _it1[_i2]
		_i2 += 1
		var move = dex.moves.get_(moveName)
		if JS.getp(moveLegalityWhitelist, JS.getp(move, "id")):
			continue
		var problem = JS.call_fn(checkCanLearn, self, [move, species, setSources, set_])
		if problem:
			problems.append((name_ + problem))
			break
	if ((JS.truthy(setSources.size())) and ((JS.to_num(setSources.moveEvoCarryCount) > 3))):
		if (JS.to_num(setSources.sourcesBefore) < 6):
			setSources.sourcesBefore = 0
		var _f3 = func(source = null):
			return (((JS.char_at(source, 1) == "E")) and ((JS.parse_int(JS.char_at(source, 0)) >= 6)))
		setSources.sources = JS.filter(setSources.sources, _f3)
		if not (JS.truthy(setSources.size())):
			problems.append((name_ + " needs to know " + (JS.getp(species, "evoMove") if (JS.getp(species, "evoMove")) else "a Fairy-type move") + " to evolve, so it can only know 3 other moves from " + JS.getp(species, "prevo") + "."))
	if JS.truthy(problems.size()):
		return problems
	if setSources.isHidden:
		var _f4 = func(source_2 = null):
			return (JS.parse_int(JS.char_at(source_2, 0)) >= 5)
		setSources.sources = JS.filter(setSources.sources, _f4)
		if (JS.to_num(setSources.sourcesBefore) < 5):
			setSources.sourcesBefore = 0
		var canUseAbilityPatch = (((JS.to_num(dex.gen) >= 8)) and ((not (JS.getp(self.format, "mod") == "gen8dlc1"))))
		if ((((not (JS.truthy(setSources.size()))) and (not (canUseAbilityPatch)))) and (JS.call_method(ruleTable, "has", ["obtainableabilities"]))):
			problems.append((name_ + " has a hidden ability - it can't have moves only learned before gen 5."))
			return problems
	if ((setSources.babyOnly) and (JS.truthy(setSources.sources.size()))):
		var baby = dex.species.get_(setSources.babyOnly)
		var babyEvo = JS.invoke(PSDexMod.toID, [JS.getp(JS.getp(baby, "evos"), 0)])
		var _f5 = func(source_3 = null):
			if (JS.char_at(source_3, 1) == "S"):
				var sourceId = JS.getp(JS.split(source_3, " "), 1)
				if (not JS.seq(sourceId, JS.getp(baby, "id"))):
					return false
			if (JS.char_at(source_3, 1) == "E"):
				if ((JS.truthy(babyEvo)) and (JS.seq(JS.str_slice(source_3, 2), babyEvo))):
					return false
			if (JS.char_at(source_3, 1) == "D"):
				if ((JS.truthy(babyEvo)) and (JS.seq(JS.str_slice(source_3, 2), babyEvo))):
					return false
			return true
		setSources.sources = JS.filter(setSources.sources, _f5)
		if not (JS.truthy(setSources.size())):
			problems.append((name_ + "'s event/egg moves are from an evolution, and are incompatible with its moves from " + JS.getp(baby, "name") + "."))
	if ((((setSources.babyOnly) and (JS.truthy(setSources.size())))) and ((JS.to_num(self.gen) > 2))):
		var baby_2 = dex.species.get_(setSources.babyOnly)
		var _f6 = func(source_4 = null):
			if (((JS.to_num(JS.getp(baby_2, "gen")) > JS.parse_int(JS.char_at(source_4, 0)))) and (not (source_4.begins_with("1ST")))):
				return false
			if (((JS.to_num(JS.getp(baby_2, "gen")) > 2)) and ((source_4 == "7V"))):
				return false
			return true
		setSources.sources = JS.filter(setSources.sources, _f6)
		if (JS.to_num(setSources.sourcesBefore) < JS.to_num(JS.getp(baby_2, "gen"))):
			setSources.sourcesBefore = 0
		if not (JS.truthy(setSources.size())):
			problems.append((name_ + " has moves from before Gen " + JS.string(JS.getp(baby_2, "gen")) + ", which are incompatible with its moves from " + JS.getp(baby_2, "name") + "."))
	return problems

func validatePokemonGo(species = null, set_ = null, setSources = null, name_ = null):
	if name_ == null:
		name_ = JS.getp(species, "name")
	var problems = []
	var minLevel = 50
	var minIVs = 15
	var dex = self.dex
	var pokemonGoData = dex.species.getPokemonGoData(JS.getp(species, "id"))
	if (((JS.to_num(dex.gen) < 8)) or ((JS.getp(self.format, "mod") == "gen8dlc1"))):
		return JS.NULL
	if not (JS.truthy(pokemonGoData)):
		var otherSpecies = self.dex.species.get_((JS.getp(species, "changesFrom") if (JS.getp(species, "changesFrom")) else JS.getp(species, "prevo")))
		if ((JS.getp(otherSpecies, "name")) and (not (JS.truthy(JS.getp(species, "evoLevel"))))):
			var otherProblems = self.validatePokemonGo(otherSpecies, set_, setSources, name_)
			if JS.truthy(otherProblems):
				problems = otherProblems
			else:
				setSources.isFromPokemonGo = false
				return JS.NULL
		else:
			setSources.isFromPokemonGo = false
			return JS.NULL
	else:
		var pokemonGoSources = JS.getp(pokemonGoData, "encounters")
		if not (JS.truthy(pokemonGoSources)):
			JS.throw_error(JS.error(("Species with no Pokemon GO data: " + JS.string(JS.getp(species, "id"))), "Error"))
			return null
		if JS.getp(set_, "shiny"):
			name_ = ("Shiny " + name_)
		if ((JS.getp(set_, "shiny")) and (JS.includes(pokemonGoSources, "noshiny"))):
			problems.append((name_ + " is not obtainable from Pokemon GO."))
		else:
			if JS.includes(pokemonGoSources, "wild"):
				minLevel = 1
				minIVs = 0
			if JS.includes(pokemonGoSources, "egg"):
				minLevel = JS.min_(minLevel, 2)
				minIVs = JS.min_(minIVs, 10)
			if JS.includes(pokemonGoSources, "12kmegg"):
				minLevel = JS.min_(minLevel, 8)
				minIVs = JS.min_(minIVs, 10)
			if JS.includes(pokemonGoSources, "raid"):
				minLevel = JS.min_(minLevel, 20)
				minIVs = JS.min_(minIVs, 10)
			if ((JS.seq(JS.getp(species, "id"), "mewtwo")) and ((JS.to_num(JS.getp(set_, "level")) >= 20))):
				minIVs = JS.min_(minIVs, 0)
			if JS.includes(pokemonGoSources, "research"):
				if JS.seq(JS.getp(species, "id"), "cresselia"):
					minLevel = JS.min_(minLevel, 10)
				else:
					minLevel = JS.min_(minLevel, 15)
				minIVs = JS.min_(minIVs, 10)
			if ((JS.includes(pokemonGoSources, "giovanni")) and (not (JS.getp(set_, "shiny")))):
				minLevel = JS.min_(minLevel, 8)
				minIVs = JS.min_(minIVs, 1)
				if (JS.to_num(JS.getp(set_, "level")) < 12):
					setSources.pokemonGoSource = "purified"
			if not (JS.includes(pokemonGoSources, "notrade")):
				if ((not (JS.getp(set_, "shiny"))) or ((not JS.seq(JS.getp(species, "id"), "deoxys")))):
					var _t1 = JS.includes(pokemonGoSources, "specialtrade")
					var specialTrade = (_t1 if (_t1) else JS.getp(set_, "shiny"))
					minLevel = JS.min_(minLevel, 12)
					minIVs = JS.min_(minIVs, (1 if specialTrade else 0))
			if (JS.to_num(JS.getp(set_, "level")) < minLevel):
				problems.append((name_ + " must be at least level " + JS.string(minLevel) + " to be from Pokemon GO."))
			var ivs = (JS.getp(set_, "ivs") if JS.truthy(JS.getp(set_, "ivs")) else PSTeamValidator.fillStats(JS.NULL, 31))
			var postTransferMinIVs = ((minIVs * 2) + 1)
			var IVsTooLow = false
			var hasEvenIVs = false
			for _k2 in JS.keys(ivs):
				var stat = _k2
				if (stat == "spe"):
					continue
				if (JS.to_num(JS.getp(ivs, stat)) < postTransferMinIVs):
					IVsTooLow = true
				if JS.seq(JS.mod(JS.getp(ivs, stat), 2), 0):
					hasEvenIVs = true
			if IVsTooLow:
				problems.append((((name_ + " must have at least " + JS.string(postTransferMinIVs) + " ") + (("IV" if JS.seq(postTransferMinIVs, 1) else "IVs"))) + " in non-Speed stats to be from Pokemon GO."))
			if hasEvenIVs:
				problems.append((name_ + " must have odd non-Speed IVs to be from Pokemon GO."))
			var canBottleCap = (((JS.to_num(dex.gen) >= 7)) and ((JS.to_num(JS.getp(set_, "level")) >= JS.to_num(((100 if (JS.to_num(dex.gen) < 9) else 50))))))
			if (((not JS.seq(JS.getp(ivs, "atk"), JS.getp(ivs, "spa")))) and (not (((canBottleCap) and (((JS.seq(JS.getp(ivs, "atk"), 31)) or (JS.seq(JS.getp(ivs, "spa"), 31)))))))):
				problems.append((name_ + "'s Atk and Sp. Atk IVs must match to be from Pokemon GO."))
			if (((not JS.seq(JS.getp(ivs, "def"), JS.getp(ivs, "spd")))) and (not (((canBottleCap) and (((JS.seq(JS.getp(ivs, "def"), 31)) or (JS.seq(JS.getp(ivs, "spd"), 31)))))))):
				problems.append((name_ + "'s Def and Sp. Def IVs must match to be from Pokemon GO."))
	return problems

func omCheckCanLearn(move = null, s = null, setSources = null, set_ = null, problem = null):
	if setSources == null:
		setSources = self.allSources(s)
	if set_ == null:
		set_ = {}
	if problem == null:
		problem = ((JS.getp(set_, "name") if (JS.getp(set_, "name")) else JS.getp(s, "name")) + " can't learn " + JS.getp(move, "name"))
	if not (JS.truthy((null if JS.nullish(self.ruleTable.checkCanLearn) else JS.getp(self.ruleTable.checkCanLearn, 0)))):
		return problem
	var baseCheckCanLearn = Callable(self, "checkCanLearn")
	var _f1 = func():
		return problem
	JS.setp(self, "checkCanLearn", _f1)
	var omVerdict = JS.call_fn(JS.getp(self.ruleTable.checkCanLearn, 0), self, [move, s, setSources, set_])
	JS.setp(self, "checkCanLearn", baseCheckCanLearn)
	return omVerdict

func checkCanLearn(move = null, originalSpecies = null, setSources = null, set_ = null):
	if setSources == null:
		setSources = self.allSources(originalSpecies)
	if set_ == null:
		set_ = {}
	var dex = self.dex
	if not (JS.truthy(setSources.size())):
		JS.throw_error(JS.error("Bad sources passed to checkCanLearn", "Error"))
		return null
	move = dex.moves.get_(move)
	var moveid = JS.getp(move, "id")
	var baseSpecies = dex.species.get_(originalSpecies)
	var format = self.format
	var ruleTable = self.ruleTable
	var level = (JS.getp(set_, "level") if JS.truthy(JS.getp(set_, "level")) else 100)
	var canLearnSpecies = []
	var cantLearnReason = JS.NULL
	var limit1 = true
	var sketch = false
	var blockedHM = false
	var babyOnly = ""
	var minLearnGen = dex.gen
	var moveSources = PSPokemonSources.new()
	var noFutureGen = (not JS.call_method(ruleTable, "has", ["allowtradeback"]))
	var canSketchPostGen7Moves = ((JS.call_method(ruleTable, "has", ["sketchpostgen7moves"])) or ((self.dex.currentMod == "gen8bdsp")))
	var tradebackEligible = false
	var fullLearnset = dex.species.getFullLearnset(JS.getp(originalSpecies, "id"))
	if not (JS.truthy(fullLearnset.size())):
		return " can't learn any moves at all."
	var _it1 = fullLearnset
	var _i2 = 0
	while _i2 < _it1.size():
		var _t3 = _it1[_i2]
		var species = JS.getp(_t3, "species")
		var learnset = JS.getp(_t3, "learnset")
		_i2 += 1
		if (((JS.to_num(dex.gen) <= 2)) and (JS.seq(JS.getp(species, "gen"), 1))):
			tradebackEligible = true
		var checkingPrevo = (not JS.seq(JS.getp(species, "baseSpecies"), JS.getp(originalSpecies, "baseSpecies")))
		if ((checkingPrevo) and (not (JS.truthy(moveSources.size())))):
			if ((not (setSources.babyOnly)) or (not (JS.getp(species, "prevo")))):
				babyOnly = JS.getp(species, "id")
		var formeCantInherit = dex.species.eggMovesOnly(species, baseSpecies)
		if ((formeCantInherit) and ((JS.to_num(dex.gen) < 9))):
			break
		var sources = (JS.getp(learnset, moveid) if JS.truthy(JS.getp(learnset, moveid)) else [])
		if JS.seq(moveid, "sketch"):
			sketch = true
		elif JS.truthy(JS.getp(learnset, "sketch")):
			if ((((JS.truthy(JS.getp(JS.getp(move, "flags"), "nosketch"))) or (JS.getp(move, "isZ")))) or (JS.getp(move, "isMax"))):
				cantLearnReason = "can't be Sketched."
			elif (((((JS.to_num(JS.getp(move, "gen")) > 7)) and (not (canSketchPostGen7Moves)))) and (((JS.seq(dex.gen, 8)) or (((JS.seq(dex.gen, 9)) and (JS.includes(["gen9dlc1", "gen9predlc"], JS.getp(format, "mod")))))))):
				cantLearnReason = ("can't be Sketched because it's a Gen " + JS.string(JS.getp(move, "gen")) + " move and Sketch isn't available in Gen " + JS.string(JS.getp(move, "gen")) + ".")
			else:
				if ((not (JS.truthy(sources.size()))) or (not (JS.truthy(moveSources.size())))):
					sketch = true
				sources = ([] + JS.iter(JS.getp(learnset, "sketch")) + JS.iter(sources))
		var canUseHomeRelearner = false
		var _it4 = sources
		var _i5 = 0
		while _i5 < _it4.size():
			var learned = _it4[_i5]
			_i5 += 1
			var learnedGen = JS.parse_int(JS.char_at(learned, 0))
			if ((formeCantInherit) and ((((not (JS.char_at(learned, 1) == "E"))) or ((learnedGen < 9))))):
				continue
			if ((((JS.truthy(setSources.learnsetDomain)) and (not (JS.includes(setSources.learnsetDomain, (JS.string(learnedGen) + JS.string(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")])))))))) and ((((not (JS.char_at(learned, 1) == "E"))) or ((learnedGen < 8))))):
				if not (cantLearnReason):
					cantLearnReason = ("is incompatible with " + JS.join(((setSources.restrictiveMoves if JS.truthy(setSources.restrictiveMoves) else [])), ", ") + ".")
				continue
			if (((learnedGen < JS.to_num(self.minSourceGen))) and (not (canUseHomeRelearner))):
				if not (cantLearnReason):
					cantLearnReason = ("can't be transferred from Gen " + JS.string(learnedGen) + " to " + JS.string(self.minSourceGen) + ".")
				continue
			if ((noFutureGen) and ((learnedGen > JS.to_num(dex.gen)))):
				if not (cantLearnReason):
					cantLearnReason = ("can't be transferred from Gen " + JS.string(learnedGen) + " to " + JS.string(dex.gen) + ".")
				continue
			if ((JS.seq(learnedGen, 9)) and ((not (JS.char_at(learned, 1) == "S")))):
				canUseHomeRelearner = true
			if ((((((JS.seq(JS.getp(baseSpecies, "evoRegion"), "Alola")) and (checkingPrevo))) and ((learnedGen >= 8)))) and ((((JS.to_num(dex.gen) < 9)) or ((not (JS.char_at(learned, 1) == "E")))))):
				cantLearnReason = ("is from a " + JS.getp(species, "name") + " that can't be transferred to USUM to evolve into " + JS.getp(baseSpecies, "name") + ".")
				continue
			var onlyLegalAbilities = JS.call_method(ruleTable, "has", ["obtainableabilities"])
			var canUseAbilityPatch = (((JS.to_num(dex.gen) >= 8)) and ((not (JS.getp(format, "mod") == "gen8dlc1"))))
			if (((((((((learnedGen < 7)) and (setSources.isHidden))) and (not (canUseAbilityPatch)))) and (onlyLegalAbilities))) and (not (JS.getp(JS.getp(dex.forGen(learnedGen).species.get_(JS.getp(baseSpecies, "name")), "abilities"), "H")))):
				cantLearnReason = "can only be learned in gens without Hidden Abilities."
				continue
			var ability = dex.abilities.get_(JS.getp(set_, "ability"))
			if (((((((JS.to_num(dex.gen) < 6)) and ((JS.to_num(JS.getp(ability, "gen")) > learnedGen)))) and (not (checkingPrevo)))) and (onlyLegalAbilities)):
				cantLearnReason = ("is learned in gen " + JS.string(learnedGen) + ", but the Ability " + JS.getp(ability, "name") + " did not exist then.")
				continue
			if (not JS.seq(JS.getp(species, "isNonstandard"), "CAP")):
				if (((((JS.to_num(dex.gen) >= 4)) and ((learnedGen <= 3)))) and (JS.includes(["cut", "fly", "surf", "strength", "flash", "rocksmash", "waterfall", "dive"], moveid))):
					cantLearnReason = "can't be transferred from Gen 3 to 4 because it's an HM move."
					continue
				if (((((JS.to_num(dex.gen) >= 5)) and ((learnedGen <= 4)))) and (JS.includes(["cut", "fly", "surf", "strength", "rocksmash", "waterfall", "rockclimb"], moveid))):
					cantLearnReason = "can't be transferred from Gen 4 to 5 because it's an HM move."
					continue
				if (((((JS.to_num(dex.gen) >= 5)) and (JS.includes(["defog", "whirlpool"], moveid)))) and ((learnedGen <= 4))):
					blockedHM = true
			if (JS.char_at(learned, 1) == "L"):
				if (((level >= JS.parse_int(JS.substr(learned, 2)))) or (JS.seq(learnedGen, 7))):
					pass
				elif ((((((JS.call_method(self.ruleTable, "has", ["pomegglitchclause"])) and ((level >= 5)))) and (JS.seq(learnedGen, 3)))) and (JS.getp(species, "canHatch"))):
					learned = (JS.string(learnedGen) + "Epomeg")
				elif (((((not (JS.getp(species, "gender") == "N"))) and ((learnedGen >= 2)))) and (JS.getp(species, "canHatch"))):
					if (((JS.getp(species, "gender") == "M")) and (not (self.motherCanLearn(JS.invoke(PSDexMod.toID, [JS.getp(species, "mother")]), moveid)))):
						cantLearnReason = ("is learned at level " + JS.string(JS.parse_int(JS.substr(learned, 2))) + ".")
						continue
					learned = (JS.string(learnedGen) + "Eany")
				else:
					cantLearnReason = ("is learned at level " + JS.string(JS.parse_int(JS.substr(learned, 2))) + ".")
					continue
			if (((((((((learnedGen >= 8)) and ((JS.char_at(learned, 1) == "E")))) and ((not (JS.str_slice(learned, 1) == "Eany"))))) and ((not (JS.str_slice(learned, 1) == "Epomeg"))))) or ("LMTR".contains(JS.char_at(learned, 1)))):
				if ((JS.seq(learnedGen, dex.gen)) and ((not (JS.char_at(learned, 1) == "R")))):
					if ((((not ((((learnedGen >= 8)) and ((JS.char_at(learned, 1) == "E"))))) and (babyOnly))) and (JS.truthy(JS.getp(species, "evoLevel")))):
						setSources.addGoIncompatibleMove(JS.getp(move, "name"))
					if ((not (JS.truthy(moveSources.moveEvoCarryCount))) and (not (babyOnly))):
						return JS.NULL
				if (((JS.char_at(learned, 1) == "R")) and (not (JS.truthy(moveSources.sourcesBefore)))):
					if JS.seq(JS.getp(species, "id"), "shedinja"):
						var ninjaskLearnset = JS.getp(dex.species.getLearnsetData("ninjask"), "learnset")
						var _f6 = func(s = null):
							return s.begins_with((JS.string(learnedGen) + "L"))
						var ninjaskSource = JS.find(JS.getp(ninjaskLearnset, JS.getp(move, "id")), _f6)
						if (JS.parse_int(JS.substr(ninjaskSource, 2)) > JS.to_num(((JS.getp(set_, "level") if JS.truthy(JS.getp(set_, "level")) else 100)))):
							cantLearnReason = ("is learned at level " + JS.string(JS.parse_int(JS.substr(ninjaskSource, 2))) + ".")
							continue
					moveSources.restrictedMove = moveid
				limit1 = false
				moveSources.addGen(learnedGen)
			elif (JS.char_at(learned, 1) == "E"):
				var limitedEggMove = null
				if (JS.str_slice(learned, 1) == "Eany"):
					if (JS.getp(species, "gender") == "F"):
						limitedEggMove = JS.getp(move, "id")
						moveSources.levelUpEggMoves = [JS.getp(move, "id")]
					else:
						limitedEggMove = JS.NULL
				elif (JS.str_slice(learned, 1) == "Epomeg"):
					moveSources.pomegEggMoves = [JS.getp(move, "id")]
				elif (((learnedGen < 6)) or (((JS.getp(species, "mother")) and (not (self.motherCanLearn(JS.invoke(PSDexMod.toID, [JS.getp(species, "mother")]), moveid)))))):
					limitedEggMove = JS.getp(move, "id")
				learned = (JS.string(learnedGen) + "E" + JS.string((JS.getp(species, "id") if JS.getp(species, "prevo") else "")))
				if ((((tradebackEligible) and (JS.seq(learnedGen, 2)))) and ((JS.to_num(JS.getp(move, "gen")) <= 1))):
					moveSources.add(("1ET" + JS.str_slice(learned, 2)), limitedEggMove)
				moveSources.add(learned, limitedEggMove)
			elif (JS.char_at(learned, 1) == "S"):
				if ((((tradebackEligible) and (JS.seq(learnedGen, 2)))) and ((JS.to_num(JS.getp(move, "gen")) <= 1))):
					moveSources.add(("1ST" + JS.str_slice(learned, 2) + " " + JS.string(JS.getp(species, "id"))))
				moveSources.add((learned + " " + JS.string(JS.getp(species, "id"))))
				var eventLearnset = dex.species.getLearnsetData(JS.getp(species, "id"))
				if (((null if JS.nullish(JS.getp(eventLearnset, "eventData")) else JS.getp(JS.getp(JS.getp(eventLearnset, "eventData"), JS.parse_int(JS.char_at(learned, 2))), "emeraldEventEgg"))) and (JS.seq(learnedGen, 3))):
					moveSources.pomegEventEgg = (learned + " " + JS.string(JS.getp(species, "id")))
			elif (JS.char_at(learned, 1) == "D"):
				moveSources.add((learned + JS.string(JS.getp(species, "id"))))
				if not (JS.truthy(moveSources.sourcesBefore)):
					moveSources.dreamWorldMoveCount = JS.to_num(moveSources.dreamWorldMoveCount) + 1
			elif (((JS.char_at(learned, 1) == "V")) and ((JS.to_num(self.minSourceGen) < learnedGen))):
				if (((((learned == "8V")) and (babyOnly))) and (JS.truthy(JS.getp(species, "evoLevel")))):
					setSources.addGoIncompatibleMove(JS.getp(move, "name"))
				moveSources.add(learned)
			if (((((JS.char_at(learned, 1) == "E")) and ((learnedGen >= 8)))) and (not (JS.includes(canLearnSpecies, JS.invoke(PSDexMod.toID, [JS.getp(baseSpecies, "baseSpecies")]))))):
				canLearnSpecies.append(JS.invoke(PSDexMod.toID, [JS.getp(baseSpecies, "baseSpecies")]))
			if not (JS.includes(canLearnSpecies, JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]))):
				canLearnSpecies.append(JS.invoke(PSDexMod.toID, [JS.getp(species, "baseSpecies")]))
			minLearnGen = JS.min_(minLearnGen, learnedGen)
		if canUseHomeRelearner:
			var fullSources = []
			var learnsetData = self.getExternalLearnsetData(JS.getp(species, "id"), "gen8bdsp")
			if ((not (JS.includes(["nincada", "spinda"], JS.getp(species, "id")))) and (JS.truthy((null if JS.nullish(learnsetData) else (null if JS.nullish(JS.getp(learnsetData, "learnset")) else JS.getp(JS.getp(learnsetData, "learnset"), JS.getp(move, "id"))))))):
				JS.push(fullSources, JS.iter(JS.getp(JS.getp(learnsetData, "learnset"), JS.getp(move, "id"))))
			learnsetData = self.getExternalLearnsetData(JS.getp(species, "id"), "gen8legends")
			if JS.truthy((null if JS.nullish(learnsetData) else (null if JS.nullish(JS.getp(learnsetData, "learnset")) else JS.getp(JS.getp(learnsetData, "learnset"), JS.getp(move, "id"))))):
				JS.push(fullSources, JS.iter(JS.getp(JS.getp(learnsetData, "learnset"), JS.getp(move, "id"))))
			var _it7 = fullSources
			var _i8 = 0
			while _i8 < _it7.size():
				var source = _it7[_i8]
				_i8 += 1
				if (JS.char_at(source, 1) == "S"):
					continue
				if (((JS.char_at(source, 1) == "L")) and ((level < JS.parse_int(JS.substr(source, 2))))):
					continue
				return JS.NULL
		if ((JS.call_method(ruleTable, "has", ["mimicglitchclause"])) and ((JS.to_num(JS.getp(species, "gen")) < 5))):
			var glitchMoves = ["metronome", "copycat", "transform", "mimic", "assist"]
			var getGlitch = false
			var _it9 = glitchMoves
			var _i10 = 0
			while _i10 < _it9.size():
				var i = _it9[_i10]
				_i10 += 1
				if JS.truthy(JS.getp(learnset, i)):
					if not ((((((i == "mimic")) and (JS.seq(JS.getp(dex.abilities.get_(JS.getp(set_, "ability")), "gen"), 4)))) and (not (JS.getp(species, "prevo"))))):
						getGlitch = true
						break
			if getGlitch:
				moveSources.addGen(4)
				if (JS.to_num(JS.getp(move, "gen")) < 5):
					limit1 = false
		if not (JS.truthy(moveSources.size())):
			if ((((JS.seq(JS.getp(species, "evoType"), "levelMove")) and ((not JS.seq(JS.getp(species, "evoMove"), JS.getp(move, "name")))))) or (((JS.seq(JS.getp(species, "id"), "sylveon")) and ((not (JS.getp(move, "type") == "Fairy")))))):
				moveSources.moveEvoCarryCount = 1
	if ((limit1) and (sketch)):
		if setSources.sketchMove:
			return (" can't Sketch " + JS.getp(move, "name") + " and " + setSources.sketchMove + " because it can only Sketch 1 move.")
		setSources.sketchMove = JS.getp(move, "name")
	if blockedHM:
		if setSources.hm:
			return " can't simultaneously transfer Defog and Whirlpool from Gen 4 to 5."
		setSources.hm = moveid
	if not (JS.truthy(setSources.restrictiveMoves)):
		setSources.restrictiveMoves = []
	if not (JS.includes(setSources.restrictiveMoves, JS.getp(move, "name"))):
		setSources.restrictiveMoves.append(JS.getp(move, "name"))
	var checkedSpecies = (JS.getp(JS.getp(fullLearnset, (fullLearnset.size() - 1)), "species") if babyOnly else baseSpecies)
	if ((checkedSpecies) and (((JS.seq(setSources.pokemonGoSource, "purified")) or (JS.seq(JS.getp(checkedSpecies, "id"), "mew"))))):
		var pokemonGoData = dex.species.getPokemonGoData(JS.getp(checkedSpecies, "id"))
		if JS.truthy((null if JS.nullish(pokemonGoData) else JS.getp(pokemonGoData, "LGPERestrictiveMoves"))):
			var levelUpMoveCount = 0
			var restrictiveMovesToID = []
			var _it11 = setSources.restrictiveMoves
			var _i12 = 0
			while _i12 < _it11.size():
				var moveName = _it11[_i12]
				_i12 += 1
				restrictiveMovesToID.append(JS.invoke(PSDexMod.toID, [moveName]))
			for _k13 in JS.keys(JS.getp(pokemonGoData, "LGPERestrictiveMoves")):
				var restrictiveMove = _k13
				var moveLevel = JS.getp(JS.getp(pokemonGoData, "LGPERestrictiveMoves"), restrictiveMove)
				if JS.seq(JS.invoke(PSDexMod.toID, [move]), restrictiveMove):
					if ((not (JS.truthy(moveLevel))) or (((JS.truthy(JS.getp(set_, "level"))) and ((JS.to_num(JS.getp(set_, "level")) < moveLevel))))):
						setSources.addGoIncompatibleMove(JS.getp(move, "name"))
				if JS.truthy(levelUpMoveCount):
					levelUpMoveCount = levelUpMoveCount + 1
				if JS.includes(restrictiveMovesToID, restrictiveMove):
					if not (JS.truthy(levelUpMoveCount)):
						levelUpMoveCount = levelUpMoveCount + 1
					elif (levelUpMoveCount > 4):
						setSources.addGoIncompatibleMove("")
	var nextSpecies = null
	nextSpecies = baseSpecies
	var speciesCount = 0
	if not (tradebackEligible):
		if not (JS.truthy(JS.getp(dex.species.getLearnsetData(JS.getp(nextSpecies, "id")), "learnset"))):
			nextSpecies = dex.species.get_((JS.getp(nextSpecies, "changesFrom") if (JS.getp(nextSpecies, "changesFrom")) else JS.getp(nextSpecies, "baseSpecies")))
		while JS.getp(nextSpecies, "name"):
			var gen = JS.getp(nextSpecies, "gen")
			while (gen <= JS.to_num(dex.gen)):
				var baseSpeciesID = JS.invoke(PSDexMod.toID, [JS.getp(nextSpecies, "baseSpecies")])
				if ((((((JS.includes(canLearnSpecies, baseSpeciesID)) or ((((0 < speciesCount)) and ((speciesCount < canLearnSpecies.size())))))) or (((JS.seq(speciesCount, 0)) and ((gen >= minLearnGen)))))) or (((JS.seq(speciesCount, canLearnSpecies.size())) and ((gen <= JS.to_num(moveSources.sourcesBefore)))))):
					if not (JS.truthy(moveSources.learnsetDomain)):
						moveSources.learnsetDomain = []
					moveSources.learnsetDomain.append((JS.string(gen) + JS.string(baseSpeciesID)))
				gen = gen + 1
			if JS.includes(canLearnSpecies, JS.getp(nextSpecies, "id")):
				speciesCount = speciesCount + 1
			nextSpecies = dex.species.get_(JS.getp(nextSpecies, "prevo"))
	if not (JS.truthy(moveSources.size())):
		if cantLearnReason:
			return ("'s move " + JS.getp(move, "name") + " " + cantLearnReason)
		return (" can't learn " + JS.getp(move, "name") + ".")
	var _f14 = func(source_2 = null):
		return (JS.char_at(source_2, 1) == "E")
	var eggSources = JS.filter(moveSources.sources, _f14)
	if (((((((JS.to_num(dex.gen) >= 3)) and (JS.truthy(eggSources.size())))) and (JS.is_null(moveSources.limitedEggMoves)))) and (JS.truthy(moveSources.sourcesBefore))):
		moveSources.possiblyLimitedEggMoves = [JS.invoke(PSDexMod.toID, [(JS.string(moveSources.sourcesBefore) + JS.string(JS.getp(move, "id")))])]
	var backupSources = setSources.sources
	var backupSourcesBefore = setSources.sourcesBefore
	setSources.intersectWith(moveSources)
	if not (JS.truthy(setSources.size())):
		setSources.sources = backupSources
		setSources.sourcesBefore = backupSourcesBefore
		return ("'s moves " + JS.join(((setSources.restrictiveMoves if JS.truthy(setSources.restrictiveMoves) else [])), ", ") + " are incompatible.")
	if babyOnly:
		setSources.babyOnly = babyOnly
	return JS.NULL

func getExternalLearnsetData(species = null, mod = null):
	var moddedDex = self.dex.mod(mod)
	if JS.getp(moddedDex.species.get_(species), "isNonstandard"):
		return JS.NULL
	return moddedDex.species.getLearnsetData(species)

static func fillStats(stats = null, fillNum = null):
	if fillNum == null:
		fillNum = 0
	var filledStats = {"hp": fillNum, "atk": fillNum, "def": fillNum, "spa": fillNum, "spd": fillNum, "spe": fillNum}
	if JS.truthy(stats):
		var statName = null
		for _k1 in JS.keys(filledStats):
			statName = _k1
			var stat = JS.getp(stats, statName)
			if (JS.type_of(stat) == "number"):
				JS.setp(filledStats, statName, stat)
	return filledStats

static func get_(format = null):
	return PSTeamValidator.new(format)

