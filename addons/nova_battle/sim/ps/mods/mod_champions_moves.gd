class_name PSModChampionsMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/champions/moves.ts.

static var Moves: Dictionary = {
	"absorb": {"inherit": true, "isNonstandard": "Past"},
	"acid": {"inherit": true, "isNonstandard": "Past"},
	"aeroblast": {"inherit": true, "isNonstandard": "Past"},
	"anchorshot": {"inherit": true, "basePower": 90},
	"appleacid": {"inherit": true, "basePower": 90},
	"armthrust": {"inherit": true, "isNonstandard": "Past"},
	"astonish": {"inherit": true, "isNonstandard": "Past"},
	"astralbarrage": {"inherit": true, "basePower": 110, "isNonstandard": "Past"},
	"attackorder": {"inherit": true, "isNonstandard": "Past"},
	"aurorabeam": {"inherit": true, "isNonstandard": "Past"},
	"banefulbunker": {"inherit": true, "pp": 5},
	"beakblast": {"inherit": true, "basePower": 120, "pp": 5},
	"belch": {"inherit": true, "onDisableMove": null},
	"behemothbash": {"inherit": true, "isNonstandard": "Past"},
	"behemothblade": {"inherit": true, "isNonstandard": "Past"},
	"blazingtorque": {"inherit": true, "isNonstandard": "Past"},
	"bleakwindstorm": {"inherit": true, "isNonstandard": "Past"},
	"bloodmoon": {"inherit": true, "basePower": 130, "isNonstandard": "Past"},
	"blueflare": {"inherit": true, "isNonstandard": "Past"},
	"boltbeak": {"inherit": true, "basePower": 80},
	"boltstrike": {"inherit": true, "isNonstandard": "Past"},
	"bonerush": {"inherit": true, "basePower": 30},
	"branchpoke": {"inherit": true, "isNonstandard": "Past"},
	"brine": {"inherit": true, "isNonstandard": "Past"},
	"bubblebeam": {"inherit": true, "isNonstandard": "Past"},
	"burningbulwark": {"inherit": true, "isNonstandard": "Past"},
	"burnup": {"inherit": true, "isNonstandard": JS.NULL},
	"celebrate": {"inherit": true, "isNonstandard": "Past"},
	"chloroblast": {"inherit": true, "isNonstandard": "Past"},
	"clangoroussoul": {"inherit": true, "accuracy": true},
	"collisioncourse": {"inherit": true, "isNonstandard": "Past"},
	"combattorque": {"inherit": true, "isNonstandard": "Past"},
	"confide": {"inherit": true, "isNonstandard": "Past"},
	"confusion": {"inherit": true, "isNonstandard": "Past"},
	"conversion": {"inherit": true, "isNonstandard": "Past"},
	"conversion2": {"inherit": true, "isNonstandard": "Past"},
	"corrosivegas": {"inherit": true, "isNonstandard": JS.NULL},
	"crabhammer": {"inherit": true, "accuracy": 95},
	"crushclaw": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "slicing": 1}},
	"crushgrip": {"inherit": true, "isNonstandard": "Past"},
	"curse": {"inherit": true, "volatileStatus": null, "onModifyMove": JSFunction.new(PSModChampionsMoves._curse_onModifyMove_1, true), "onTryHit": JSFunction.new(PSModChampionsMoves._curse_onTryHit_2, true), "onHit": JSFunction.new(PSModChampionsMoves._curse_onHit_3, true)},
	"cut": {"inherit": true, "isNonstandard": "Past"},
	"darkvoid": {"inherit": true, "isNonstandard": "Past"},
	"defendorder": {"inherit": true, "isNonstandard": "Past"},
	"defensecurl": {"inherit": true, "isNonstandard": "Past"},
	"diamondstorm": {"inherit": true, "isNonstandard": "Past"},
	"direclaw": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "slicing": 1}, "secondary": {"chance": 30, "onHit": JSFunction.new(PSModChampionsMoves._direclaw_onHit_4, true)}},
	"disable": {"inherit": true, "condition": {"inherit": true, "onBeforeMove": JSFunction.new(PSModChampionsMoves._disable_onBeforeMove_5, true)}},
	"disarmingvoice": {"inherit": true, "isNonstandard": "Past"},
	"doodle": {"inherit": true, "isNonstandard": "Past"},
	"doomdesire": {"inherit": true, "isNonstandard": "Past"},
	"doublekick": {"inherit": true, "isNonstandard": "Past"},
	"doubleshock": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "punch": 1}},
	"dragonascent": {"inherit": true, "isNonstandard": "Past"},
	"dragonbreath": {"inherit": true, "isNonstandard": "Past"},
	"dragoncheer": {"inherit": true, "flags": {"bypasssub": 1, "allyanim": 1, "metronome": 1, "sound": 1}},
	"dragonclaw": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "slicing": 1}},
	"dragonenergy": {"inherit": true, "isNonstandard": "Past"},
	"dragonhammer": {"inherit": true, "basePower": 100, "isNonstandard": "Past"},
	"dreameater": {"inherit": true, "isNonstandard": "Past"},
	"dynamaxcannon": {"inherit": true, "isNonstandard": "Past"},
	"echoedvoice": {"inherit": true, "isNonstandard": "Past"},
	"electrify": {"inherit": true, "isNonstandard": JS.NULL},
	"electrodrift": {"inherit": true, "isNonstandard": "Past"},
	"ember": {"inherit": true, "isNonstandard": "Past"},
	"encore": {"inherit": true, "condition": {"inherit": true, "onStart": JSFunction.new(PSModChampionsMoves._encore_onStart_6, true), "onOverrideAction": null}},
	"esperwing": {"inherit": true, "isNonstandard": "Past"},
	"fairywind": {"inherit": true, "isNonstandard": "Past"},
	"fakeout": {"inherit": true, "onDisableMove": JSFunction.new(PSModChampionsMoves._fakeout_onDisableMove_7, true)},
	"falsesurrender": {"inherit": true, "isNonstandard": "Past"},
	"falseswipe": {"inherit": true, "isNonstandard": "Past"},
	"fierywrath": {"inherit": true, "isNonstandard": "Past"},
	"filletaway": {"inherit": true, "isNonstandard": "Past"},
	"firelash": {"inherit": true, "basePower": 90},
	"firepledge": {"inherit": true, "isNonstandard": "Past"},
	"firstimpression": {"inherit": true, "basePower": 100, "onDisableMove": JSFunction.new(PSModChampionsMoves._firstimpression_onDisableMove_8, true)},
	"fishiousrend": {"inherit": true, "basePower": 80},
	"flamewheel": {"inherit": true, "isNonstandard": "Past"},
	"fleurcannon": {"inherit": true, "isNonstandard": "Past"},
	"floralhealing": {"inherit": true, "isNonstandard": "Past"},
	"forcepalm": {"inherit": true, "isNonstandard": "Past"},
	"freezedry": {"inherit": true, "secondary": null},
	"freezeshock": {"inherit": true, "isNonstandard": "Past"},
	"freezingglare": {"inherit": true, "isNonstandard": "Past"},
	"furyattack": {"inherit": true, "isNonstandard": "Past"},
	"furycutter": {"inherit": true, "isNonstandard": "Past"},
	"furyswipes": {"inherit": true, "isNonstandard": "Past"},
	"fusionbolt": {"inherit": true, "isNonstandard": "Past"},
	"fusionflare": {"inherit": true, "isNonstandard": "Past"},
	"geargrind": {"inherit": true, "accuracy": 90, "basePower": 60},
	"glaciallance": {"inherit": true, "isNonstandard": "Past"},
	"glaciate": {"inherit": true, "isNonstandard": "Past"},
	"grasspledge": {"inherit": true, "isNonstandard": "Past"},
	"gravapple": {"inherit": true, "basePower": 90},
	"growl": {"inherit": true, "isNonstandard": "Past"},
	"growth": {"inherit": true, "type": "Grass"},
	"gust": {"inherit": true, "isNonstandard": "Past"},
	"happyhour": {"inherit": true, "isNonstandard": "Past"},
	"harden": {"inherit": true, "isNonstandard": "Past"},
	"headbutt": {"inherit": true, "isNonstandard": "Past"},
	"heartswap": {"inherit": true, "isNonstandard": "Past"},
	"holdback": {"inherit": true, "isNonstandard": "Past"},
	"holdhands": {"inherit": true, "isNonstandard": "Past"},
	"honeclaws": {"inherit": true, "isNonstandard": "Past"},
	"hornattack": {"inherit": true, "isNonstandard": "Past"},
	"howl": {"inherit": true, "flags": {"snatch": 1, "sound": 1, "bypasssub": 1, "metronome": 1}},
	"hydrosteam": {"inherit": true, "isNonstandard": "Past"},
	"hyperdrill": {"inherit": true, "basePower": 120, "isNonstandard": "Past"},
	"hyperspacefury": {"inherit": true, "isNonstandard": "Past"},
	"hyperspacehole": {"inherit": true, "isNonstandard": "Past"},
	"iceburn": {"inherit": true, "isNonstandard": "Past"},
	"incinerate": {"inherit": true, "isNonstandard": "Past"},
	"infernalparade": {"inherit": true, "basePower": 65},
	"ironhead": {"inherit": true, "secondary": {"chance": 20, "volatileStatus": "flinch"}},
	"ivycudgel": {"inherit": true, "isNonstandard": "Past"},
	"judgment": {"inherit": true, "isNonstandard": "Past"},
	"junglehealing": {"inherit": true, "isNonstandard": "Past"},
	"kingsshield": {"inherit": true, "isNonstandard": JS.NULL, "pp": 5},
	"leafage": {"inherit": true, "isNonstandard": "Past"},
	"leer": {"inherit": true, "isNonstandard": "Past"},
	"lick": {"inherit": true, "isNonstandard": "Past"},
	"lightofruin": {"inherit": true, "isNonstandard": JS.NULL},
	"lunarblessing": {"inherit": true, "isNonstandard": "Past"},
	"lunardance": {"inherit": true, "isNonstandard": "Past"},
	"lusterpurge": {"inherit": true, "isNonstandard": "Past"},
	"magicalleaf": {"inherit": true, "isNonstandard": "Past"},
	"magicaltorque": {"inherit": true, "isNonstandard": "Past"},
	"magmastorm": {"inherit": true, "isNonstandard": "Past"},
	"makeitrain": {"inherit": true, "accuracy": 95, "self": {"boosts": {"spa": -2}}},
	"malignantchain": {"inherit": true, "isNonstandard": "Past"},
	"megadrain": {"inherit": true, "isNonstandard": "Past"},
	"megapunch": {"inherit": true, "isNonstandard": "Past"},
	"metalclaw": {"inherit": true, "isNonstandard": "Past", "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "slicing": 1}},
	"meteorassault": {"inherit": true, "basePower": 170, "isNonstandard": JS.NULL},
	"metronome": {"inherit": true, "isNonstandard": "Past"},
	"mightycleave": {"inherit": true, "isNonstandard": "Past"},
	"milkdrink": {"inherit": true, "target": "adjacentAllyOrSelf"},
	"mimic": {"inherit": true, "isNonstandard": "Past"},
	"mist": {"inherit": true, "isNonstandard": "Past"},
	"mistball": {"inherit": true, "isNonstandard": "Past"},
	"moonblast": {"inherit": true, "secondary": {"chance": 10, "boosts": {"spa": -1}}},
	"moongeistbeam": {"inherit": true, "isNonstandard": "Past"},
	"mountaingale": {"inherit": true, "basePower": 120},
	"mysticalpower": {"inherit": true, "isNonstandard": "Past"},
	"nightdaze": {"inherit": true, "basePower": 90},
	"nightslash": {"inherit": true, "pp": 20},
	"nihillight": {"inherit": true, "pp": 5},
	"noretreat": {"inherit": true, "condition": {"onStart": JSFunction.new(PSModChampionsMoves._noretreat_onStart_9, true)}},
	"noxioustorque": {"inherit": true, "isNonstandard": "Past"},
	"obstruct": {"inherit": true, "pp": 5},
	"octolock": {"inherit": true, "isNonstandard": JS.NULL},
	"orderup": {"inherit": true, "isNonstandard": "Past"},
	"originpulse": {"inherit": true, "isNonstandard": "Past"},
	"payday": {"inherit": true, "isNonstandard": "Past"},
	"peck": {"inherit": true, "isNonstandard": "Past"},
	"photongeyser": {"inherit": true, "isNonstandard": "Past"},
	"playnice": {"inherit": true, "isNonstandard": "Past"},
	"poisongas": {"inherit": true, "isNonstandard": "Past"},
	"poisonsting": {"inherit": true, "isNonstandard": "Past"},
	"poisontail": {"inherit": true, "isNonstandard": "Past"},
	"powdersnow": {"inherit": true, "isNonstandard": "Past"},
	"powershift": {"inherit": true, "isNonstandard": JS.NULL},
	"precipiceblades": {"inherit": true, "isNonstandard": "Past"},
	"present": {"inherit": true, "isNonstandard": "Past"},
	"prismaticlaser": {"inherit": true, "isNonstandard": "Past"},
	"protect": {"inherit": true, "pp": 5},
	"psybeam": {"inherit": true, "isNonstandard": "Past"},
	"psyblade": {"inherit": true, "isNonstandard": "Past"},
	"psychoboost": {"inherit": true, "isNonstandard": "Past"},
	"psyshieldbash": {"inherit": true, "basePower": 90},
	"psystrike": {"inherit": true, "isNonstandard": "Past"},
	"purify": {"inherit": true, "pp": 5},
	"ragefist": {"inherit": true},
	"razorleaf": {"inherit": true, "isNonstandard": "Past"},
	"relicsong": {"inherit": true, "isNonstandard": "Past"},
	"retaliate": {"inherit": true, "isNonstandard": "Past"},
	"revelationdance": {"inherit": true, "basePower": 100, "isNonstandard": "Past"},
	"roaroftime": {"inherit": true, "isNonstandard": "Past"},
	"rocksmash": {"inherit": true, "isNonstandard": "Past"},
	"rockthrow": {"inherit": true, "isNonstandard": "Past"},
	"rollout": {"inherit": true, "isNonstandard": "Past"},
	"ruination": {"inherit": true, "isNonstandard": "Past"},
	"sacredfire": {"inherit": true, "isNonstandard": "Past"},
	"saltcure": {"inherit": true, "condition": {"inherit": true, "onResidual": JSFunction.new(PSModChampionsMoves._saltcure_onResidual_10, true)}},
	"sandattack": {"inherit": true, "isNonstandard": "Past"},
	"sandsearstorm": {"inherit": true, "isNonstandard": "Past"},
	"sandstorm": {"inherit": true, "pp": 5},
	"scratch": {"inherit": true, "isNonstandard": "Past"},
	"secretsword": {"inherit": true, "isNonstandard": "Past"},
	"seedflare": {"inherit": true, "isNonstandard": "Past"},
	"shadowclaw": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "metronome": 1, "slicing": 1}},
	"shadowforce": {"inherit": true, "isNonstandard": "Past"},
	"shelltrap": {"inherit": true, "pp": 10},
	"shockwave": {"inherit": true, "isNonstandard": "Past"},
	"shoreup": {"inherit": true, "isNonstandard": "Past"},
	"silktrap": {"inherit": true, "isNonstandard": "Past"},
	"sketch": {"inherit": true, "isNonstandard": "Past"},
	"slam": {"inherit": true, "isNonstandard": "Past"},
	"slash": {"inherit": true, "basePower": 80},
	"sludge": {"inherit": true, "isNonstandard": "Past"},
	"smog": {"inherit": true, "isNonstandard": "Past"},
	"smokescreen": {"inherit": true, "isNonstandard": "Past"},
	"snaptrap": {"inherit": true, "isNonstandard": JS.NULL, "type": "Steel"},
	"snipeshot": {"inherit": true, "basePower": 85},
	"snowscape": {"inherit": true, "pp": 5},
	"spacialrend": {"inherit": true, "isNonstandard": "Past"},
	"spark": {"inherit": true, "isNonstandard": "Past"},
	"spikyshield": {"inherit": true, "pp": 5},
	"spinout": {"inherit": true, "isNonstandard": "Past", "pp": 10},
	"spiritshackle": {"inherit": true, "basePower": 90},
	"splash": {"inherit": true, "isNonstandard": "Past"},
	"springtidestorm": {"inherit": true, "isNonstandard": "Past"},
	"steameruption": {"inherit": true, "isNonstandard": "Past"},
	"stomp": {"inherit": true, "isNonstandard": "Past"},
	"stormthrow": {"inherit": true, "isNonstandard": JS.NULL},
	"strangesteam": {"inherit": true, "isNonstandard": "Past"},
	"strength": {"inherit": true, "isNonstandard": "Past"},
	"strengthsap": {"inherit": true, "pp": 5},
	"stuffcheeks": {"inherit": true, "onDisableMove": null},
	"sunsteelstrike": {"inherit": true, "isNonstandard": "Past"},
	"supersonic": {"inherit": true, "isNonstandard": "Past"},
	"surgingstrikes": {"inherit": true, "isNonstandard": "Past"},
	"swift": {"inherit": true, "isNonstandard": "Past"},
	"syrupbomb": {"inherit": true, "accuracy": 90},
	"tachyoncutter": {"inherit": true, "isNonstandard": "Past"},
	"tackle": {"inherit": true, "isNonstandard": "Past"},
	"tailglow": {"inherit": true, "isNonstandard": "Past"},
	"tailwhip": {"inherit": true, "isNonstandard": "Past"},
	"takedown": {"inherit": true, "isNonstandard": "Past"},
	"takeheart": {"inherit": true, "isNonstandard": "Past"},
	"tarshot": {"inherit": true, "isNonstandard": "Past"},
	"teleport": {"inherit": true, "isNonstandard": "Past"},
	"terablast": {"inherit": true, "isNonstandard": "Past"},
	"terastarstorm": {"inherit": true, "isNonstandard": "Past"},
	"thundercage": {"inherit": true, "isNonstandard": "Past"},
	"thunderclap": {"inherit": true, "isNonstandard": "Past"},
	"thunderouskick": {"inherit": true, "isNonstandard": "Past"},
	"thundershock": {"inherit": true, "isNonstandard": "Past"},
	"toxicthread": {"inherit": true, "boosts": {"spe": -2}},
	"trickortreat": {"inherit": true, "isNonstandard": JS.NULL},
	"tripledive": {"inherit": true, "basePower": 35, "isNonstandard": "Past"},
	"triplekick": {"inherit": true, "isNonstandard": "Past"},
	"tropkick": {"inherit": true, "basePower": 85},
	"twister": {"inherit": true, "isNonstandard": "Past"},
	"vcreate": {"inherit": true, "isNonstandard": "Past"},
	"victorydance": {"inherit": true, "isNonstandard": "Past"},
	"vinewhip": {"inherit": true, "isNonstandard": "Past"},
	"visegrip": {"inherit": true, "isNonstandard": "Past"},
	"watergun": {"inherit": true, "isNonstandard": "Past"},
	"waterpledge": {"inherit": true, "isNonstandard": "Past"},
	"wickedblow": {"inherit": true, "isNonstandard": "Past"},
	"wickedtorque": {"inherit": true, "isNonstandard": "Past"},
	"wildboltstorm": {"inherit": true, "isNonstandard": "Past"},
	"wingattack": {"inherit": true, "isNonstandard": "Past"},
	"wish": {"inherit": true, "pp": 5},
	"withdraw": {"inherit": true, "isNonstandard": "Past"},
	"workup": {"inherit": true, "isNonstandard": "Past"},
}

