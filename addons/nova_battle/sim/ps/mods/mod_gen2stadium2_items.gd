class_name PSModGen2stadium2Items
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2stadium2/items.ts.

static var Items: Dictionary = {
	"dragonfang": {"inherit": true, "onModifyDamage": JSFunction.new(PSModGen2stadium2Items._dragonfang_onModifyDamage_1, true)},
	"dragonscale": {"inherit": true, "onModifyDamage": null},
}

static func _dragonfang_onModifyDamage_1(battle, damage = null, source = null, target = null, move = null):
	if ((null if JS.nullish(move) else JS.getp(move, "type")) == "Dragon"):
		return (damage * 1.1)

