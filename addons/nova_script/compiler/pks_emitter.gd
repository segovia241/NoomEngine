class_name PksEmitter
extends RefCounted
## Emisor del lenguaje .pks: port de poryscript/emitter (emitter.go, chunk.go, branch.go).
## Convierte el PksAst.Program en el ensamblador de scripts de pokeemerald (.inc): el mismo texto,
## letra a letra, que saca Poryscript. PksProgram lo lee después para ejecutarlo.
##
## Cada script se parte en trozos (chunks) que se saltan unos a otros: al ramificar (if, while,
## switch) se crea un trozo para lo que va después y otro para cada destino. Con `optimize`, los
## trozos se ordenan para caer de uno al siguiente sin goto.

## Primer error; "" si no hay.
var error := ""

var _program: PksAst.Program
var _optimize := true
var _line_markers := false
var _input_path := ""


func _init(program: PksAst.Program, optimize := true, line_markers := false, input_path := "") -> void:
	_program = program
	_optimize = optimize
	_line_markers = line_markers
	_input_path = input_path


func emit() -> String:
	var sb := ""
	var text_labels := {}
	for t in _program.texts:
		text_labels[t.name] = true
	var i := 0
	for stmt in _program.top_level_statements:
		if stmt is PksAst.TextStatement:
			continue   # los textos van al final
		if i > 0:
			sb += "\n"
		if stmt is PksAst.MapScriptsStatement:
			var o := _emit_map_scripts(stmt, text_labels)
			if not error.is_empty():
				return ""
			sb += o
		elif stmt is PksAst.ScriptStatement:
			var o := _emit_script(stmt, text_labels)
			if not error.is_empty():
				return ""
			sb += o
		elif stmt is PksAst.RawStatement:
			sb += _emit_raw(stmt)
		elif stmt is PksAst.MovementStatement:
			sb += _emit_movement(stmt)
		elif stmt is PksAst.MartStatement:
			sb += _emit_mart(stmt)
		else:
			error = "could not emit unrecognized top-level statement '%s'" % stmt.token.get("literal", "")
			return ""
		i += 1
	for j in _program.texts.size():
		if i + j > 0:
			sb += "\n"
		sb += _emit_text(_program.texts[j])
	return sb


# ---------------------------------------------------------------------------
# Marcadores de línea (# N "archivo")
# ---------------------------------------------------------------------------

func _markers_on() -> bool:
	return _line_markers and _input_path.length() > 0


func _line_marker(line: int) -> String:
	return "# %d \"%s\"\n" % [line, _input_path.replace("\\", "\\\\")]


func _try_marker(tok: Dictionary) -> String:
	return _line_marker(int(tok.get("line", 0))) if _markers_on() else ""


# ---------------------------------------------------------------------------
# Sentencias de primer nivel
# ---------------------------------------------------------------------------

func _emit_map_scripts(ms: PksAst.MapScriptsStatement, text_labels: Dictionary) -> String:
	var sb := ("%s::\n" if ms.scope == PksToken.GLOBAL else "%s:\n") % ms.name
	for m in ms.map_scripts:
		sb += _try_marker(m.type)
		sb += "\tmap_script %s, %s\n" % [m.type["literal"], m.name]
	for t in ms.table_map_scripts:
		sb += _try_marker(t.type)
		sb += "\tmap_script %s, %s\n" % [t.type["literal"], t.name]
	sb += "\t.byte 0\n\n"
	for m in ms.map_scripts:
		if m.script_stmt != null:
			sb += _emit_script(m.script_stmt, text_labels)
			if not error.is_empty():
				return ""
	for t in ms.table_map_scripts:
		sb += "%s:\n" % t.name
		for e in t.entries:
			sb += _try_marker(e.condition)
			sb += "\tmap_script_2 %s, %s, %s\n" % [e.condition["literal"], e.comparison, e.name]
		sb += "\t.2byte 0\n\n"
		for e in t.entries:
			if e.script_stmt != null:
				sb += _emit_script(e.script_stmt, text_labels)
				if not error.is_empty():
					return ""
	return sb


