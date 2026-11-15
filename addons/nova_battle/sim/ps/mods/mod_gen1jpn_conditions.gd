class_name PSModGen1jpnConditions
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen1jpn/conditions.ts.

static var Conditions: Dictionary = {
	"invulnerability": {"name": "invulnerability", "onInvulnerability": JSFunction.new(PSModGen1jpnConditions._invulnerability_onInvulnerability_1, true)},
}

static func _invulnerability_onInvulnerability_1(battle, target = null, source = null, move = null):
	if JS.seq(target, source):
		return true
	if ((((JS.seq(JS.getp(move, "id"), "swift")) and (JS.truthy(JS.getp(target.volatiles, "substitute"))))) or (JS.seq(JS.getp(move, "id"), "transform"))):
		return true
	battle.add("-message", (("The foe " + target.name) + " can't be hit while invulnerable!"))
	return false

