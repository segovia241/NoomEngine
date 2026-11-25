class_name BattleEngine
extends RefCounted

signal update(events: Array[BattleEvent])
signal request(side: String, request: BattleRequest)
signal ended(winner: String)
signal choice_rejected(side: String, message: String)

const SINGLES := "gen9customgame"
const DOUBLES := "gen9doublescustomgame"
const SIDES: Array[String] = ["p1", "p2"]
const MEGA_RAYQUAZA_RULE := "+Past"

var format := ""
var battle_seed := ""
var winner := ""
var is_ended := false
var battle_log := PackedStringArray()
var requests: Dictionary = {}

var _stream: PSBattleStream
var _ais: Dictionary = {}
var _queue: Array[String] = []
var _log_position := 0
var _running := false
var _dynamax := true
var _ended_emitted := false


static func warm_up() -> void:
	var engine := BattleEngine.new()
	var team := "Pikachu\n- Thunder Shock"
	engine.set_ai("p1", RandomBattleAI.new("1,2,3,4"))
	engine.set_ai("p2", RandomBattleAI.new("5,6,7,8"))
	engine.start(SINGLES, {"p1": team, "p2": team}, "1,1,1,1")


static func random_seed() -> String:
	return PSPRNG.generateSeed()


static func format_id(base_format: String, mega_rayquaza: bool = true) -> String:
	if not mega_rayquaza:
		return base_format
	return base_format + ("," if base_format.contains("@@@") else "@@@") + MEGA_RAYQUAZA_RULE


static func pack_team(team: Variant) -> String:
	if team is Array:
		return JS.string(PSTeamsMod.Teams.pack(team))
	var text := String(team).strip_edges()
	if text.is_empty():
		push_error("BattleEngine: empty team")
		return ""
	if text.contains("|"):
		return text
	return JS.string(PSTeamsMod.Teams.pack(PSTeamsMod.Teams.call("import", text)))


func start(battle_format: String, teams: Dictionary, seed_text: String = "", options: Dictionary = {}) -> void:
	format = format_id(battle_format, options.get("mega_rayquaza", true))
	battle_seed = seed_text if not seed_text.is_empty() else random_seed()
	_dynamax = options.get("dynamax", true)
	winner = ""
	is_ended = false
	battle_log = PackedStringArray()
	_ended_emitted = false
	requests.clear()
	_queue.clear()
	_log_position = 0
	_stream = PSBattleStream.new()
	_stream.message.connect(_on_message)
	var names: Dictionary = options.get("names", {})
	_queue.append(">start " + JS.json_stringify({"formatid": format, "seed": battle_seed}))
	for side in SIDES:
		var player := {"name": String(names.get(side, side.to_upper())), "team": pack_team(teams.get(side, ""))}
		_queue.append(">player %s %s" % [side, JS.json_stringify(player)])
	run()


func set_ai(side: String, ai: BattleAI) -> void:
	if ai == null:
		_ais.erase(side)
	else:
		_ais[side] = ai
	if requests.has(side) and ai != null:
		_ask_ai(side, requests[side])
		run()


func choose(side: String, choice: String) -> void:
	if is_ended:
		return
	_queue.append(">%s %s" % [side, choice])
	run()


func undo(side: String) -> void:
	choose(side, "undo")


func run() -> void:
	if _running or _stream == null:
		return
	_running = true
	while not _queue.is_empty():
		var input: String = _queue.pop_front()
		_stream.write(input)
		if input.begins_with(">player p2 "):
			_apply_options()
	_running = false


func is_waiting_for(side: String) -> bool:
	return requests.has(side) and not _ais.has(side) and not (requests[side] as BattleRequest).is_wait()


func raw_log() -> PackedStringArray:
	return PackedStringArray(_stream.get_log()) if _stream != null else PackedStringArray()


func turn() -> int:
	return int(_stream.battle.turn) if _stream != null and _stream.battle != null else 0


func _apply_options() -> void:
	if not _dynamax or _stream.battle == null:
		return
	for side_id in SIDES:
		var side: Variant = _stream.battle.getSide(side_id)
		side.dynamaxUsed = false
		side._dyn["canDynamaxNow"] = func() -> bool: return not side.dynamaxUsed


func _on_message(type: String, data: String) -> void:
	match type:
		"update":
			_flush_log()
		"sideupdate":
			var parts := PSUtils.splitFirst(data, "\n")
			var side: String = parts[0]
			for line in String(parts[1]).split("\n"):
				if line.begins_with("|request|"):
					var parsed: Variant = JS.json_parse(line.substr(9))
					if parsed is Dictionary:
						_on_request(side, BattleRequest.from_dict(side, parsed))
				elif line.begins_with("|error|"):
					_on_error(side, line.substr(7))


func _flush_log() -> void:
	var lines: Array = _stream.get_log()
	if lines.size() <= _log_position:
		return
	var events: Array[BattleEvent] = []
	var i := _log_position
	while i < lines.size():
		var text := String(lines[i])
		if text.begins_with("|split|") and i + 2 < lines.size():
			var secret := BattleEvent.parse(String(lines[i + 1]))
			secret.private_side = text.substr(7)
			secret.public_event = BattleEvent.parse(String(lines[i + 2]))
			events.append(secret)
			battle_log.append(secret.line)
			i += 3
			continue
		var event := BattleEvent.parse(text)
		events.append(event)
		battle_log.append(text)
		if event.type == "win":
			winner = event.arg(0)
			is_ended = true
		elif event.type == "tie":
			is_ended = true
		i += 1
	_log_position = lines.size()
	update.emit(events)
	if is_ended and not _ended_emitted:
		_ended_emitted = true
		requests.clear()
		ended.emit(winner)


func _on_request(side: String, battle_request: BattleRequest) -> void:
	requests[side] = battle_request
	if _ais.has(side):
		_ask_ai(side, battle_request)
	else:
		request.emit(side, battle_request)


func _ask_ai(side: String, battle_request: BattleRequest) -> void:
	var choice: String = (_ais[side] as BattleAI).choose(battle_request)
	if not choice.is_empty():
		_queue.append(">%s %s" % [side, choice])


func _on_error(side: String, message: String) -> void:
	choice_rejected.emit(side, message)
	if _ais.has(side) and not message.begins_with("[Unavailable choice]"):
		_queue.append(">%s default" % side)