func _emit_text(text: PksAst.Text) -> String:
	var sb := ("%s::\n" if text.is_global else "%s:\n") % text.name
	sb += _try_marker(text.token)
	var directive := text.string_type if text.string_type.length() > 0 else "string"
	for line in text.value.split("\n"):
		sb += "\t.%s \"%s\"\n" % [directive, line]
	return sb


func _emit_raw(raw: PksAst.RawStatement) -> String:
	if _markers_on():
		var sb := ""
		var lines := raw.value.split("\n")
		for i in lines.size():
			sb += _line_marker(int(raw.token.get("line", 0)) + i)
			sb += "%s\n" % lines[i]
		return sb
	return "%s\n" % raw.value


func _emit_movement(ms: PksAst.MovementStatement) -> String:
	var sb := _try_marker(ms.token)
	sb += ("%s::\n" if ms.scope == PksToken.GLOBAL else "%s:\n") % ms.name
	for cmd in ms.movement_commands:
		sb += _try_marker(cmd)
		sb += "\t%s\n" % cmd["literal"]
		if cmd["literal"] == "step_end":
			return sb
	return sb + "\tstep_end\n"


func _emit_mart(ms: PksAst.MartStatement) -> String:
	var sb := "\t.align 2\n"
	sb += _try_marker(ms.token)
	sb += ("%s::\n" if ms.scope == PksToken.GLOBAL else "%s:\n") % ms.name
	for i in ms.items.size():
		if ms.items[i] == "ITEM_NONE":
			break
		sb += _try_marker(ms.token_items[i])
		sb += "\t.2byte %s\n" % ms.items[i]
	return sb + "\t.2byte ITEM_NONE\n"


# ---------------------------------------------------------------------------
# Trozos (chunk.go)
# ---------------------------------------------------------------------------

class Chunk:
	var id := 0
	var return_id := -1
	var use_end := false
	var statements: Array = []
	var branch: Branch

	func _init(i: int, ret: int, stmts: Array) -> void:
		id = i
		return_id = ret
		statements = stmts

	func label(script_name: String) -> String:
		return script_name if id == 0 else "%s_%d" % [script_name, id]

	## splitChunkForBranch: [nuevos trozos pendientes, id de vuelta].
	func split_for_branch(index: int, counter: Array, remaining: Array) -> int:
		if index == statements.size() - 1:
			return return_id
		counter[0] += 1
		var post := Chunk.new(counter[0], return_id, statements.slice(index + 1))
		remaining.append(post)
		return_id = post.id
		return post.id


## Cómo salta un trozo al acabar (branch.go).
class Branch:
	func render(_e: PksEmitter, _script: String, _next: int, _jumps: Dictionary) -> Array:
		return ["", true]

	func tail() -> int:
		return -1


class Jump extends Branch:
	var dest := 0

	func _init(d: int) -> void:
		dest = d

	func render(_e: PksEmitter, script: String, next: int, jumps: Dictionary) -> Array:
		if dest != next:
			jumps[dest] = true
			return ["\tgoto %s_%d\n" % [script, dest], false]
		return ["", true]

	func tail() -> int:
		return dest


class BreakContext extends Branch:
	var dest := 0

	func _init(d: int) -> void:
		dest = d

	func render(_e: PksEmitter, script: String, next: int, jumps: Dictionary) -> Array:
		if dest == -1:
			return ["\treturn\n", false]
		if dest != next:
			jumps[dest] = true
			return ["\tgoto %s_%d\n" % [script, dest], false]
		return ["", true]

	func tail() -> int:
		return dest


class LeafBranch extends Branch:
	var truthy_dest := 0
	var expression: PksAst.OperatorExpression
	var falsey_return := -1
	var preamble: PksAst.CommandStatement

	func render(e: PksEmitter, script: String, next: int, jumps: Dictionary) -> Array:
		jumps[truthy_dest] = true
		var sb := ""
		if preamble != null:
			sb += PksEmitter.render_command(preamble)
		sb += e._render_comparison(expression, truthy_dest, script)
		if falsey_return == -1:
			return [sb + "\treturn\n", false]
		if falsey_return != next:
			jumps[falsey_return] = true
			return [sb + "\tgoto %s_%d\n" % [script, falsey_return], false]
		return [sb, true]

	func tail() -> int:
		return falsey_return