static func _curse_onModifyMove_1(battle, move = null, source = null, target = null):
	battle.debug("Curse onModifyMove triggered", source, target)
	if not (source.hasType("Ghost")):
		JS.setp(move, "target", "self")
	elif ((not (target)) or ((((not JS.seq(source, target))) and (source.isAlly(target))))):
		JS.setp(move, "target", "randomNormal")

static func _curse_onTryHit_2(battle, target = null, source = null, move = null):
	battle.debug("Curse onTryHit triggered", target, source)
	if ((source.hasType("Ghost")) and (JS.truthy(JS.getp(target.volatiles, "curse")))):
		return false

static func _curse_onHit_3(battle, target = null, source = null):
	battle.debug("Curse onHit triggered", source, target)
	if not (source.hasType("Ghost")):
		return (not not (JS.truthy(battle.boost({"spe": -1, "atk": 1, "def": 1}, source, source))))
	battle.directDamage(JS.div(source.maxhp, 2), source, source)
	if source.isAlly(target):
		var random = battle.getRandomTarget(source, "Curse")
		if not (random):
			return false
		target = random
	JS.del(target.volatiles, "curse")
	target.addVolatile("curse")

static func _direclaw_onHit_4(battle, target = null, source = null):
	var status = battle.sample(["psn", "par", "slp"])
	target.trySetStatus(status, source)

