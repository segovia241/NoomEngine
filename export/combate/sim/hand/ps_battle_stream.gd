class_name PSBattleStream
extends RefCounted
## Entrada/salida del simulador nativo con el mismo protocolo de texto que el BattleStream
## de Showdown (sim/battle-stream.ts):
##   >start {"formatid":"gen9customgame","seed":"..."}
##   >player p1 {"name":"Ash","team":"<packed>"}
##   >p1 move 1, move 2 +1 terastallize
## Las salidas llegan por la señal `message(type, data)`: "update" (log), "sideupdate"
## ("p1\n|request|{...}"), "end".

signal message(type: String, data: String)

var battle: PSBattle = null
## Todo lo emitido, en orden: [[type, data], ...]
var output: Array = []


func write(chunk: String) -> void:
	for line in chunk.split("\n"):
		if line.begins_with(">"):
			var parts := PSUtils.splitFirst(line.substr(1), " ")
			_write_line(parts[0], parts[1])
	# Como BattleStream._write: envía el log nuevo y las peticiones pendientes.
	if battle != null:
		battle.sendUpdates()


func _push(type: String, data: Variant) -> void:
	var text: String = JS.join(data, "\n") if data is Array else JS.string(data)
	output.append([type, text])
	message.emit(type, text)


func _write_line(type: String, msg: String) -> void:
	match type:
		"start":
			var options: Variant = JS.json_parse(msg)
			options["send"] = func(t: Variant, data: Variant) -> void: _push(JS.string(t), data)
			battle = PSBattle.new(options)
		"player":
			var parts := PSUtils.splitFirst(msg, " ")
			battle.setPlayer(parts[0], JS.json_parse(parts[1]))
		"p1", "p2", "p3", "p4":
			if msg == "undo":
				battle.undoChoice(type)
			else:
				battle.choose(type, msg)
		"forcewin", "forcetie":
			battle.win(type == "forcewin" and msg if not msg.is_empty() else JS.NULL)
			if not msg.is_empty():
				battle.inputLog.append(">%s %s" % [type, msg])
			else:
				battle.inputLog.append(">%s" % type)
		"forcelose":
			battle.lose(msg)
			battle.inputLog.append(">forcelose %s" % msg)
		"reseed":
			battle.resetRNG(msg if not msg.is_empty() else null)
			battle.inputLog.append(">reseed %s" % battle.prng.getSeed())
		"tiebreak":
			battle.tiebreak()
		_:
			push_warning("PSBattleStream: comando no soportado: " + type)


## Líneas del log de combate omnisciente (como battle.log de Showdown).
func get_log() -> Array:
	return battle.log if battle != null else []
