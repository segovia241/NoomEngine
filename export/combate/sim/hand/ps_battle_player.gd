class_name PSBattlePlayer
extends PSObject
## BattlePlayer de Showdown (sim/battle-stream.ts): recibe el protocolo de un lado
## ("|request|{...}", "|error|...") y responde con choose(). `stream` es un Callable que
## recibe la elección (p. ej. escribe ">p1 move 1" en un PSBattleStream).

var stream: Variant = null
var log: Array = []
var debug: bool = false


func _init(playerStream: Variant = null, debug_ = null) -> void:
	if PSObject._skip_init:
		return
	stream = playerStream
	debug = JS.truthy(debug_)


func receive(chunk: Variant = null):
	for line in JS.string(chunk).split("\n"):
		receiveLine(line)


func receiveLine(line: Variant = null):
	var l := JS.string(line)
	if not l.begins_with("|"):
		return
	var parts := PSUtils.splitFirst(l.substr(1), "|")
	if parts[0] == "request":
		receiveRequest(JS.json_parse(parts[1]))
		return
	if parts[0] == "error":
		receiveError(JS.error(parts[1]))
		return
	log.append(l)


func receiveRequest(_request: Variant = null):
	pass


func receiveError(error: Variant = null):
	JS.throw_error(error)


func choose(choice: Variant = null):
	if stream != null:
		JS.call_fn(stream, null, [choice])
