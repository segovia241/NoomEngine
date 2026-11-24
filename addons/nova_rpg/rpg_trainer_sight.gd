class_name RpgTrainerSight
extends RefCounted
## Entrenadores que te ven, como en Black 2 / White 2: port de pokebw2/src/ov036/event_trainer_eye.c
## (EventTrainerEye_*) y del guion de la ROM que lo usa (res/field/scripts/global_3000.s:
## TrainerBGMPlayPush, TrainerEyeEventStart, TrainerSayMessage, CallTrainerBattle, TrainerFlagSet).
##
## - Un ObjectEvent con `trainer_type` (NORMAL: mira al frente; TODAS_DIRECCIONES: a los cuatro lados)
##   y `trainer_range` > 0 es un entrenador con visión. Su entrenador (TRAINER_X) es el del primer
##   trainerbattle_* de su script (script_label) o, sin script, su `trainer` (frases de su TrainerData).
## - RpgMap.try_trainer_sight (cada fotograma con el jugador libre y quieto, y al acabar cada paso)
##   busca el primero que te ve y no está vencido (EventTrainerEye_FindClashActor) y lanza Approach:
##   su música de «te ha visto», se gira, el «!» con su sonido, 30 fotogramas, anda hasta ti, 8
##   fotogramas, te giras hacia él (EVENT_TRAINER_EYE_ROUTINES) y corre su script, que dice la frase y
##   empieza el combate. Al ganar queda vencido (trainer:TRAINER_X) y ya no te ve.
## Los tiempos de B2W2 son a 30 fps; aquí, a 60, van al doble. El mapa 3D usa las mismas cuentas
## (line_of_sight) en Campo3DBW2. Uso: docs/ENTRENADORES.md.

## EventTrainerEyeSub_Wait30F y _Wait8F, a 60 fps.
const WAIT_AFTER_EMOTE := 60
const WAIT_BEFORE_TURN := 16
## B2W2 prueba arriba, abajo, izquierda y derecha (DIR_UP..DIR_RIGHT) en ese orden.
const ALL_DIRS: PackedInt32Array = [RpgConst.DIR_NORTH, RpgConst.DIR_SOUTH, RpgConst.DIR_WEST, RpgConst.DIR_EAST]
## Programas de los entrenadores sin script (solo `trainer`): una ruta inventada por entrenador.
const BUILTIN_PREFIX := "res://__nova_entrenador__/"
## Frase de antes del combate si su TrainerData no tiene intro_text.
const DEFAULT_INTRO := "¡Nuestras miradas se han cruzado! ¡A luchar!"


## EventTrainerEye_CalcLineOfSight_U/D/L/R: distancia (casillas) a la que `trainer` ve a `player`
## mirando a `dir` con `range`, o -1 si no le ve. (Sin la altura: el mapa 2D la mira aparte.)
static func line_of_sight(dir: int, sight_range: int, trainer: Vector2i, player: Vector2i) -> int:
	match dir:
		RpgConst.DIR_NORTH:
			if trainer.x == player.x and player.y < trainer.y and player.y >= trainer.y - sight_range:
				return trainer.y - player.y
		RpgConst.DIR_SOUTH:
			if trainer.x == player.x and player.y > trainer.y and player.y <= trainer.y + sight_range:
				return player.y - trainer.y
		RpgConst.DIR_WEST:
			if trainer.y == player.y and player.x < trainer.x and player.x >= trainer.x - sight_range:
				return trainer.x - player.x
		RpgConst.DIR_EAST:
			if trainer.y == player.y and player.x > trainer.x and player.x <= trainer.x + sight_range:
				return player.x - trainer.x
	return -1


## Las direcciones en las que mira un entrenador de ese tipo (EventTrainerEye_CheckActorClash).
static func sight_dirs(trainer_type: int, facing: int) -> PackedInt32Array:
	if trainer_type == ObjectEvent.TRAINER_TYPE_ALL_DIRECTIONS:
		return ALL_DIRS
	if trainer_type == ObjectEvent.TRAINER_TYPE_NORMAL or trainer_type == ObjectEvent.TRAINER_TYPE_BURIED:
		return PackedInt32Array([facing])
	return PackedInt32Array()


## EventTrainerEye_FindClashActor: el primer entrenador que ve al jugador y no está vencido.
## {object, distance, dir, trainer} o {} si ninguno.
static func find_trainer(map: RpgMap) -> Dictionary:
	if map == null or map.player == null or not _can_battle():
		return {}
	var p := map.player.current_coords
	for o in map.objects:
		if o == map.player or not is_instance_valid(o) or o.invisible or o.trainer_range <= 0:
			continue
		if o.trainer_type == ObjectEvent.TRAINER_TYPE_NONE:
			continue
		for dir in sight_dirs(o.trainer_type, o.facing_direction):
			var dist := line_of_sight(dir, o.trainer_range, o.current_coords, p)
			if dist < 0 or not o.does_elevation_match(map.player.current_elevation):
				continue
			if path_blocked(map, o, dir, dist):
				continue
			var trainer := trainer_of(map, o)
			if trainer.is_empty() or is_defeated(trainer):
				continue
			return {"object": o, "distance": dist, "dir": dir, "trainer": trainer}
	return {}


