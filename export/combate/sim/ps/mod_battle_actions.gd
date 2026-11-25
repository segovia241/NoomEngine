class_name PSBattleActionsMod
extends RefCounted
## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/sim/battle-actions.ts.

static var CHOOSABLE_TARGETS = null

static func _static_init() -> void:
	CHOOSABLE_TARGETS = JSSet.new(["normal", "any", "adjacentAlly", "adjacentAllyOrSelf", "adjacentFoe"])