static func _disable_onBeforeMove_5(battle, attacker = null, defender = null, move = null):
	if ((((not (((JS.getp(move, "isZ")) and (JS.getp(move, "isZOrMaxPowered"))))) and (JS.seq(JS.getp(move, "id"), JS.getp(battle.effectState, "move"))))) and (not (JS.truthy(JS.getp(JS.getp(move, "flags"), "cantusetwice"))))):
		battle.add("cant", attacker, "Disable", move)
		return false

static func _encore_onStart_6(battle, target = null):
	var move = target.lastMove
	if ((not (JS.truthy(move))) or (JS.truthy(JS.getp(target.volatiles, "dynamax")))):
		return false
	if ((JS.getp(move, "isMax")) and (JS.truthy(JS.getp(move, "baseMove")))):
		move = battle.dex.moves.get_(JS.getp(move, "baseMove"))
	var moveSlot = target.getMoveData(JS.getp(move, "id"))
	if ((((((((JS.getp(move, "isZ")) or (JS.getp(move, "isMax")))) or (JS.truthy(JS.getp(JS.getp(move, "flags"), "failencore"))))) or (not (JS.truthy(moveSlot))))) or ((JS.to_num(JS.getp(moveSlot, "pp")) <= 0))):
		return false
	JS.setp(battle.effectState, "move", JS.getp(move, "id"))
	battle.add("-start", target, "Encore")
	var action = battle.queue.willMove(target)
	if not (JS.truthy(action)):
		JS.setp(battle.effectState, "duration", JS.to_num(JS.getp(battle.effectState, "duration")) + 1)
	elif (((not JS.seq(JS.getp(action, "moveid"), JS.getp(move, "id")))) and (not (target.hasItem("mentalherb")))):
		battle.queue.changeAction(target, {"choice": "move", "moveid": JS.getp(move, "id")})

static func _fakeout_onDisableMove_7(battle, pokemon = null):
	if JS.truthy(pokemon.activeMoveActions):
		pokemon.disableMove("fakeout")

static func _firstimpression_onDisableMove_8(battle, pokemon = null):
	if JS.truthy(pokemon.activeMoveActions):
		pokemon.disableMove("firstimpression")

static func _noretreat_onStart_9(battle, pokemon = null):
	if not (JS.truthy(pokemon.addVolatile("trapped"))):
		return null
	battle.add("-start", pokemon, "move: No Retreat")

static func _saltcure_onResidual_10(battle, pokemon = null):
	battle.damage(JS.div(pokemon.baseMaxhp, ((8 if pokemon.hasType(["Water", "Steel"]) else 16))))

