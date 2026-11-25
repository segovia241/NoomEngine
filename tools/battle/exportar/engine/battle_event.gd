class_name BattleEvent
extends RefCounted

var type := ""
var args := PackedStringArray()
var actor := ""
var from := ""
var of := ""
var tags := {}
var line := ""
var private_side := ""
var public_event: BattleEvent = null

static var _ident_regex: RegEx


static func parse(text: String) -> BattleEvent:
	var event := BattleEvent.new()
	event.line = text
	if not text.begins_with("|"):
		event.type = "text"
		event.args.append(text)
		return event
	var parts := text.substr(1).split("|")
	event.type = parts[0]
	for i in range(1, parts.size()):
		var part := parts[i]
		var close := part.find("]")
		if part.begins_with("[") and close > 1:
			var key := part.substr(1, close - 1)
			var value := part.substr(close + 1).strip_edges()
			match key:
				"from":
					event.from = value
				"of":
					event.of = value
				_:
					event.tags[key] = value
		else:
			event.args.append(part)
	if not event.args.is_empty() and is_pokemon_ident(event.args[0]):
		event.actor = event.args[0]
	return event


static func is_pokemon_ident(text: String) -> bool:
	if _ident_regex == null:
		_ident_regex = RegEx.create_from_string("^p[1-4][a-z]?: ")
	return _ident_regex.search(text) != null


func arg(index: int, default: String = "") -> String:
	return args[index] if index < args.size() else default


func has_tag(key: String) -> bool:
	return tags.has(key)


func actor_side() -> String:
	return actor.substr(0, 2)


func actor_slot() -> String:
	var colon := actor.find(":")
	return actor.substr(2, colon - 2) if colon > 2 else ""


func actor_name() -> String:
	var colon := actor.find(": ")
	return actor.substr(colon + 2) if colon >= 0 else actor


func is_private() -> bool:
	return not private_side.is_empty()


func _to_string() -> String:
	return line
