class_name PSModGen2stadium2Rulesets
extends RefCounted
## GENERADO por ts2gd.js desde pokemon-showdown/data/mods/gen2stadium2/rulesets.ts.

static var Rulesets: Dictionary = {
	"standardag": {"inherit": true, "ruleset": ["Obtainable", "Team Preview", "Exact HP Mod", "Cancel Mod", "Beat Up Nicknames Mod"]},
	"standard": {"effectType": "ValidatorRule", "name": "Standard", "ruleset": ["Standard AG", "Stadium Sleep Clause", "Freeze Clause Mod", "Self-KO Clause", "Species Clause", "Nickname Clause", "OHKO Clause", "Evasion Moves Clause", "Stadium Items Clause"]},
	"selfkoclause": {"effectType": "Rule", "name": "Self-KO Clause", "desc": "Causes a player to lose the battle if their last Pokemon uses Self-Destruct or Explosion", "onBegin": JSFunction.new(PSModGen2stadium2Rulesets._selfkoclause_onBegin_1, true)},
}

static func _selfkoclause_onBegin_1(battle):
	battle.add("rule", "Self-KO Clause: If a player's last Pokemon uses Self-Destruct/Explosion, they automatically lose")

