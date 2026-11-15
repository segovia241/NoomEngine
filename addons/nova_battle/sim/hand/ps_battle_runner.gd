class_name PSBattleRunner
extends RefCounted
## Ejecuta un combate nativo con jugadores bot (RandomPlayerAI de Showdown) y/o humanos.
## Equivale a getPlayerStreams + BattlePlayer de Showdown, pero síncrono: las elecciones de
## los bots se encolan y se procesan fuera de la emisión del combate (sin reentrancia).
##
##   var r := PSBattleRunner.new()
##   r.start("gen9randombattle", "1,2,3,4", {"p1": "", "p2": ""})   # "" = equipo aleatorio
##   r.set_bot("p1", "5,6,7,8"); r.set_bot("p2", "9,10,11,12")
##   r.run()   # hasta que haga falta una elección humana o termine

signal update(lines: PackedStringArray)              ## líneas nuevas del log omnisciente
signal request(side: String, request: Variant)       ## petición para un lado humano
signal choice_error(side: String, message: String)   ## elección rechazada (lado humano)

var stream := PSBattleStream.new()
var bots: Dictionary = {}       # lado -> PSRandomPlayerAI
var _queue: Array = []          # entradas pendientes (">p1 move 1")
var _log_pos: int = 0
var ended: bool = false
## Equipos empaquetados usados (los aleatorios ya generados).
var packed_teams: Dictionary = {}


func _init() -> void:
	stream.message.connect(_on_message)


## Equipos: texto exportado de Showdown, equipo empaquetado o "" (aleatorio del formato).
func start(format: String, seed: String, teams: Dictionary, names: Dictionary = {}) -> void:
	_queue.append(">start " + JS.json_stringify({"formatid": format, "seed": seed}))
	var team_format := format
	var custom := RegEx.create_from_string("^gen(\\d)(doubles)?customgame$").search(format)
	if custom != null:
		team_format = "gen9randomdoublesbattle" if custom.get_string(1) == "9" and custom.get_string(2) != "" else "gen%srandombattle" % custom.get_string(1)
	var prng := PSPRNG.new(seed)
	for side in ["p1", "p2"]:
		var t: String = String(teams.get(side, ""))
		var packed: String
		if t.strip_edges().is_empty():
			packed = PSTeamsMod.Teams.pack(PSTeamsMod.Teams.generate(team_format, {"seed": prng}))
		elif t.contains("|"):
			packed = t.strip_edges()
		else:
			packed = PSTeamsMod.Teams.pack(PSTeamsMod.Teams.call("import", t))
		packed_teams[side] = packed
		var name: String = names.get(side, "Bot 1" if side == "p1" else "Bot 2")
		_queue.append(">player %s %s" % [side, JS.json_stringify({"name": name, "team": packed})])


## Pone un bot en un lado. `mega`: probabilidad de usar mecánicas (Mega/Ultra/Dynamax;
## con `tera` también Teracristalización, como el bot de la pestaña Battle Sim).
func set_bot(side: String, seed: String, mega: float = 0.0, tera: bool = false) -> void:
	var sink := func(choice: Variant) -> void: _queue.append(">%s %s" % [side, JS.string(choice)])
	var options := {"seed": seed, "mega": mega}
	bots[side] = PSMechBot.new(sink, options) if tera else PSRandomPlayerAI.new(sink, options)


## Elección de un lado humano.
func choose(side: String, choice: String) -> void:
	_queue.append(">%s %s" % [side, choice])
	run()


## Procesa entradas hasta que no quede ninguna (falta una elección humana o terminó).
func run() -> void:
	while not _queue.is_empty():
		stream.write(_queue.pop_front())


## Procesa como mucho `max_inputs` entradas (para repartir un combate entre fotogramas).
## Devuelve true si quedan entradas pendientes.
func run_steps(max_inputs: int = 1) -> bool:
	var n := 0
	while not _queue.is_empty() and n < max_inputs:
		stream.write(_queue.pop_front())
		n += 1
	return not _queue.is_empty()


func has_pending() -> bool:
	return not _queue.is_empty()


## Vista omnisciente del log (como el canal omniscient de Showdown): de cada bloque
## "|split|pX", línea secreta, línea pública, se queda la secreta.
static func omniscient(lines: Array) -> PackedStringArray:
	var out := PackedStringArray()
	var i := 0
	while i < lines.size():
		var l := String(lines[i])
		if l.begins_with("|split|"):
			if i + 1 < lines.size():
				out.append(String(lines[i + 1]))
			i += 3
			continue
		out.append(l)
		i += 1
	return out


func get_log() -> Array:
	return stream.get_log()


func _on_message(type: String, data: String) -> void:
	match type:
		"update":
			var all: Array = stream.get_log()
			if all.size() > _log_pos:
				update.emit(PackedStringArray(all.slice(_log_pos)))
				_log_pos = all.size()
		"sideupdate":
			var parts := PSUtils.splitFirst(data, "\n")
			var side: String = parts[0]
			if bots.has(side):
				bots[side].receive(parts[1])
				return
			for line in String(parts[1]).split("\n"):
				if line.begins_with("|request|"):
					request.emit(side, JS.json_parse(line.substr(9)))
				elif line.begins_with("|error|"):
					choice_error.emit(side, line.substr(7))
		"end":
			ended = true
