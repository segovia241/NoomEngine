class_name PSModGen9mnmlimitedsupplyMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen9mnmlimitedsupply/moves.ts.

static var Moves: Dictionary = {
	"terablast": {"inherit": true, "onModifyType": JSFunction.new(PSModGen9mnmlimitedsupplyMoves._terablast_onModifyType_1, true)},
}

static func _terablast_onModifyType_1(battle, move = null, pokemon = null, target = null):
	if pokemon.terastallized:
		JS.setp(move, "type", pokemon.teraType)
	else:
		var _sw1 = pokemon.item
		if JS.seq(_sw1, "dousedrive"):
			JS.setp(move, "type", "Water")
		elif JS.seq(_sw1, "burndrive"):
			JS.setp(move, "type", "Fire")
		elif JS.seq(_sw1, "shockdrive"):
			JS.setp(move, "type", "Electric")
		elif JS.seq(_sw1, "chilldrive"):
			JS.setp(move, "type", "Ice")

