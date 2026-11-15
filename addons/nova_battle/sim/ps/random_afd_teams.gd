class_name PSRandomAFDTeams
extends PSRandomTeams
## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/data/mods/afd/random-teams.ts (RandomAFDTeams).
## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.

var randomAFDSets = null
const _CTOR_FIELDS_PSRandomAFDTeams = {"randomAFDSets": true}

func _init(a1 = null, a2 = null) -> void:
	if PSObject._skip_init:
		return
	super(a1, a2)
	self.randomAFDSets = JS.require("data/mods/afd/sets.json")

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
	elif JS.seq(_sw1, "Sand Force") or JS.seq(_sw1, "Sand Rush") or JS.seq(_sw1, "It's Excadrillin' Time!"):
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
	if (((role == "Fast Bulky Setup")) and ((((ability == "Quark Drive")) or ((ability == "Protosynthesis"))))):
		return "Booster Energy"
	if JS.seq(JS.getp(species, "id"), "lokix"):
		return ("Silver Powder" if (role == "Fast Attacker") else "Life Orb")
	if ((JS.truthy(JS.getp(species, "requiredItems"))) and ((not (JS.getp(species, "baseSpecies") == "Magearna")))):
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
		return "Hoots"
	var _f2 = func(m_2 = null):
		return JS.seq(ability, m_2)
	if JS.some(["Cheek Pouch", "Cud Chew", "Harvest", "Ripen"], _f2):
		return "Sitrus Berry"
	if ((moves.has("bellydrum")) or (moves.has("filletaway"))):
		return "Ward Tag"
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
		return ("Eviolite" if ((isLead) and (not (moves.has("uturn")))) else "Hoots")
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
		return "Hoots"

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
		return "Hoots"
	var _f4 = func(m_4 = null):
		return moves.has(m_4)
	if ((moves.has("chillyreception")) or ((((((((role == "Fast Support")) and (JS.some(([] + JS.iter(PSModsAfdRandomTeamsMod.PIVOT_MOVES) + ["defog"] + ["mortalspin"] + ["rapidspin"]), _f4)))) and (not (types.has("Flying"))))) and ((not (ability == "Levitate")))))):
		return "Hoots"
	if ((moves.has("dragondance")) and ((role == "Bulky Setup"))):
		return "Weakness Policy"
	if (((((ability == "Rough Skin")) or ((((((((ability == "Regenerator")) and ((((role == "Bulky Support")) or ((role == "Bulky Attacker")))))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) >= 180)))) and (self.randomChance(1, 2)))))) or ((((((((((((not (ability == "Regenerator"))) and (not (JS.truthy(JS.call_method(counter, "get", ["setup"])))))) and (JS.truthy(JS.call_method(counter, "get", ["recovery"]))))) and ((self.dex.getEffectiveness("Fighting", species) < 1)))) and ((((JS.getp(JS.getp(species, "baseStats"), "hp") + JS.getp(JS.getp(species, "baseStats"), "def"))) > 200)))) and (self.randomChance(1, 2))))):
		return "Rocky Helmet"
	if (role == "Bulky Support"):
		return "Onika Burger"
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
	if JS.some(["Bulky Attacker", "Bulky Setup"], _f5):
		return "Leftovers"
	if ((JS.seq(JS.getp(species, "id"), "pawmot")) and (moves.has("nuzzle"))):
		return "Leppa Berry"
	if (((role == "Fast Support")) or ((role == "Fast Bulky Setup"))):
		return ("Life Orb" if ((((JS.call_method(counter, "get", ["Physical"]) + JS.call_method(counter, "get", ["Special"])) > JS.call_method(counter, "get", ["Status"]))) and (lifeOrbReqs)) else "Leftovers")
	if (((role == "Tera Blast user")) and (JS.includes(PSModsAfdRandomTeamsMod.DEFENSIVE_TERA_BLAST_USERS, JS.getp(species, "id")))):
		return "Leftovers"
	var _f6 = func(m_6 = null):
		return JS.seq(role, (m_6))
	if ((lifeOrbReqs) and (JS.some(["Fast Attacker", "Setup Sweeper", "Tera Blast user", "Wallbreaker"], _f6))):
		return "Life Orb"
	return "Leftovers"

