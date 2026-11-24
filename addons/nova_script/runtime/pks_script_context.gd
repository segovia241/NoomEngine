class_name PksScriptContext
extends RpgTask
## Un script .pks en marcha: el ScriptContext de pokeemerald (script.c) como tarea del mapa
## (RpgMap.add_task). Cada fotograma ejecuta instrucciones hasta que una tiene que esperar
## (mensaje, movimiento, delay...) o se acaba el script.
##
## Cada instrucción la hace un comando de NovaScript.commands (PksCommands trae los de
## pokeemerald). Un comando devuelve:
##   null                  sigue con la siguiente
##   Callable -> bool      espera: se llama cada fotograma hasta que devuelve true
##   PksScriptContext.STOP  el script se para (end, o un combate que lo retomará)
##
## Mientras corre, el jugador no se mueve (keeps_controls). Al acabar, si el script no hizo
## release, se sueltan los objetos y los controles (para no dejar el juego bloqueado).

const STOP := &"__pks_stop"
## Tope de instrucciones por fotograma (un bucle sin esperas no cuelga el juego).
const MAX_OPS_PER_FRAME := 4000
## Profundidad máxima de call (como gScriptStack de pokeemerald: 20).
const MAX_STACK := 20

## El mapa: un RpgMap (2D) o el adaptador de los mapas 3D (ScriptMapa3DBW2 de la plantilla), que tiene
## lo mismo que usan los comandos (message_box, player, objects, add_task…): por eso sin tipo.
var map
var program: PksProgram
var pc := 0
var stack: Array[int] = []
## Con quién se habla (lock, faceplayer, msgbox NPC); null en scripts de mapa.
## (ObjectEvent en 2D, Personaje3DBW2 en 3D.)
var object
## Resultado de compare/checkflag: 0 menor, 1 igual, 2 mayor (gScriptContext comparisonResult).
var comparison := 1
## Sin esperas: los map scripts ON_LOAD / ON_TRANSITION corren enteros al instante.
var immediate := false
## El script soltó los controles (release/releaseall): al acabar no hace falta.
var released := false
## Combate salvaje preparado por setwildbattle: [especie, nivel, objeto].
var wild_battle: Array = []
## Movimientos en curso (applymovement): objeto -> [acciones, índice].
var movements: Dictionary = {}
## Para los comandos: datos libres entre instrucciones.
var data: Dictionary = {}
var error := ""

var _wait: Callable
var _finished := false


func _init(m, p: PksProgram, label: String = "", obj = null) -> void:
	map = m
	program = p
	object = obj
	keeps_controls = true
	if not label.is_empty():
		pc = int(p.labels.get(label, p.ops.size()))


## Ejecuta el script entero ya (map scripts de carga): sin esperar a nada.
static func run_immediate(m, p: PksProgram, label: String) -> PksScriptContext:
	var ctx := PksScriptContext.new(m, p, label)
	ctx.immediate = true
	ctx.keeps_controls = false
	var guard := 0
	while not ctx.done and guard < 100:
		ctx.run()
		guard += 1
	return ctx


func run() -> void:
	if done:
		return
	_step_movements()
	if _wait.is_valid():
		if not _wait.call():
			return
		_wait = Callable()
	var n := 0
	while not done and n < MAX_OPS_PER_FRAME:
		if pc < 0 or pc >= program.ops.size():
			finish()
			return
		var o: Dictionary = program.ops[pc]
		pc += 1
		n += 1
		var op: String = o["op"]
		if op.begins_with("."):
			# Se ha llegado a los datos (textos...) sin end: se acaba como en pokeemerald.
			finish()
			return
		var handler: Callable = NovaScript.commands.get(op, Callable())
		if not handler.is_valid():
			_fail(o, "comando desconocido «%s» (NovaScript.register_command)" % op)
			continue
		var r: Variant = handler.call(self, o["args"])
		if r is StringName and r == STOP:
			done = true
			return
		if r is Callable:
			if immediate:
				continue   # en los scripts de carga no se espera
			if not (r as Callable).call():
				_wait = r
				return


## El script se acaba (end o return sin pila): suelta lo que no soltó.
func finish() -> void:
	if _finished:
		return
	_finished = true
	done = true
	if immediate or map == null:
		return
	# FieldScriptSubEventFinish_EvCamera de B2W2: la cámara de evento no se queda suelta.
	if map.event_camera != null and (map.event_camera.unbound or map.event_camera.is_shaking()):
		map.event_camera.bind()
	if not released:
		release_all()


func release_all() -> void:
	released = true
	if map == null:
		return
	for o in map.objects:
		o.unfreeze()
	if map.message_box != null and map.message_box.is_open() and map.message_box.is_holding():
		map.message_box.close()
	map.player_controls_locked = false


func goto_label(label: String) -> bool:
	if not program.labels.has(label):
		_fail({"line": 0}, "no existe la etiqueta «%s»" % label)
		return false
	pc = int(program.labels[label])
	return true