## EventTrainerEye_CheckPathObstacle: algo entre el entrenador y el jugador (las casillas de en
## medio, libres; en la última tiene que estar el jugador). El límite de deambular no cuenta.
static func path_blocked(map: RpgMap, o: ObjectEvent, dir: int, dist: int) -> bool:
	if dist == 0:
		return false
	var v := ObjectEvent.dir_vector(dir)
	var pos := o.current_coords + v
	for i in dist - 1:
		var c := o.get_collision_at_coords(pos.x, pos.y, dir)
		if c != RpgConst.COLLISION_NONE and c != RpgConst.COLLISION_OUTSIDE_RANGE:
			return true
		pos += v
	return pos != map.player.current_coords


## Con al menos un Pokémon que pueda luchar (FieldEventProvider_CountAlivePartyMembers).
static func _can_battle() -> bool:
	var pd := PlayerData.current
	if pd == null:
		return true
	for pk in pd.party:
		if pk != null and not pk.is_fainted():
			return true
	return false


## ¿Vencido? Con dos (trainerbattle_two_trainers), solo si lo están los dos.
static func is_defeated(trainer: String) -> bool:
	for t in trainer.split(",", false):
		if not NovaScript.trainer_defeated(t):
			return false
	return true


## El entrenador de un objeto: su `trainer` o el del primer trainerbattle_* de su script
## (GetNPCTrainerIDFromSCRID). Con dos entrenadores, «TRAINER_A,TRAINER_B». "" si no tiene.
static func trainer_of(map: RpgMap, o: ObjectEvent) -> String:
	if o.script_label.is_empty():
		return o.trainer
	var s := script_of(map, o)
	if s.is_empty():
		return o.trainer
	var p := NovaScript.load_program(s[0])
	if not p.error.is_empty() or not p.has_label(s[1]):
		return o.trainer
	var i := int(p.labels[s[1]])
	# Hasta el primer end/return o un salto (el trainerbattle va al principio del script).
	while i < p.ops.size() and i < int(p.labels[s[1]]) + 64:
		var op: Dictionary = p.ops[i]
		var name := String(op["op"])
		if name.begins_with("trainerbattle"):
			var args: Array = op["args"]
			if name == "trainerbattle_two_trainers" and args.size() > 3:
				return "%s,%s" % [args[0], args[3]]
			return String(args[0]) if not args.is_empty() else o.trainer
		if name in ["end", "return", "goto", "releaseall"] or name.begins_with("."):
			break
		i += 1
	return o.trainer


## [ruta del .pks, etiqueta] del script de un objeto (su script_label, o el que se genera para un
## entrenador sin script). [] si no tiene.
static func script_of(map: RpgMap, o: ObjectEvent) -> Array:
	var label := o.script_label
	if label.is_empty():
		if o.trainer.is_empty():
			return []
		return builtin_script(o.trainer)
	var path := map.script_file
	if label.contains(".pks:"):
		path = label.get_slice(".pks:", 0) + ".pks"
		label = label.get_slice(".pks:", 1)
	if path.is_empty():
		return []
	return [path, label]


## El script de un entrenador configurado solo en el inspector (`trainer`): lo mismo que se
## escribiría a mano en un .pks, con las frases de su TrainerData:
##   lock / faceplayer / trainerbattle_single(TRAINER_X, intro, derrota) / msgbox(después) / release
## Se compila una vez y queda en la caché de NovaScript con una ruta inventada.
static func builtin_script(trainer: String) -> Array:
	var path := BUILTIN_PREFIX + trainer + ".pks"
	var label := "NovaEntrenador_" + trainer
	if NovaScript.has_program(path):
		return [path, label]
	var td := NovaScript.trainer_data(trainer)
	if td == null:
		push_error("RpgTrainerSight: no hay datos del entrenador %s" % trainer)
		return []
	var intro := td.intro_text if not td.intro_text.is_empty() else DEFAULT_INTRO
	var after := td.after_text if not td.after_text.is_empty() else td.lose_text
	var src := "script %s {\n    lock\n    faceplayer\n    trainerbattle_single(%s, \"%s\", \"%s\")\n" % [
		label, trainer, _pks_string(intro), _pks_string(td.lose_text)]
	if not after.is_empty():
		src += "    msgbox(\"%s\")\n" % _pks_string(after)
	src += "    release\n    end\n}\n"
	NovaScript.add_program(path, src)
	return [path, label]


