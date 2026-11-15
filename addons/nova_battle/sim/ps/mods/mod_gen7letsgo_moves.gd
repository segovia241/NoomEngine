class_name PSModGen7letsgoMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen7letsgo/moves.ts.

static var Moves: Dictionary = {
	"absorb": {"inherit": true, "basePower": 40, "pp": 15},
	"baddybad": {"inherit": true, "isNonstandard": JS.NULL},
	"bouncybubble": {"inherit": true, "isNonstandard": JS.NULL},
	"buzzybuzz": {"inherit": true, "isNonstandard": JS.NULL},
	"doubleironbash": {"inherit": true, "isNonstandard": JS.NULL, "flags": {"contact": 1, "protect": 1, "mirror": 1, "punch": 1, "minimize": 1}},
	"floatyfall": {"inherit": true, "isNonstandard": JS.NULL},
	"freezyfrost": {"inherit": true, "isNonstandard": JS.NULL},
	"glitzyglow": {"inherit": true, "isNonstandard": JS.NULL},
	"megadrain": {"inherit": true, "basePower": 75, "pp": 10},
	"metronome": {"inherit": true, "onHit": JSFunction.new(PSModGen7letsgoMoves._metronome_onHit_1, true)},
	"sappyseed": {"inherit": true, "isNonstandard": JS.NULL},
	"sizzlyslide": {"inherit": true, "isNonstandard": JS.NULL},
	"solarbeam": {"inherit": true, "basePower": 200},
	"sparklyswirl": {"inherit": true, "isNonstandard": JS.NULL},
	"splishysplash": {"inherit": true, "isNonstandard": JS.NULL},
	"skyattack": {"inherit": true, "basePower": 200},
	"teleport": {"inherit": true, "priority": -6, "selfSwitch": true, "onTry": JSFunction.new(PSModGen7letsgoMoves._teleport_onTry_2, true)},
	"zippyzap": {"inherit": true, "isNonstandard": JS.NULL},
}

static func _metronome_onHit_1(battle, target = null):
	var _f3 = func(move = null):
		var _t1 = (((not (JS.getp(move, "isNonstandard"))) or ((JS.getp(move, "isNonstandard") == "Unobtainable"))))
		var _t2 = (JS.getp(JS.getp(move, "flags"), "metronome") if (_t1) else _t1)
		return ((JS.seq(JS.getp(move, "gen"), 1) if JS.truthy(_t2) else _t2))
	var moves = JS.filter(battle.dex.moves.all(), _f3)
	var randomMove = ""
	if JS.truthy(moves.size()):
		var _f4 = func(a = null, b = null):
			return (JS.getp(a, "num") - JS.getp(b, "num"))
		JS.sort(moves, _f4)
		randomMove = JS.getp(battle.sample(moves), "id")
	if not (randomMove):
		return false
	battle.actions.useMove(randomMove, target)

static func _teleport_onTry_2(battle, source = null):
	return (not not (JS.truthy(battle.canSwitch(source.side))))