func getLevel(species = null, _unused1 = null):
	if JS.truthy(self.adjustLevel):
		return self.adjustLevel
	var file = (JS.getp(self.randomAFDSets, JS.getp(species, "id")) if JS.truthy(JS.getp(self.randomAFDSets, JS.getp(species, "id"))) else JS.getp(self.randomSets, JS.getp(species, "id")))
	if JS.truthy(JS.getp(file, "level")):
		return JS.getp(file, "level")
	var tier = JS.getp(species, "tier")
	var tierScale = {"Uber": 76, "OU": 80, "UUBL": 81, "UU": 82, "RUBL": 83, "RU": 84, "NUBL": 85, "NU": 86, "PUBL": 87, "PU": 88, "ZU": 88, "NFE": 88}
	return (JS.getp(tierScale, tier) if JS.truthy(JS.getp(tierScale, tier)) else 80)

func getForme(species = null):
	if (JS.type_of(JS.getp(species, "battleOnly")) == "string"):
		return JS.getp(species, "battleOnly")
	if JS.truthy(JS.getp(species, "cosmeticFormes")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "cosmeticFormes")]))
	if JS.includes(["Dudunsparce", "Maushold", "Polteageist", "Sinistcha", "Zarude"], JS.getp(species, "baseSpecies")):
		return self.sample(JS.concat([JS.getp(species, "name")], [JS.getp(species, "otherFormes")]))
	if (JS.getp(species, "baseSpecies") == "Basculin"):
		return ("Basculin" + self.sample(["", "-Blue-Striped"]))
	if (JS.getp(species, "baseSpecies") == "Magearna"):
		return ("Magearna" + self.sample(["", "-Original"]))
	if (JS.getp(species, "baseSpecies") == "Pikachu"):
		return ("Pikachu" + self.sample(["", "-Original", "-Hoenn", "-Sinnoh", "-Unova", "-Kalos", "-Alola", "-Partner", "-World"]))
	return JS.getp(species, "name")

func randomAFDSet(s = null, teamDetails = null, isLead = null, isDoubles = null):
	if teamDetails == null:
		teamDetails = {}
	if isLead == null:
		isLead = false
	if isDoubles == null:
		isDoubles = false
	var species = self.dex.species.get_(s)
	var forme = self.getForme(species)
	if not (JS.truthy(JS.getp(self.randomAFDSets, JS.getp(species, "id")))):
		return self.randomSet(species, teamDetails, isLead, isDoubles)
	var sets = JS.getp(JS.getp(self.randomAFDSets, JS.getp(species, "id")), "sets")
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
		item = self.getItem(ability[0], types, moves, counter, teamDetails, species, isLead, teraType, role)
	var level = self.getLevel(species)
	var srImmunity = (((((ability[0] == "Magic Guard")) or ((item == "Heavy-Duty Boots")))) or ((item == "Hoots")))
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
	var name_ = JS.getp(species, "baseSpecies")
	if (name_ == "Bruxish"):
		name_ = "Brux"
	return {"name": name_, "species": forme, "speciesId": JS.getp(species, "id"), "gender": ("M" if (JS.getp(species, "baseSpecies") == "Greninja") else ((JS.getp(species, "gender") if (JS.getp(species, "gender")) else (("F" if JS.truthy(self.random(2)) else "M"))))), "shiny": self.randomChance(1, 1024), "level": level, "moves": shuffledMoves, "ability": ability[0], "evs": evs, "ivs": ivs, "item": item, "teraType": teraType, "role": role}

