class_name PSMechBot
extends PSRandomPlayerAI
## RandomPlayerAI que además teracristaliza: el bot de Showdown nunca usa Tera (su
## condición solo mira Mega/Ultra/Dynamax). Con la misma probabilidad `mega` añade
## " terastallize" a un movimiento que pueda teracristalizar.

var _last_request: Variant = null


func receiveRequest(request = null):
	_last_request = request
	return super.receiveRequest(request)


func choose(choice = null):
	var req: Variant = _last_request
	var c := JS.string(choice)
	if req is Dictionary and req.has("active") and not req.has("forceSwitch") and JS.to_num(self.mega) > 0 and self.prng.random() < JS.to_num(self.mega):
		var parts := c.split(", ")
		var active: Array = req["active"]
		for i in active.size():
			var a: Variant = active[i]
			if a is Dictionary and JS.truthy(a.get("canTerastallize")) and i < parts.size() and parts[i].begins_with("move ") \
					and not RegEx.create_from_string(" (mega|megax|megay|zmove|ultra|dynamax|terastallize)$").search(parts[i]):
				if not Array(parts).any(func(x: String) -> bool: return x.ends_with("terastallize")):
					parts[i] += " terastallize"
				break
		c = ", ".join(parts)
	return super.choose(c)
