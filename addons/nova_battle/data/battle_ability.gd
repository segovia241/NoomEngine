class_name BattleAbility
extends RefCounted
## Datos estáticos de una habilidad (data/abilities.ts).

var id: String = ""
var name: String = ""
var num: int = 0
var rating: float = 0.0
var flags: Dictionary = {}
var is_nonstandard: String = ""
var raw: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleAbility:
	var a := BattleAbility.new()
	a.raw = d
	a.id = key
	a.name = d.get("name", key)
	a.num = int(d.get("num", 0))
	a.rating = float(d.get("rating", 0.0))
	a.flags = d.get("flags", {})
	a.is_nonstandard = str(d.get("isNonstandard", "")) if d.get("isNonstandard") != null else ""
	return a