func getPokemonCompatibility(species = null, pokemon = null, _unused1 = null):
	var webSetters = ["ariados", "smeargle", "masquerain", "kricketune", "leavanny", "galvantula", "vikavolt", "ribombee", "araquanid", "spidops"]
	var screenSetters = ["meowstic", "grimmsnarl", "ninetalesalola", "abomasnow"]
	var sunSetters = ["ninetales", "torkoal", "groudon", "koraidon"]
	var incompatiblePokemon = [["blissey", "chansey"], ["illumise", "volbeat"], [webSetters, webSetters], [screenSetters, screenSetters], ["toxicroak", sunSetters]]
	var incompatibilityList = incompatiblePokemon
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
	var pokemonList = JS.keys(self.randomSets)
	var afdList = JS.keys(self.randomAFDSets)
	var _f4 = func(x = null):
		var _t3 = JS.getp(self.dex.species.get_(x), "isMega")
		return ((JS.seq(JS.getp(self.dex.species.get_(x), "gen"), 9) if (_t3) else _t3))
	var zaMegaList = JS.filter(JS.keys(self.randomAFDSets), _f4)
	var _t5 = self.getPokemonPool("", pokemon, false, pokemonList)
	var pokemonPool = JS.getp(_t5, 0)
	var baseSpeciesPool = JS.getp(_t5, 1)
	var _t6 = self.getPokemonPool("", pokemon, false, afdList)
	var afdPool = JS.getp(_t6, 0)
	var baseAfdPool = JS.getp(_t6, 1)
	var _t7 = self.getPokemonPool("", pokemon, false, zaMegaList)
	var zaMegaPool = JS.getp(_t7, 0)
	var zaBaseMegaPool = JS.getp(_t7, 1)
	var leadsRemaining = (2 if (JS.getp(self.format, "gameType") == "doubles") else 1)
	while ((JS.truthy(baseSpeciesPool.size())) and ((pokemon.size() < JS.to_num(self.maxTeamSize)))):
		var baseSpecies = null
		var species = null
		if JS.seq(pokemon.size(), 0):
			baseSpecies = self.sampleNoReplace(zaBaseMegaPool)
			species = self.dex.species.get_(self.sample(JS.getp(zaMegaPool, baseSpecies)))
		elif self.randomChance(1, 5):
			baseSpecies = self.sampleNoReplace(baseAfdPool)
			species = self.dex.species.get_(self.sample(JS.getp(afdPool, baseSpecies)))
		else:
			baseSpecies = self.sampleNoReplace(baseSpeciesPool)
			species = self.dex.species.get_(self.sample(JS.getp(pokemonPool, baseSpecies)))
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
		var weakToScald = ((((self.dex.getEffectiveness("Water", species) > 0)) or ((((self.dex.getEffectiveness("Water", species) > -2)) and (JS.includes(types, "Steel"))))))
		var _t8 = JS.round_(JS.div(self.maxTeamSize, 6))
		var limitFactor = (_t8 if JS.truthy(_t8) else 1)
		var skip = false
		var _it9 = types
		var _i10 = 0
		while _i10 < _it9.size():
			var typeName = _it9[_i10]
			_i10 += 1
			if (JS.to_num(JS.getp(typeCount, typeName)) >= (2 * limitFactor)):
				skip = true
				break
		if skip:
			continue
		var _it11 = self.dex.types.names()
		var _i12 = 0
		while _i12 < _it11.size():
			var typeName_2 = _it11[_i12]
			_i12 += 1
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
		var _f13 = func(a = null):
			return JS.includes(["Dry Skin", "Fluffy"], a)
		if ((JS.seq(self.dex.getEffectiveness("Fire", species), 0)) and (JS.truthy(JS.filter(JS.values(JS.getp(species, "abilities")), _f13).size()))):
			if not (JS.truthy(JS.getp(typeWeaknesses, "Fire"))):
				JS.setp(typeWeaknesses, "Fire", 0)
			if (JS.to_num(JS.getp(typeWeaknesses, "Fire")) >= (3 * limitFactor)):
				continue
		if weakToFreezeDry:
			if not (JS.truthy(JS.getp(typeWeaknesses, "Freeze-Dry"))):
				JS.setp(typeWeaknesses, "Freeze-Dry", 0)
			if (JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) >= (4 * limitFactor)):
				continue
		if weakToScald:
			if not (JS.truthy(JS.getp(typeWeaknesses, "Scald"))):
				JS.setp(typeWeaknesses, "Scald", 0)
			if (JS.to_num(JS.getp(typeWeaknesses, "Scald")) >= (4 * limitFactor)):
				continue
		if ((((not (JS.truthy(self.adjustLevel))) and (JS.seq(self.getLevel(species), 100)))) and ((numMaxLevelPokemon >= limitFactor))):
			continue
		if not (self.getPokemonCompatibility(species, pokemon)):
			continue
		if (((null if JS.nullish(potd) else JS.getp(potd, "exists"))) and (((JS.seq(pokemon.size(), 1)) or (JS.seq(self.maxTeamSize, 1))))):
			species = potd
		var set_ = null
		if JS.truthy(leadsRemaining):
			if JS.includes(PSModsAfdRandomTeamsMod.NO_LEAD_POKEMON, JS.getp(species, "baseSpecies")):
				if JS.seq((pokemon.size() + leadsRemaining), self.maxTeamSize):
					continue
				set_ = self.randomAFDSet(species, teamDetails, false)
				pokemon.append(set_)
			else:
				set_ = self.randomAFDSet(species, teamDetails, true)
				JS.unshift(pokemon, [set_])
				leadsRemaining = leadsRemaining - 1
		else:
			set_ = self.randomAFDSet(species, teamDetails, false)
			pokemon.append(set_)
		if JS.seq(pokemon.size(), self.maxTeamSize):
			break
		JS.setp(baseFormes, JS.getp(species, "baseSpecies"), 1)
		var _it14 = types
		var _i15 = 0
		while _i15 < _it14.size():
			var typeName_3 = _it14[_i15]
			_i15 += 1
			if JS.has_key(typeCount, typeName_3):
				JS.setp(typeCount, typeName_3, JS.to_num(JS.getp(typeCount, typeName_3)) + 1)
			else:
				JS.setp(typeCount, typeName_3, 1)
		if JS.has_key(typeComboCount, typeCombo):
			JS.setp(typeComboCount, typeCombo, JS.to_num(JS.getp(typeComboCount, typeCombo)) + 1)
		else:
			JS.setp(typeComboCount, typeCombo, 1)
		var _it16 = self.dex.types.names()
		var _i17 = 0
		while _i17 < _it16.size():
			var typeName_4 = _it16[_i17]
			_i17 += 1
			if (self.dex.getEffectiveness(typeName_4, species) > 0):
				JS.setp(typeWeaknesses, typeName_4, JS.to_num(JS.getp(typeWeaknesses, typeName_4)) + 1)
			if (self.dex.getEffectiveness(typeName_4, species) > 1):
				JS.setp(typeDoubleWeaknesses, typeName_4, JS.to_num(JS.getp(typeDoubleWeaknesses, typeName_4)) + 1)
		if ((JS.includes(["Dry Skin", "Fluffy"], JS.getp(set_, "ability"))) and (JS.seq(self.dex.getEffectiveness("Fire", species), 0))):
			JS.setp(typeWeaknesses, "Fire", JS.to_num(JS.getp(typeWeaknesses, "Fire")) + 1)
		if weakToFreezeDry:
			JS.setp(typeWeaknesses, "Freeze-Dry", JS.to_num(JS.getp(typeWeaknesses, "Freeze-Dry")) + 1)
		if weakToScald:
			JS.setp(typeWeaknesses, "Scald", JS.to_num(JS.getp(typeWeaknesses, "Scald")) + 1)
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
	if (((pokemon.size() < JS.to_num(self.maxTeamSize))) and ((pokemon.size() < 12))):
		JS.throw_error(JS.error(("Could not build a random team for " + JS.string(self.format) + " (seed=" + seed_ + ")"), "Error"))
		return null
	return pokemon

