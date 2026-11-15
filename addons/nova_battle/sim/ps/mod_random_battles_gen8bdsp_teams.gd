class_name PSRandomBattlesGen8bdspTeamsMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/data/random-battles/gen8bdsp/teams.ts.

static var RECOVERY_MOVES = null
static var CONTRARY_MOVES = null
static var PHYSICAL_SETUP = null
static var SPECIAL_SETUP = null
static var MIXED_SETUP = null
static var SPEED_SETUP = null
static var NO_STAB = null
static var HAZARDS = null

static func _static_init() -> void:
	RECOVERY_MOVES = ["healorder", "milkdrink", "moonlight", "morningsun", "recover", "roost", "shoreup", "slackoff", "softboiled", "strengthsap", "synthesis"]
	CONTRARY_MOVES = ["closecombat", "leafstorm", "overheat", "superpower", "vcreate"]
	PHYSICAL_SETUP = ["bellydrum", "bulkup", "coil", "curse", "dragondance", "honeclaws", "howl", "meditate", "poweruppunch", "screech", "swordsdance"]
	SPECIAL_SETUP = ["calmmind", "chargebeam", "geomancy", "nastyplot", "quiverdance", "tailglow"]
	MIXED_SETUP = ["clangoroussoul", "growth", "happyhour", "holdhands", "noretreat", "shellsmash", "workup"]
	SPEED_SETUP = ["agility", "autotomize", "flamecharge", "rockpolish"]
	NO_STAB = ["accelerock", "aquajet", "beakblast", "bounce", "breakingswipe", "chatter", "clearsmog", "dragontail", "eruption", "explosion", "fakeout", "firstimpression", "flamecharge", "flipturn", "gigaimpact", "iceshard", "icywind", "incinerate", "machpunch", "meteorbeam", "pluck", "pursuit", "quickattack", "reversal", "selfdestruct", "skydrop", "snarl", "suckerpunch", "uturn", "watershuriken", "vacuumwave", "voltswitch", "waterspout"]
	HAZARDS = ["spikes", "stealthrock", "stickyweb", "toxicspikes"]

static func sereneGraceBenefits(move = null):
	var _t1 = ((JS.to_num(JS.getp(JS.getp(move, "secondary"), "chance")) >= 20) if JS.truthy((null if JS.nullish(JS.getp(move, "secondary")) else JS.getp(JS.getp(move, "secondary"), "chance"))) else (null if JS.nullish(JS.getp(move, "secondary")) else JS.getp(JS.getp(move, "secondary"), "chance")))
	return ((JS.to_num(JS.getp(JS.getp(move, "secondary"), "chance")) < 100) if JS.truthy(_t1) else _t1)