class SwitchBranch extends Branch:
	var operand: Dictionary = {}
	var cases: Array = []          # [token del valor, destino]
	var default_dest := -2         # -2 = sin default
	var dest := -1

	func render(e: PksEmitter, script: String, next: int, jumps: Dictionary) -> Array:
		var sb := e._try_marker(operand)
		sb += "\tswitch %s\n" % operand["literal"]
		for c in cases:
			jumps[c[1]] = true
			sb += e._try_marker(c[0])
			sb += "\tcase %s, %s_%d\n" % [c[0]["literal"], script, c[1]]
		if default_dest != -2:
			if default_dest != next:
				jumps[default_dest] = true
				return [sb + "\tgoto %s_%d\n" % [script, default_dest], false]
		elif dest != next:
			if dest == -1:
				return [sb + "\treturn\n", false]
			jumps[dest] = true
			return [sb + "\tgoto %s_%d\n" % [script, dest], false]
		return [sb, true]

	func tail() -> int:
		return default_dest if default_dest != -2 else dest


static func render_command(cmd: PksAst.CommandStatement) -> String:
	var sb := "\t%s" % cmd.name
	if not cmd.args.is_empty():
		sb += " " + ", ".join(cmd.args)
	return sb + "\n"


func _render_comparison(op: PksAst.OperatorExpression, dest: int, script: String) -> String:
	var sb := _try_marker(op.operand)
	var operand: String = op.operand["literal"]
	var is_true := (op.operator == PksToken.EQ and op.comparison_value == PksToken.TRUE) \
		or (op.operator == PksToken.NEQ and op.comparison_value == PksToken.FALSE)
	match op.type:
		PksToken.FLAG:
			sb += "\t%s %s, %s_%d\n" % ["goto_if_set" if is_true else "goto_if_unset", operand, script, dest]
		PksToken.VAR:
			var cmd := "compare_var_to_value" if op.comparison_value_type == PksAst.STRICT_VALUE_COMPARISON else "compare"
			sb += "\t%s %s, %s\n" % [cmd, operand, op.comparison_value]
			var jumps := {PksToken.EQ: "eq", PksToken.NEQ: "ne", PksToken.LT: "lt", PksToken.LTE: "le",
				PksToken.GT: "gt", PksToken.GTE: "ge"}
			if jumps.has(op.operator):
				sb += "\tgoto_if_%s %s_%d\n" % [jumps[op.operator], script, dest]
		PksToken.DEFEATED:
			sb += "\tchecktrainerflag %s\n" % operand
			sb += "\tgoto_if %d, %s_%d\n" % [1 if is_true else 0, script, dest]
	return sb


# ---------------------------------------------------------------------------
# Scripts
# ---------------------------------------------------------------------------

