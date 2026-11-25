class_name BattleRequest
extends RefCounted

enum Kind { MOVE, SWITCH, TEAM_PREVIEW, WAIT }

var side := ""
var kind := Kind.WAIT
var rqid := 0
var raw: Dictionary = {}
var active: Array[ActiveSlot] = []
var force_switch: Array[bool] = []
var team: Array[TeamMember] = []
var max_team_size := 0
var no_cancel := false


class MoveOption:
	extends RefCounted
	var id := ""
	var name := ""
	var pp := 0
	var max_pp := 0
	var target := ""
	var disabled := false

	static func from_dict(data: Dictionary) -> MoveOption:
		var option := MoveOption.new()
		option.name = BattleRequest._text(data.get("move", ""))
		option.id = BattleRequest._text(data.get("id", option.name))
		option.pp = int(data.get("pp", 0))
		option.max_pp = int(data.get("maxpp", 0))
		option.target = BattleRequest._text(data.get("target", ""))
		var value: Variant = data.get("disabled", false)
		option.disabled = value is bool and value or value is String and not String(value).is_empty()
		return option


class ActiveSlot:
	extends RefCounted
	var moves: Array[MoveOption] = []
	var can_mega_evolve := false
	var can_mega_evolve_x := false
	var can_mega_evolve_y := false
	var can_ultra_burst := false
	var z_moves: Array = []
	var can_dynamax := false
	var max_moves: Array[MoveOption] = []
	var gigantamax := ""
	var can_terastallize := ""
	var trapped := false
	var maybe_trapped := false
	var maybe_disabled := false
	var maybe_locked := false

	static func from_dict(data: Dictionary) -> ActiveSlot:
		var slot := ActiveSlot.new()
		for move: Variant in data.get("moves", []):
			slot.moves.append(MoveOption.from_dict(move))
		slot.can_mega_evolve = data.get("canMegaEvo", false) == true
		slot.can_mega_evolve_x = data.get("canMegaEvoX", false) == true
		slot.can_mega_evolve_y = data.get("canMegaEvoY", false) == true
		slot.can_ultra_burst = data.get("canUltraBurst", false) == true
		var z: Variant = data.get("canZMove", null)
		if z is Array:
			for entry: Variant in z:
				slot.z_moves.append(MoveOption.from_dict(entry) if entry is Dictionary else null)
		slot.can_dynamax = data.get("canDynamax", false) == true
		var max_data: Variant = data.get("maxMoves", null)
		if max_data is Dictionary:
			for move: Variant in max_data.get("maxMoves", []):
				slot.max_moves.append(MoveOption.from_dict(move))
			slot.gigantamax = BattleRequest._text(max_data.get("gigantamax", ""))
		var tera: Variant = data.get("canTerastallize", null)
		slot.can_terastallize = BattleRequest._text(tera)
		slot.trapped = data.get("trapped", false) == true
		slot.maybe_trapped = data.get("maybeTrapped", false) == true
		slot.maybe_disabled = data.get("maybeDisabled", false) == true
		slot.maybe_locked = data.get("maybeLocked", false) == true
		return slot

	func can_z_move() -> bool:
		for entry: Variant in z_moves:
			if entry != null:
				return true
		return false

	func can_terastallize_now() -> bool:
		return not can_terastallize.is_empty()


class TeamMember:
	extends RefCounted
	var ident := ""
	var name := ""
	var details := ""
	var species := ""
	var level := 100
	var gender := ""
	var shiny := false
	var condition := ""
	var hp := 0
	var max_hp := 0
	var status := ""
	var fainted := false
	var active := false
	var stats: Dictionary = {}
	var moves := PackedStringArray()
	var base_ability := ""
	var ability := ""
	var item := ""
	var pokeball := ""
	var tera_type := ""
	var terastallized := ""
	var commanding := false
	var reviving := false

	static func from_dict(data: Dictionary) -> TeamMember:
		var member := TeamMember.new()
		member.ident = BattleRequest._text(data.get("ident", ""))
		var colon := member.ident.find(": ")
		member.name = member.ident.substr(colon + 2) if colon >= 0 else member.ident
		member.details = BattleRequest._text(data.get("details", ""))
		var details := member.details.split(", ")
		member.species = details[0] if not details.is_empty() else ""
		for i in range(1, details.size()):
			var part := details[i]
			if part.begins_with("L") and part.substr(1).is_valid_int():
				member.level = int(part.substr(1))
			elif part == "M" or part == "F":
				member.gender = part
			elif part == "shiny":
				member.shiny = true
		member.condition = BattleRequest._text(data.get("condition", ""))
		var condition := member.condition.split(" ")
		var hp := condition[0].split("/")
		member.hp = int(hp[0])
		member.max_hp = int(hp[1]) if hp.size() > 1 else 0
		member.status = condition[1] if condition.size() > 1 else ""
		member.fainted = member.status == "fnt"
		if member.fainted:
			member.status = ""
		member.active = data.get("active", false) == true
		member.stats = data.get("stats", {})
		for move: Variant in data.get("moves", []):
			member.moves.append(BattleRequest._text(move))
		member.base_ability = BattleRequest._text(data.get("baseAbility", ""))
		member.ability = BattleRequest._text(data.get("ability", member.base_ability))
		member.item = BattleRequest._text(data.get("item", ""))
		member.pokeball = BattleRequest._text(data.get("pokeball", ""))
		member.tera_type = BattleRequest._text(data.get("teraType", ""))
		member.terastallized = BattleRequest._text(data.get("terastallized", ""))
		member.commanding = data.get("commanding", false) == true
		member.reviving = data.get("reviving", false) == true
		return member


static func _text(value: Variant) -> String:
	if value is String or value is StringName:
		return String(value)
	if value is int or value is float or value is bool:
		return str(value)
	return ""


static func from_dict(side_id: String, data: Dictionary) -> BattleRequest:
	var request := BattleRequest.new()
	request.side = side_id
	request.raw = data
	request.rqid = int(data.get("rqid", 0))
	request.no_cancel = data.get("noCancel", false) == true
	request.max_team_size = int(data.get("maxChosenTeamSize", 0))
	for entry: Variant in data.get("active", []):
		request.active.append(ActiveSlot.from_dict(entry))
	for entry: Variant in data.get("forceSwitch", []):
		request.force_switch.append(entry == true)
	var side_data: Variant = data.get("side", {})
	if side_data is Dictionary:
		for entry: Variant in side_data.get("pokemon", []):
			request.team.append(TeamMember.from_dict(entry))
	if data.get("wait", false) == true:
		request.kind = Kind.WAIT
	elif data.get("teamPreview", false) == true:
		request.kind = Kind.TEAM_PREVIEW
	elif not request.force_switch.is_empty():
		request.kind = Kind.SWITCH
	else:
		request.kind = Kind.MOVE
	return request


func is_wait() -> bool:
	return kind == Kind.WAIT


func must_switch(slot: int) -> bool:
	return slot < force_switch.size() and force_switch[slot]


func switch_targets() -> Array[int]:
	var result: Array[int] = []
	for i in team.size():
		if not team[i].active and not team[i].fainted:
			result.append(i + 1)
	return result
