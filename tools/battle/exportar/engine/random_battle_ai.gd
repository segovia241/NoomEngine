class_name RandomBattleAI
extends BattleAI

var _bot: PSRandomPlayerAI
var _choice := ""


func _init(seed_text: String = "", mechanics_chance: float = 0.0, move_chance: float = 1.0) -> void:
	var options := {"mega": mechanics_chance, "move": move_chance}
	if not seed_text.is_empty():
		options["seed"] = seed_text
	_bot = PSRandomPlayerAI.new(_capture, options)


func choose(request: BattleRequest) -> String:
	if request.is_wait():
		return ""
	_choice = ""
	_bot.receiveRequest(request.raw.duplicate(true))
	return _choice if not _choice.is_empty() else "default"


func _capture(choice: Variant) -> void:
	_choice = JS.string(choice)
