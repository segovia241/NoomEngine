class_name PSModSharingiscaringMoves
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/sharingiscaring/moves.ts.

static var Moves: Dictionary = {
	"poltergeist": {"inherit": true, "onTry": JSFunction.new(PSModSharingiscaringMoves._poltergeist_onTry_1, true)},
}

static func _poltergeist_onTry_1(battle, source = null, target = null):
	var _f1 = func(volatile = null):
		return volatile.begins_with("item:")
	return ((not (not (JS.truthy(target.item)))) or (JS.some(JS.keys(target.volatiles), _f1)))

