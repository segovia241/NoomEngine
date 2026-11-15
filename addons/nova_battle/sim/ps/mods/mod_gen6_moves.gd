class_name PSModGen6Moves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen6/moves.ts.

static var Moves: Dictionary = {
	"allyswitch": {"inherit": true, "priority": 1},
	"assist": {"inherit": true, "flags": {"noassist": 1, "failcopycat": 1, "nosleeptalk": 1}},
	"copycat": {"inherit": true, "flags": {"noassist": 1, "failcopycat": 1, "nosleeptalk": 1}},
	"darkvoid": {"inherit": true, "accuracy": 80, "onTry": null},
	"destinybond": {"inherit": true, "onPrepareHit": JSFunction.new(PSModGen6Moves._destinybond_onPrepareHit_1, true)},
	"diamondstorm": {"inherit": true, "self": null, "secondary": {"chance": 50, "self": {"boosts": {"def": 1}}}},
	"fellstinger": {"inherit": true, "basePower": 30, "onAfterMoveSecondarySelf": JSFunction.new(PSModGen6Moves._fellstinger_onAfterMoveSecondarySelf_2, true)},
	"flyingpress": {"inherit": true, "basePower": 80},
	"heavyslam": {"inherit": true, "flags": {"contact": 1, "protect": 1, "mirror": 1, "nonsky": 1, "metronome": 1}},
	"leechlife": {"inherit": true, "basePower": 20, "pp": 15},
	"mefirst": {"inherit": true, "flags": {"protect": 1, "bypasssub": 1, "noassist": 1, "failcopycat": 1, "failmefirst": 1, "nosleeptalk": 1}},
	"metronome": {"inherit": true, "flags": {"noassist": 1, "failcopycat": 1, "nosleeptalk": 1}},
	"mistyterrain": {"inherit": true, "condition": {"inherit": true, "onTryAddVolatile": null}},
	"mysticalfire": {"inherit": true, "basePower": 65},
	"naturepower": {"inherit": true, "flags": {"nosleeptalk": 1, "noassist": 1, "failcopycat": 1}},
	"paraboliccharge": {"inherit": true, "basePower": 50},
	"partingshot": {"inherit": true, "onHit": JSFunction.new(PSModGen6Moves._partingshot_onHit_3, true)},
	"phantomforce": {"inherit": true, "flags": {"contact": 1, "charge": 1, "mirror": 1, "metronome": 1, "nosleeptalk": 1, "noassist": 1, "failinstruct": 1, "minimize": 1}},
	"powder": {"inherit": true, "condition": {"inherit": true, "onTryMovePriority": 1}},
	"rockblast": {"inherit": true, "flags": {"protect": 1, "mirror": 1, "metronome": 1}},
	"shadowforce": {"inherit": true, "flags": {"contact": 1, "charge": 1, "mirror": 1, "metronome": 1, "nosleeptalk": 1, "noassist": 1, "failinstruct": 1, "minimize": 1}},
	"sheercold": {"inherit": true, "ohko": true},
	"sleeptalk": {"inherit": true, "flags": {"nosleeptalk": 1, "noassist": 1, "failcopycat": 1}},
	"stockpile": {"inherit": true, "condition": {"noCopy": true, "onStart": JSFunction.new(PSModGen6Moves._stockpile_onStart_4, true), "onRestart": JSFunction.new(PSModGen6Moves._stockpile_onRestart_5, true), "onEnd": JSFunction.new(PSModGen6Moves._stockpile_onEnd_6, true)}},
	"suckerpunch": {"inherit": true, "basePower": 80},
	"swagger": {"inherit": true, "accuracy": 90},
	"tackle": {"inherit": true, "basePower": 50},
	"thousandarrows": {"inherit": true, "isNonstandard": "Unobtainable"},
	"thousandwaves": {"inherit": true, "isNonstandard": "Unobtainable"},
	"thunderwave": {"inherit": true, "accuracy": 100},
	"watershuriken": {"inherit": true, "category": "Physical"},
	"wideguard": {"inherit": true, "condition": {"inherit": true, "onTryHit": JSFunction.new(PSModGen6Moves._wideguard_onTryHit_7, true)}},
}

static func _destinybond_onPrepareHit_1(battle, pokemon = null):
	pokemon.removeVolatile("destinybond")

static func _fellstinger_onAfterMoveSecondarySelf_2(battle, pokemon = null, target = null, move = null):
	if ((((not (target)) or (target.fainted))) or ((JS.to_num(target.hp) <= 0))):
		battle.boost({"atk": 2}, pokemon, pokemon, move)

static func _partingshot_onHit_3(battle, target = null, source = null):
	battle.boost({"atk": -1, "spa": -1}, target, source)

static func _stockpile_onStart_4(battle, target = null):
	JS.setp(battle.effectState, "layers", 1)
	battle.add("-start", target, ("stockpile" + JS.string(JS.getp(battle.effectState, "layers"))))
	battle.boost({"def": 1, "spd": 1}, target, target)

static func _stockpile_onRestart_5(battle, target = null):
	if (JS.to_num(JS.getp(battle.effectState, "layers")) >= 3):
		return false
	JS.setp(battle.effectState, "layers", JS.to_num(JS.getp(battle.effectState, "layers")) + 1)
	battle.add("-start", target, ("stockpile" + JS.string(JS.getp(battle.effectState, "layers"))))
	battle.boost({"def": 1, "spd": 1}, target, target)

static func _stockpile_onEnd_6(battle, target = null):
	var layers = (JS.to_num(JS.getp(battle.effectState, "layers")) * -1)
	JS.setp(battle.effectState, "layers", 0)
	battle.boost({"def": layers, "spd": layers}, target, target)
	battle.add("-end", target, "Stockpile")

static func _wideguard_onTryHit_7(battle, target = null, source = null, move = null):
	if (((JS.getp(move, "category") == "Status")) or ((((not ((null if JS.nullish(move) else JS.getp(move, "target")) == "allAdjacent"))) and ((not (JS.getp(move, "target") == "allAdjacentFoes")))))):
		return null
	if battle.checkMoveBypassesProtect(move, source, target, false):
		return null
	battle.add("-activate", target, "move: Wide Guard")
	var lockedmove = source.getVolatile("lockedmove")
	if JS.truthy(lockedmove):
		if JS.seq(JS.getp(JS.getp(source.volatiles, "lockedmove"), "duration"), 2):
			JS.del(source.volatiles, "lockedmove")
	return JS.NULL

