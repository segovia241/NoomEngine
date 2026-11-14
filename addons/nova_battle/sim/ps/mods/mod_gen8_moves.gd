class_name PSModGen8Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen8/moves.ts.

static var Moves: Dictionary = {
	"allyswitch": {"inherit": true, "onPrepareHit": null},
	"anchorshot": {"inherit": true, "isNonstandard": JS.NULL},
	"aromatherapy": {"inherit": true, "isNonstandard": JS.NULL},
	"assist": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"auroraveil": {"inherit": true, "onTry": JSFunction.new(PSModGen8Moves._auroraveil_onTry_1, true)},
	"autotomize": {"inherit": true, "isNonstandard": JS.NULL},
	"beakblast": {"inherit": true, "isNonstandard": "Past"},
	"belch": {"inherit": true, "flags": {"protect": 1, "failmefirst": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"blizzard": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen8Moves._blizzard_onModifyMove_2, true)},
	"boltbeak": {"inherit": true, "isNonstandard": JS.NULL},
	"bonemerang": {"inherit": true, "isNonstandard": JS.NULL},
	"burnup": {"inherit": true, "isNonstandard": JS.NULL},
	"celebrate": {"inherit": true, "flags": {"nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"charge": {"inherit": true, "condition": {"inherit": true, "onMoveAborted": JSFunction.new(PSModGen8Moves._charge_onMoveAborted_3, true), "onAfterMove": JSFunction.new(PSModGen8Moves._charge_onAfterMove_4, true)}},
	"chatter": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "sound": 1, "distance": 1, "bypasssub": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1, "failmefirst": 1, "nosleeptalk": 1, "failmimic": 1, "nosketch": 1}},
	"copycat": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"coreenforcer": {"inherit": true, "isNonstandard": JS.NULL},
	"corrosivegas": {"inherit": true, "isNonstandard": JS.NULL},
	"craftyshield": {"inherit": true, "isNonstandard": JS.NULL},
	"curse": {"inherit": true, "onModifyMove": JSFunction.new(PSModGen8Moves._curse_onModifyMove_5, true), "target": "randomNormal"},
	"cut": {"inherit": true, "isNonstandard": JS.NULL},
	"darkvoid": {"inherit": true, "isNonstandard": "Past", "flags": {"protect": 1, "reflectable": 1, "mirror": 1, "metronome": 1}},
	"doubleironbash": {"inherit": true, "isNonstandard": JS.NULL},
	"dragonhammer": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1}},
	"dualchop": {"inherit": true, "isNonstandard": JS.NULL},
	"electrify": {"inherit": true, "isNonstandard": JS.NULL},
	"eternabeam": {"inherit": true, "flags": {"recharge": 1, "protect": 1, "mirror": 1, "failinstruct": 1}, "isNonstandard": JS.NULL},
	"fishiousrend": {"inherit": true, "isNonstandard": JS.NULL},
	"flowershield": {"inherit": true, "isNonstandard": JS.NULL},
	"fly": {"inherit": true, "onTryMove": JSFunction.new(PSModGen8Moves._fly_onTryMove_6, true)},
	"futuresight": {"inherit": true, "flags": {"metronome": 1, "futuremove": 1}},
	"geargrind": {"inherit": true, "isNonstandard": JS.NULL},
	"gearup": {"inherit": true, "isNonstandard": JS.NULL},
	"geomancy": {"inherit": true, "isNonstandard": JS.NULL},
	"glaciallance": {"inherit": true, "basePower": 130},
	"gmaxbefuddle": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxcannonade": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxcentiferno": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxchistrike": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxcuddle": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxdepletion": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxdrumsolo": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxfinale": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxfireball": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxfoamburst": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxgoldrush": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxgravitas": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxhydrosnipe": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxmalodor": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxmeltdown": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxoneblow": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxrapidflow": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxreplenish": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxresonance": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxsandblast": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxsmite": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxsnooze": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxsteelsurge": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxstonesurge": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxstunshock": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxsweetness": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxtartness": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxterror": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxvinelash": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxvolcalith": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxvoltcrash": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxwildfire": {"inherit": true, "isNonstandard": "Gmax"},
	"gmaxwindrage": {"inherit": true, "isNonstandard": "Gmax"},
	"grassyglide": {"inherit": true, "basePower": 70},
	"grudge": {"inherit": true, "isNonstandard": JS.NULL},
	"hail": {"inherit": true, "isNonstandard": JS.NULL},
	"headcharge": {"inherit": true, "isNonstandard": JS.NULL},
	"heartswap": {"inherit": true, "isNonstandard": "Past"},
	"holdback": {"inherit": true, "isNonstandard": JS.NULL},
	"holdhands": {"inherit": true, "isNonstandard": JS.NULL, "flags": {"bypasssub": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"hyperspacefury": {"inherit": true, "isNonstandard": "Past", "flags": {"mirror": 1, "bypasssub": 1}},
	"hyperspacehole": {"inherit": true, "isNonstandard": "Past"},
	"icehammer": {"inherit": true, "isNonstandard": "Past"},
	"judgment": {"inherit": true, "isNonstandard": "Past"},
	"kinesis": {"inherit": true, "isNonstandard": JS.NULL},
	"kingsshield": {"inherit": true, "isNonstandard": JS.NULL},
	"landswrath": {"inherit": true, "isNonstandard": JS.NULL},
	"laserfocus": {"inherit": true, "isNonstandard": JS.NULL},
	"leaftornado": {"inherit": true, "isNonstandard": JS.NULL},
	"lovelykiss": {"inherit": true, "isNonstandard": JS.NULL},
	"lusterpurge": {"inherit": true, "basePower": 70},
	"magiccoat": {"inherit": true, "isNonstandard": JS.NULL},
	"matblock": {"inherit": true, "isNonstandard": JS.NULL},
	"maxairstream": {"inherit": true, "isNonstandard": JS.NULL},
	"maxdarkness": {"inherit": true, "isNonstandard": JS.NULL},
	"maxflare": {"inherit": true, "isNonstandard": JS.NULL},
	"maxflutterby": {"inherit": true, "isNonstandard": JS.NULL},
	"maxgeyser": {"inherit": true, "isNonstandard": JS.NULL},
	"maxguard": {"inherit": true, "isNonstandard": JS.NULL},
	"maxhailstorm": {"inherit": true, "isNonstandard": JS.NULL},
	"maxknuckle": {"inherit": true, "isNonstandard": JS.NULL},
	"maxlightning": {"inherit": true, "isNonstandard": JS.NULL},
	"maxmindstorm": {"inherit": true, "isNonstandard": JS.NULL},
	"maxooze": {"inherit": true, "isNonstandard": JS.NULL},
	"maxovergrowth": {"inherit": true, "isNonstandard": JS.NULL},
	"maxphantasm": {"inherit": true, "isNonstandard": JS.NULL},
	"maxquake": {"inherit": true, "isNonstandard": JS.NULL},
	"maxrockfall": {"inherit": true, "isNonstandard": JS.NULL},
	"maxstarfall": {"inherit": true, "isNonstandard": JS.NULL},
	"maxsteelspike": {"inherit": true, "isNonstandard": JS.NULL},
	"maxstrike": {"inherit": true, "isNonstandard": JS.NULL},
	"maxwyrmwind": {"inherit": true, "isNonstandard": JS.NULL},
	"mefirst": {"inherit": true, "flags": {"protect": 1, "bypasssub": 1, "failencore": 1, "failmefirst": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"meteorassault": {"inherit": true, "isNonstandard": JS.NULL},
	"metronome": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"milkdrink": {"inherit": true, "pp": 10},
	"mindblown": {"inherit": true, "isNonstandard": JS.NULL},
	"mindreader": {"inherit": true, "isNonstandard": JS.NULL},
	"mirrorcoat": {"inherit": true, "flags": {"protect": 1, "failmefirst": 1, "noassist": 1, "failcopycat": 1}},
	"mirrormove": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"mistball": {"inherit": true, "basePower": 70},
	"multiattack": {"inherit": true, "isNonstandard": JS.NULL},
	"naturepower": {"inherit": true, "isNonstandard": JS.NULL, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"naturesmadness": {"inherit": true, "isNonstandard": JS.NULL},
	"oblivionwing": {"inherit": true, "isNonstandard": JS.NULL},
	"obstruct": {"inherit": true, "isNonstandard": JS.NULL},
	"octazooka": {"inherit": true, "isNonstandard": JS.NULL},
	"octolock": {"inherit": true, "isNonstandard": JS.NULL},
	"plasmafists": {"inherit": true, "isNonstandard": JS.NULL},
	"poweruppunch": {"inherit": true, "isNonstandard": JS.NULL},
	"psychoboost": {"inherit": true, "isNonstandard": "Past"},
	"psychoshift": {"inherit": true, "isNonstandard": JS.NULL},
	"purify": {"inherit": true, "isNonstandard": JS.NULL},
	"recover": {"inherit": true, "pp": 10},
	"relicsong": {"inherit": true, "isNonstandard": "Past"},
	"rest": {"inherit": true, "pp": 10},
	"revelationdance": {"inherit": true, "isNonstandard": "Past"},
	"revenge": {"inherit": true, "isNonstandard": JS.NULL},
	"roost": {"inherit": true, "pp": 10},
	"searingshot": {"inherit": true, "isNonstandard": JS.NULL},
	"secretsword": {"inherit": true, "isNonstandard": JS.NULL},
	"seedflare": {"inherit": true, "isNonstandard": "Past"},
	"shadowbone": {"inherit": true, "isNonstandard": JS.NULL},
	"shelltrap": {"inherit": true, "isNonstandard": JS.NULL},
	"shoreup": {"inherit": true, "pp": 10},
	"sketch": {"inherit": true, "isNonstandard": "Past"},
	"skullbash": {"inherit": true, "isNonstandard": JS.NULL},
	"slackoff": {"inherit": true, "pp": 10},
	"sleeptalk": {"inherit": true, "flags": {"failencore": 1, "nosleeptalk": 1, "noassist": 1, "failcopycat": 1, "failinstruct": 1}},
	"snaptrap": {"inherit": true, "isNonstandard": JS.NULL},
	"softboiled": {"inherit": true, "pp": 10},
	"spectralthief": {"inherit": true, "isNonstandard": JS.NULL},
	"stickyweb": {"inherit": true, "condition": {"inherit": true, "onSwitchIn": JSFunction.new(PSModGen8Moves._stickyweb_onSwitchIn_7, true)}},
	"stormthrow": {"inherit": true, "isNonstandard": JS.NULL},
	"submission": {"inherit": true, "isNonstandard": JS.NULL},
	"tailglow": {"inherit": true, "isNonstandard": "Past"},
	"technoblast": {"inherit": true, "isNonstandard": JS.NULL},
	"thousandarrows": {"inherit": true, "isNonstandard": JS.NULL},
	"thousandwaves": {"inherit": true, "isNonstandard": JS.NULL},
	"toxicthread": {"inherit": true, "isNonstandard": "Past"},
	"trickortreat": {"inherit": true, "isNonstandard": JS.NULL},
	"vcreate": {"inherit": true, "isNonstandard": JS.NULL},
	"venomdrench": {"inherit": true, "isNonstandard": JS.NULL},
	"vitalthrow": {"inherit": true, "isNonstandard": JS.NULL},
	"wickedblow": {"inherit": true, "basePower": 80},
}

static func _auroraveil_onTry_1(battle):
	return battle.field.isWeather("hail")

static func _blizzard_onModifyMove_2(battle, move = null):
	if battle.field.isWeather("hail"):
		JS.setp(move, "accuracy", true)

static func _charge_onMoveAborted_3(battle, pokemon = null, target = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), "charge")):
		pokemon.removeVolatile("charge")

static func _charge_onAfterMove_4(battle, pokemon = null, target = null, move = null):
	if (not JS.seq(JS.getp(move, "id"), "charge")):
		pokemon.removeVolatile("charge")

static func _curse_onModifyMove_5(battle, move = null, source = null, target = null):
	if not (source.hasType("Ghost")):
		JS.setp(move, "target", "self")
	elif not (target):
		JS.setp(move, "target", "randomNormal")

static func _fly_onTryMove_6(battle, attacker = null, defender = null, move = null):
	if attacker.removeVolatile(JS.getp(move, "id")):
		return null
	battle.add("-prepare", attacker, JS.getp(move, "name"))
	if not (JS.truthy(battle.runEvent("ChargeMove", attacker, defender, move))):
		return null
	if (battle.sides.size() > 2):
		var animatedTarget = JS.getp(JS.getp(attacker.getMoveTargets(battle.dex.getActiveMove("aerialace"), defender), "targets"), 0)
		if animatedTarget:
			battle.hint((JS.getp(move, "name") + "'s animation targeted " + animatedTarget.name))
	attacker.addVolatile("twoturnmove", defender)
	return JS.NULL

static func _stickyweb_onSwitchIn_7(battle, pokemon = null):
	if ((not (pokemon.isGrounded())) or (pokemon.hasItem("heavydutyboots"))):
		return null
	battle.add("-activate", pokemon, "move: Sticky Web")
	battle.boost({"spe": -1}, pokemon, JS.getp(battle.effectState, "source"), battle.dex.getActiveMove("stickyweb"))