func _emit_script(script: PksAst.ScriptStatement, text_labels: Dictionary) -> String:
	var counter := [0]
	var finals := {}
	var remaining: Array = [Chunk.new(0, -1, script.body.statements.duplicate())]
	var break_returns := {}   # bucle/switch -> trozo tras él
	var break_origins := {}   # bucle/switch -> trozo de su inicio (continue)
	while not remaining.is_empty():
		var cur: Chunk = remaining.pop_front()
		# Los comandos y etiquetas seguidos se quedan en el trozo.
		var i := 0
		var finished := false
		for stmt in cur.statements:
			if stmt is PksAst.LabelStatement:
				i += 1
				continue
			if not (stmt is PksAst.CommandStatement):
				break
			# end/return al final del trozo lo cierran (si no, se perderían las etiquetas de después).
			if i == cur.statements.size() - 1 and (stmt.name == "end" or stmt.name == "return"):
				var done := Chunk.new(cur.id, -1, cur.statements.slice(0, i))
				done.use_end = stmt.name == "end"
				finals[done.id] = done
				finished = true
				break
			i += 1
		if finished:
			continue
		if i == cur.statements.size():
			finals[cur.id] = cur
			continue
		var stmt: Variant = cur.statements[i]
		var done := Chunk.new(cur.id, cur.return_id, cur.statements.slice(0, i))
		if stmt is PksAst.IfStatement:
			done.branch = _if_chunks(stmt, i, cur, remaining, counter)
			done.return_id = cur.return_id
		elif stmt is PksAst.WhileStatement:
			var r := _while_chunks(stmt, i, cur, remaining, counter)
			done.branch = r[0]
			done.return_id = cur.return_id
			break_returns[stmt] = r[1]
			break_origins[stmt] = r[0].dest
		elif stmt is PksAst.DoWhileStatement:
			var r := _do_while_chunks(stmt, i, cur, remaining, counter)
			done.branch = r[0]
			done.return_id = cur.return_id
			break_returns[stmt] = r[1]
			break_origins[stmt] = r[0].dest
		elif stmt is PksAst.BreakStatement:
			if not break_returns.has(stmt.scope_statement):
				error = "could not emit 'break' statement because its return point is unknown"
				return ""
			done.branch = BreakContext.new(break_returns[stmt.scope_statement])
		elif stmt is PksAst.ContinueStatement:
			if not break_origins.has(stmt.loop_statement):
				error = "could not emit 'continue' statement because its return point is unknown"
				return ""
			done.branch = BreakContext.new(break_origins[stmt.loop_statement])
		elif stmt is PksAst.SwitchStatement:
			var r := _switch_chunks(stmt, i, cur, remaining, counter)
			done.branch = r[0]
			done.return_id = cur.return_id
			break_returns[stmt] = r[1]
			break_origins[stmt] = r[0].dest
		finals[done.id] = done
	return _render_chunks(finals, script.name, script.scope == PksToken.GLOBAL, text_labels)


## [trozos pendientes actualizados en `remaining`] -> Jump al primer trozo de la condición.
func _if_chunks(stmt: PksAst.IfStatement, i: int, cur: Chunk, remaining: Array, counter: Array) -> Jump:
	var return_id := cur.split_for_branch(i, counter, remaining)
	counter[0] += 1
	var consequence := Chunk.new(counter[0], return_id, stmt.consequence.body.statements)
	remaining.append(consequence)
	var elifs: Array = []
	for e in stmt.elif_consequences:
		counter[0] += 1
		var c := Chunk.new(counter[0], return_id, e.body.statements)
		remaining.append(c)
		elifs.append(c)
	var else_chunk: Chunk = null
	if stmt.else_consequence != null:
		counter[0] += 1
		else_chunk = Chunk.new(counter[0], return_id, stmt.else_consequence.statements)
		remaining.append(else_chunk)
	# Los elif se encadenan de atrás hacia delante.
	var prev_elif := -1
	if not elifs.is_empty():
		for k in range(elifs.size() - 1, -1, -1):
			var fail: int
			if k == elifs.size() - 1:
				fail = else_chunk.id if else_chunk != null else return_id
			else:
				fail = prev_elif
			prev_elif = _split_boolean(stmt.elif_consequences[k].expression, counter, elifs[k].id, fail, remaining, -1)[1]
	var entry: int
	if not elifs.is_empty():
		entry = _split_boolean(stmt.consequence.expression, counter, consequence.id, prev_elif, remaining, -1)[1]
	elif else_chunk != null:
		entry = _split_boolean(stmt.consequence.expression, counter, consequence.id, else_chunk.id, remaining, -1)[1]
	else:
		entry = _split_boolean(stmt.consequence.expression, counter, consequence.id, return_id, remaining, -1)[1]
	return Jump.new(entry)


