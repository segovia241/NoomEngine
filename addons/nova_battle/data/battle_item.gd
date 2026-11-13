class_name BattleItem
extends RefCounted
## Datos estáticos de un objeto (data/items.ts).

var id: String = ""
var name: String = ""
var num: int = 0
var is_berry: bool = false
var is_gem: bool = false
var is_pokeball: bool = false
var fling: Dictionary = {}
var natural_gift: Dictionary = {}
var mega_stone: Variant = null
var is_nonstandard: String = ""
var raw: Dictionary = {}


static func from_dict(key: String, d: Dictionary) -> BattleItem:
	var i := BattleItem.new()
	i.raw = d
	i.id = key
	i.name = d.get("name", key)
	i.num = int(d.get("num", 0))
	i.is_berry = bool(d.get("isBerry", false))
	i.is_gem = bool(d.get("isGem", false))
	i.is_pokeball = bool(d.get("isPokeball", false))
	i.fling = d.get("fling", {})
	i.natural_gift = d.get("naturalGift", {})
	i.mega_stone = d.get("megaStone", null)
	i.is_nonstandard = str(d.get("isNonstandard", "")) if d.get("isNonstandard") != null else ""
	return i