func call_label(label: String) -> void:
	if stack.size() >= MAX_STACK:
		_fail({"line": 0}, "demasiados call anidados")
		return
	stack.append(pc)
	goto_label(label)


func do_return() -> void:
	if stack.is_empty():
		finish()
	else:
		pc = stack.pop_back()


## Instrucción actual (la que se está ejecutando), para los mensajes de error.
func current_line() -> int:
	return int(program.ops[pc - 1]["line"]) if pc > 0 and pc <= program.ops.size() else 0


func _fail(o: Dictionary, message: String) -> void:
	error = "%s:%d: %s" % [program.path, int(o.get("line", current_line())), message]
	push_error("NovaScript: " + error)


func fail(message: String) -> void:
	_fail({"line": current_line()}, message)


# ---------------------------------------------------------------------------
# Movimientos (ScriptMovement de pokeemerald: script_movement.c)
# ---------------------------------------------------------------------------

## applymovement: el objeto hace esos movimientos ("walk_left"...), uno tras otro.
func start_movement(obj, steps: Array) -> void:
	var actions: Array = []
	for s in steps:
		var a := NovaScript.movement_action(String(s))
		if a < 0:
			fail("movimiento desconocido «%s»" % s)
			continue
		actions.append(a)
	movements[obj] = [actions, 0]


func movement_finished(obj = null) -> bool:
	if obj == null:
		return movements.is_empty()
	return not movements.has(obj)


## ScriptMovement_TakeStep: si el objeto acabó su paso, le pone el siguiente; al acabar, se
## congela (FreezeObjectEvent).
func _step_movements() -> void:
	for obj in movements.keys():
		if not is_instance_valid(obj):
			movements.erase(obj)
			continue
		if obj.is_held_movement_active() and obj.clear_held_movement_if_finished() == 0:
			continue
		var m: Array = movements[obj]
		var actions: Array = m[0]
		if m[1] >= actions.size():
			movements.erase(obj)
			obj.freeze()
			continue
		if not obj.set_held_movement(actions[m[1]]):
			m[1] += 1


# ---------------------------------------------------------------------------
# Combates (el script espera fuera del mapa y se retoma al volver)
# ---------------------------------------------------------------------------

## Guarda el script para retomarlo tras el combate y lo pide al mapa (RpgMap.request_battle).
## Si nadie lo atiende, sigue al momento con `outcome_if_none`.
func start_battle(info: Dictionary, outcome_if_none := 0) -> Variant:
	# El combate empieza con la caja de mensajes cerrada (un msgbox la deja abierta).
	if map != null and map.message_box != null and map.message_box.is_holding():
		map.message_box.close()
	NovaScript.pending = save_state()
	NovaScript.pending["kind"] = info.get("kind", "")
	NovaScript.pending["info"] = info
	NovaScript.battle_outcome = 0
	if map == null or not map.request_battle(info):
		NovaScript.pending = {}
		NovaScript.battle_outcome = outcome_if_none
		after_battle(info, outcome_if_none)
		return null
	return STOP


func save_state() -> Dictionary:
	return {"path": program.path, "pc": pc, "stack": Array(stack), "comparison": comparison,
		"map": map.scene_file_path if map != null else "", "object": String(object.name) if object != null else "",
		"data": _saveable(data)}


## Los datos sin nodos ni objetos (no sobreviven al cambio de escena).
static func _saveable(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d:
		if typeof(d[k]) != TYPE_OBJECT:
			out[k] = d[k]
	return out.duplicate(true)


## Retoma tras el combate (NovaScript.resume_pending).
func restore(state: Dictionary, outcome: int) -> void:
	pc = int(state.get("pc", 0))
	stack.assign(state.get("stack", []))
	comparison = int(state.get("comparison", 1))
	data = state.get("data", {}).duplicate(true)
	if map != null:
		map.player_controls_locked = true
	after_battle(state.get("info", {}), outcome)


## Lo que hace cada tipo de combate al acabar (VAR_RESULT, entrenador vencido...).
func after_battle(info: Dictionary, outcome: int) -> void:
	NovaScript.set_var("VAR_RESULT", outcome)
	data["battle_outcome"] = outcome
	if String(info.get("kind", "")) == "trainer":
		var trainer := String(info.get("trainer", ""))
		if outcome == NovaScript.OUTCOME_WON and not trainer.is_empty():
			NovaScript.set_trainer_defeated(trainer, true)
		var trainer2 := String(info.get("trainer2", ""))   # trainerbattle_two_trainers
		if outcome == NovaScript.OUTCOME_WON and not trainer2.is_empty():
			NovaScript.set_trainer_defeated(trainer2, true)
		var cont := String(info.get("continue", ""))
		if outcome == NovaScript.OUTCOME_WON and not cont.is_empty():
			goto_label(cont)
		elif cont.is_empty() or outcome != NovaScript.OUTCOME_WON:
			# trainerbattle sin script de después: el script acaba tras el combate.
			pc = program.ops.size()
