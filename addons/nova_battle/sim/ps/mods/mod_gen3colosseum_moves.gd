class_name PSModGen3colosseumMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen3colosseum/moves.ts.

static var Moves: Dictionary = {
	"perishsong": {"inherit": true, "onTryMove": JSFunction.new(PSModGen3colosseumMoves._perishsong_onTryMove_1, true)},
	"destinybond": {"inherit": true, "onTryMove": JSFunction.new(PSModGen3colosseumMoves._destinybond_onTryMove_2, true)},
}

static func _perishsong_onTryMove_1(battle, attacker = null, defender = null, move = null):
	if JS.seq(attacker.side.pokemonLeft, 1):
		battle.add("-fail", attacker, "move: Perish Song")
		battle.hint("Self KO Clause: The last pokemon on a team cannot use moves that force fainting")
		return false

static func _destinybond_onTryMove_2(battle, attacker = null, defender = null, move = null):
	if JS.seq(attacker.side.pokemonLeft, 1):
		battle.add("-fail", attacker, "move: Perish Song")
		battle.hint("Self KO Clause: The last pokemon on a team cannot use moves that force fainting")
		return false