## splitBooleanExpressionChunks: [trozo del enlace (o null), id del primero].
func _split_boolean(expression: PksAst.BooleanExpression, counter: Array, success: int, failure: int,
		remaining: Array, first_id: int) -> Array:
	if expression is PksAst.OperatorExpression:
		counter[0] += 1
		var c := Chunk.new(counter[0], -1, [])
		var b := LeafBranch.new()
		b.truthy_dest = success
		b.expression = expression
		b.falsey_return = failure
		b.preamble = expression.preamble_statement
		c.branch = b
		remaining.append(c)
		if first_id == -1:
			first_id = c.id
		return [c, first_id]
	if expression is PksAst.BinaryExpression:
		if expression.operator == PksToken.AND:
			counter[0] += 1
			var success_chunk := Chunk.new(counter[0], -1, [])
			var l := _split_boolean(expression.left, counter, success_chunk.id, failure, remaining, first_id)
			first_id = l[1]
			var r := _split_boolean(expression.right, counter, success, failure, remaining, first_id)
			first_id = r[1]
			success_chunk.branch = Jump.new(r[0].id)
			remaining.append(success_chunk)
			return [l[0], first_id]
		elif expression.operator == PksToken.OR:
			counter[0] += 1
			var fail_chunk := Chunk.new(counter[0], -1, [])
			var l := _split_boolean(expression.left, counter, success, fail_chunk.id, remaining, first_id)
			first_id = l[1]
			var r := _split_boolean(expression.right, counter, success, failure, remaining, first_id)
			first_id = r[1]
			fail_chunk.branch = Jump.new(r[0].id)
			remaining.append(fail_chunk)
			return [l[0], first_id]
	return [null, first_id]


## [Jump, id de vuelta]
func _while_chunks(stmt: PksAst.WhileStatement, i: int, cur: Chunk, remaining: Array, counter: Array) -> Array:
	var return_id := cur.split_for_branch(i, counter, remaining)
	counter[0] += 1
	var header := Chunk.new(counter[0], return_id, [])
	counter[0] += 1
	var consequence := Chunk.new(counter[0], header.id, stmt.consequence.body.statements)
	if stmt.consequence.expression == null:
		header.branch = Jump.new(consequence.id)   # while infinito
	else:
		var entry: int = _split_boolean(stmt.consequence.expression, counter, consequence.id, return_id, remaining, -1)[1]
		header.branch = Jump.new(entry)
	remaining.append(consequence)
	remaining.append(header)
	return [Jump.new(header.id), return_id]


func _do_while_chunks(stmt: PksAst.DoWhileStatement, i: int, cur: Chunk, remaining: Array, counter: Array) -> Array:
	var return_id := cur.split_for_branch(i, counter, remaining)
	counter[0] += 1
	var header := Chunk.new(counter[0], return_id, [])
	counter[0] += 1
	var consequence := Chunk.new(counter[0], header.id, stmt.consequence.body.statements)
	var entry: int = _split_boolean(stmt.consequence.expression, counter, consequence.id, return_id, remaining, -1)[1]
	header.branch = Jump.new(entry)
	remaining.append(consequence)
	remaining.append(header)
	return [Jump.new(consequence.id), return_id]


func _switch_chunks(stmt: PksAst.SwitchStatement, index: int, cur: Chunk, remaining: Array, counter: Array) -> Array:
	var return_id := cur.split_for_branch(index, counter, remaining)
	counter[0] += 1
	var switch_chunk := Chunk.new(counter[0], return_id, [])
	remaining.append(switch_chunk)
	var branch := SwitchBranch.new()
	branch.operand = stmt.operand
	var cases: Array = []
	var i := 0
	var processed_default := false
	while i < stmt.cases.size():
		var sc: PksAst.SwitchCase = stmt.cases[i]
		var dest := -1
		if not sc.body.statements.is_empty():
			counter[0] += 1
			var case_chunk := Chunk.new(counter[0], return_id, sc.body.statements)
			remaining.append(case_chunk)
			dest = case_chunk.id
			if sc.is_default:
				branch.default_dest = case_chunk.id
				processed_default = true
		else:
			# Casos sin cuerpo: comparten el del siguiente que lo tenga.
			for j in range(i + 1, stmt.cases.size()):
				if not stmt.cases[j].body.statements.is_empty():
					counter[0] += 1
					var case_chunk := Chunk.new(counter[0], return_id, stmt.cases[j].body.statements)
					remaining.append(case_chunk)
					dest = case_chunk.id
					if stmt.cases[j].is_default:
						branch.default_dest = case_chunk.id
						processed_default = true
					while i < j:
						if stmt.cases[i].is_default:
							remaining.append(Chunk.new(counter[0], return_id, stmt.cases[j].body.statements))
							branch.default_dest = dest
							processed_default = true
						else:
							cases.append([stmt.cases[i].value, dest])
						i += 1
					break
		if dest == -1:
			# Los últimos casos no tienen cuerpo: si ninguno lo tiene, el switch no hace nada.
			if cases.is_empty():
				return [Jump.new(switch_chunk.id), return_id]
		elif not stmt.cases[i].is_default:
			cases.append([stmt.cases[i].value, dest])
		i += 1
	branch.cases = cases
	if not processed_default:
		branch.dest = return_id
	switch_chunk.branch = branch
	return [Jump.new(switch_chunk.id), return_id]