## Un texto del inspector como cadena de .pks: párrafo en blanco = \p, salto = \n.
static func _pks_string(t: String) -> String:
	return t.strip_edges().replace("\\", "\\\\").replace("\"", "\\\"").replace("\n\n", "\\p").replace("\n", "\\n")


## Lanza el acercamiento de lo que encontró find_trainer.
static func start(map: RpgMap, found: Dictionary) -> Approach:
	var a := Approach.new(map, found)
	map.add_task(a)
	return a


## EventTrainerEye_Callback con un entrenador (EventTrainerEyeWork, una rutina por estado), y luego
## su script. El jugador no se mueve desde que le ven hasta que acaba el combate.
class Approach:
	extends RpgTask
	enum { START, TURN, WAIT_TURN, EMOTE, WAIT_EMOTE, WAIT_30, WALK, WAIT_WALK, WAIT_8, TURN_PLAYER, SCRIPT }
	var map: RpgMap
	var obj: ObjectEvent
	var trainer := ""
	var dir := 0
	## Casillas que le quedan (data.range: va bajando a cada paso hasta 1).
	var distance := 0
	var state := START
	var timer := 0
	var emote: RpgFieldEffects.Effect
	## Lo que ha pasado (para las pruebas): «music», «emote», «step», «turn_player», «script».
	var log: PackedStringArray = []

	func _init(m: RpgMap, found: Dictionary) -> void:
		map = m
		obj = found["object"]
		trainer = String(found["trainer"])
		dir = int(found["dir"])
		distance = int(found["distance"])
		keeps_controls = true
		map.player_controls_locked = true
		for o in map.objects:
			if o != obj and o != map.player:
				o.freeze()
		# TrainerBGMPlayPush: la música de «te ha visto» de su clase, antes del «!».
		var td := NovaScript.trainer_data(trainer.get_slice(",", 0))
		var music := td.encounter_track() if td != null else null
		if music != null:
			var now := RpgMusic.current()
			if now == null or now.stream != music.stream:
				RpgMusic.play(music, map.get_tree(), 0.0)
			log.append("music")

	func run() -> void:
		if not is_instance_valid(obj) or map.player == null:
			done = true
			map.player_controls_locked = false
			return
		match state:
			START:
				# EventTrainerEyeSub_StartMove / ForceTrainerDir / DecideJumpOut: que acaben su paso
				# el entrenador y el jugador.
				if obj.single_movement_active or not map.player.is_standing_still():
					return
				map.player.player_freeze()
				map.player.stop_avatar()
				obj.freeze()
				state = TURN
			TURN:
				obj.clear_held_movement_if_active()
				obj.set_held_movement(ObjectEvent.get_face_direction_movement_action(dir))
				state = WAIT_TURN
			WAIT_TURN:
				# set_held_movement lo descongela: al acabar, otra vez quieto (como ScriptMovement), para
				# que su tipo de movimiento no le gire.
				if obj.clear_held_movement_if_finished() != 0:
					obj.freeze()
					state = EMOTE
			EMOTE:
				# StartTerrainEffect: FldeffEmotionBubble_SetActor (el «!» y su sonido).
				if map.field_effects != null:
					emote = map.field_effects.start_emotion_bubble(obj, RpgFieldEffects.EMOTION_EXCLAMATION)
				log.append("emote")
				state = WAIT_EMOTE
			WAIT_EMOTE:
				if emote == null or not emote.alive:
					state = WAIT_30
			WAIT_30:
				timer += 1
				if timer >= WAIT_AFTER_EMOTE:
					timer = 0
					state = WALK
			WALK:
				# DecideWalkOrStop / WalkOneStepToPlayer (ACMD_WALK_8F: un paso normal).
				if distance <= 1:
					state = WAIT_8
					return
				obj.clear_held_movement_if_active()
				obj.set_held_movement(ObjectEvent.get_walk_normal_movement_action(dir))
				log.append("step")
				state = WAIT_WALK
			WAIT_WALK:
				if obj.clear_held_movement_if_finished() != 0:
					obj.freeze()
					distance -= 1
					state = WALK
			WAIT_8:
				timer += 1
				if timer >= WAIT_BEFORE_TURN:
					timer = 0
					state = TURN_PLAYER
			TURN_PLAYER:
				var p := map.player.current_coords
				var d := ObjectEvent.get_direction_to_face(p.x, p.y, obj.current_coords.x, obj.current_coords.y)
				if d != map.player.facing_direction:
					map.player.object_event_turn(d)
					log.append("turn_player")
				state = SCRIPT
			SCRIPT:
				obj.clear_held_movement_if_finished()
				done = true
				log.append("script")
				var s := RpgTrainerSight.script_of(map, obj)
				if s.is_empty() or map.run_trainer_script(obj, s[0], s[1]) == null:
					map.release_controls()
