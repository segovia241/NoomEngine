class_name BattleCondition
extends RefCounted
## Condición: estado (brn, par...), clima, volátil, etc. (data/conditions.ts).

var id: String = ""
var name: String = ""
## Duración en turnos (0 = indefinida).
var duration: int = 0
var raw: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleCondition:
	var c := BattleCondition.new()
	c.raw = d
	c.id = key
	c.name = d.get("name", key)
	c.duration = int(d.get("duration", 0))
	return c