func _render_chunks(chunks: Dictionary, script_name: String, is_global: bool, text_labels: Dictionary) -> String:
	var ids: Array
	if _optimize:
		ids = _optimize_order(chunks)
	else:
		ids = chunks.keys()
		ids.sort()
	var chunk_labels := {}
	for id in chunks:
		chunk_labels[chunks[id].label(script_name)] = true
	var bodies := {}
	var jumps := {}
	for k in ids.size():
		var next: int = ids[k + 1] if k < ids.size() - 1 else -1
		var c: Chunk = chunks[ids[k]]
		var sb := ""
		for stmt in c.statements:
			if stmt is PksAst.CommandStatement:
				sb += _try_marker(stmt.token)
				sb += render_command(stmt)
			elif stmt is PksAst.LabelStatement:
				if chunk_labels.has(stmt.name):
					error = "line %d: duplicate script label '%s'. Choose a unique label that won't clash with the auto-generated script labels" % [int(stmt.token.get("line", 0)), stmt.name]
					return ""
				if text_labels.has(stmt.name):
					error = "line %d: duplicate text label '%s'. Choose a unique label that won't clash with the auto-generated text labels" % [int(stmt.token.get("line", 0)), stmt.name]
					return ""
				sb += _try_marker(stmt.token)
				sb += ("%s::\n" if stmt.is_global else "%s:\n") % stmt.name
			else:
				error = "could not render chunk statement '\"%s\"' because it is not a command or label statement" % stmt.token.get("literal", "")
				return ""
		var fall_through := false
		if c.branch != null:
			var r: Array = c.branch.render(self, script_name, next, jumps)
			sb += r[0]
			fall_through = r[1]
		elif c.return_id == -1:
			sb += "\t%s\n" % ("end" if c.use_end else "return")
		elif c.return_id != next:
			jumps[c.return_id] = true
			sb += "\tgoto %s_%d\n" % [script_name, c.return_id]
		else:
			fall_through = true
		if not fall_through:
			sb += "\n"
		bodies[ids[k]] = sb
	var out := ""
	for id in ids:
		if id == 0 or jumps.has(id):
			var c: Chunk = chunks[id]
			out += ("%s::\n" if id == 0 and is_global else "%s:\n") % c.label(script_name)
		out += bodies[id]
	return out


## Reordena los trozos para caer de uno al siguiente sin goto (optimizeChunkOrder).
func _optimize_order(chunks: Dictionary) -> Array:
	var unvisited := {}
	for k in chunks:
		unvisited[k] = true
	var ids: Array = []
	if chunks.is_empty():
		return ids
	ids.append(0)
	unvisited.erase(0)
	var i := 1
	while ids.size() < chunks.size():
		var cur: Chunk = chunks[ids.back()]
		var next := cur.branch.tail() if cur.branch != null else cur.return_id
		if next != -1 and unvisited.has(next):
			ids.append(next)
			unvisited.erase(next)
			continue
		while i < chunks.size():
			if unvisited.has(i):
				ids.append(i)
				unvisited.erase(i)
				break
			i += 1
	return ids
