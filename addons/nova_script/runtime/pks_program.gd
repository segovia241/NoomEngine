class_name PksProgram
extends RefCounted
## Un .pks compilado, listo para ejecutar: lee el ensamblador de pokeemerald (.inc) que saca
## PksCompiler (o Poryscript, o un `raw`) y lo deja como una lista de instrucciones con etiquetas.
##
##   instrucciones   {op, args: [String], line}   («msgbox», [«Mi_Text_0», «MSGBOX_DEFAULT»])
##   datos           los .string / .byte / .2byte también son instrucciones (op «.string»...)
##   etiquetas       nombre -> índice de la instrucción que sigue
##
## Leer lo que hay detrás de una etiqueta: text(), movement(), mart(), map_scripts(),
## map_script_table(). Los scripts se ejecutan con PksScriptContext desde la etiqueta.
##
##   var p := PksProgram.from_source(texto_pks, "res://scripts/maps/pueblo.pks")
##   if not p.error.is_empty(): push_error(p.error)

var path := ""
var error := ""
var source_inc := ""
var ops: Array = []
var labels: Dictionary = {}
## Etiquetas de mapscripts (las que tienen map_script), en orden.
var mapscripts_labels: Array = []


## Compila un .pks y lo carga. Los errores van a `error` ("archivo: line N: mensaje").
static func from_source(source: String, file_path := "", options: Dictionary = {}) -> PksProgram:
	var opts := options.duplicate()
	opts["line_markers"] = true
	opts["path"] = file_path if not file_path.is_empty() else "script.pks"
	var r := PksCompiler.compile(source, opts)
	var p := PksProgram.new()
	p.path = file_path
	if not r["ok"]:
		p.error = "%s: %s" % [file_path, r["error"]]
		return p
	p.load_inc(r["output"])
	return p


## Carga ensamblador .inc ya compilado.
func load_inc(text: String) -> void:
	source_inc = text
	var line := 0
	for raw_line in text.split("\n"):
		var s := raw_line.strip_edges()
		if s.is_empty():
			continue
		# Marcador de línea: # N "archivo"
		if s.begins_with("# ") and s.contains("\""):
			line = int(s.substr(2).get_slice(" ", 0))
			continue
		if s.begins_with("@") or s.begins_with("//"):
			continue
		# Etiquetas «Nombre::» o «Nombre:» (puede haber una instrucción después en la misma línea).
		var colon := _label_end(s)
		if colon > 0:
			var name := s.substr(0, colon)
			labels[name] = ops.size()
			s = s.substr(colon + (2 if s.substr(colon, 2) == "::" else 1)).strip_edges()
			if s.is_empty():
				continue
		var space := s.find(" ")
		var tab := s.find("\t")
		if tab >= 0 and (space < 0 or tab < space):
			space = tab
		var op := s if space < 0 else s.substr(0, space)
		var rest := "" if space < 0 else s.substr(space + 1).strip_edges()
		var args: Array = [] if rest.is_empty() else split_args(rest)
		if op == "map_script" and not args.is_empty():
			var owner := _last_label()
			if not mapscripts_labels.has(owner):
				mapscripts_labels.append(owner)
		ops.append({"op": op, "args": args, "line": line})


## Índice donde acaba el nombre de una etiqueta («Foo:» o «Foo::»), o -1.
static func _label_end(s: String) -> int:
	for i in s.length():
		var c := s[i]
		if c == ":":
			return i if i > 0 else -1
		if not (c == "_" or c == "." or (c >= "0" and c <= "9") or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or c.unicode_at(0) > 127):
			return -1
	return -1


func _last_label() -> String:
	var best := ""
	var best_i := -1
	for k in labels:
		if labels[k] <= ops.size() and labels[k] > best_i:
			best = k
			best_i = labels[k]
	return best


## Separa los argumentos por comas, sin partir paréntesis ni cadenas.
static func split_args(s: String) -> Array:
	var out: Array = []
	var depth := 0
	var in_str := false
	var cur := ""
	var i := 0
	while i < s.length():
		var c := s[i]
		if in_str:
			cur += c
			if c == "\\" and i + 1 < s.length():
				cur += s[i + 1]
				i += 1
			elif c == "\"":
				in_str = false
		elif c == "\"":
			in_str = true
			cur += c
		elif c == "(":
			depth += 1
			cur += c
		elif c == ")":
			depth -= 1
			cur += c
		elif c == "," and depth == 0:
			out.append(cur.strip_edges())
			cur = ""
		else:
			cur += c
		i += 1
	if not cur.strip_edges().is_empty() or not out.is_empty():
		out.append(cur.strip_edges())
	return out


func has_label(label: String) -> bool:
	return labels.has(label)


## Texto de una etiqueta (sus .string seguidos), sin el «$» final, con \n \l \p tal cual.
func text(label: String) -> String:
	if not labels.has(label):
		return ""
	var out := ""
	var i: int = labels[label]
	while i < ops.size():
		var o: Dictionary = ops[i]
		var op: String = o["op"]
		if not op.begins_with(".") or op == ".align" or op == ".byte" or op == ".2byte" or op == ".4byte":
			break
		out += unquote(" ".join(o["args"]) if o["args"].size() > 1 else (o["args"][0] if not o["args"].is_empty() else ""))
		i += 1
		if i < ops.size() and _label_at(i):
			break
	if out.ends_with("$"):
		out = out.substr(0, out.length() - 1)
	elif out.ends_with("\\0"):
		out = out.substr(0, out.length() - 2)
	return out


func _label_at(index: int) -> bool:
	for k in labels:
		if labels[k] == index:
			return true
	return false


## "texto" -> texto (con \" -> ").
static func unquote(s: String) -> String:
	s = s.strip_edges()
	if s.length() >= 2 and s.begins_with("\"") and s.ends_with("\""):
		s = s.substr(1, s.length() - 2)
	return s.replace("\\\"", "\"")


## Movimientos de una etiqueta hasta step_end: ["walk_left", "walk_up", ...].
func movement(label: String) -> Array:
	var out: Array = []
	if not labels.has(label):
		return out
	for i in range(labels[label], ops.size()):
		var op: String = ops[i]["op"]
		if op == "step_end":
			break
		out.append(op)
	return out


## Artículos de un mart hasta ITEM_NONE.
func mart(label: String) -> Array:
	var out: Array = []
	if not labels.has(label):
		return out
	for i in range(labels[label], ops.size()):
		var o: Dictionary = ops[i]
		if o["op"] == ".align":
			continue
		if o["op"] != ".2byte" or o["args"].is_empty() or o["args"][0] == "ITEM_NONE":
			break
		out.append(o["args"][0])
	return out


## map_script de una etiqueta de mapscripts: [[tipo, etiqueta], ...] hasta .byte 0.
func map_scripts(label: String) -> Array:
	var out: Array = []
	if not labels.has(label):
		return out
	for i in range(labels[label], ops.size()):
		var o: Dictionary = ops[i]
		if o["op"] != "map_script" or o["args"].size() < 2:
			break
		out.append([o["args"][0], o["args"][1]])
	return out


## map_script_2 de una tabla (ON_FRAME_TABLE...): [[var, valor, etiqueta], ...] hasta .2byte 0.
func map_script_table(label: String) -> Array:
	var out: Array = []
	if not labels.has(label):
		return out
	for i in range(labels[label], ops.size()):
		var o: Dictionary = ops[i]
		if o["op"] != "map_script_2" or o["args"].size() < 3:
			break
		out.append([o["args"][0], o["args"][1], o["args"][2]])
	return out
