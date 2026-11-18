class_name RpgMapTravel
extends RefCounted
## Viajes entre mapas: warps (puertas, felpudos, escaleras) y conexiones. Guarda lo que tiene que
## sobrevivir al cambio de escena (a dónde se llega, el último nombre de lugar enseñado, el
## fundido) y las tareas de pokeemerald:
##   DoorEnterTask  Task_DoDoorWarp (field_screen_effect.c): congela, suena y se abre la puerta, el
##                  jugador da un paso hacia ella, desaparece, se cierra, se funden la música y la
##                  pantalla y se cambia de mapa.
##   DoorExitTask   Task_ExitDoor: el jugador aparece en la puerta abierta, sale un paso, se cierra.
##   FadeWarpTask   DoWarp (felpudos con flecha, escaleras): fundido y cambio de mapa.
## Las conexiones no tienen tarea ni fundido (cross): al pisar el mapa de al lado, ese mapa (ya
## instanciado de antemano) entra en el árbol en el mismo sitio del mundo y el jugador y sus
## seguidores pasan a él tal cual, a mitad de paso y con su cámara; el mapa viejo le cede sus capas
## ya dibujadas como conexión y se va. No hay recarga ni salto: como en pokeemerald, que cambia de
## mapa sin dejar de andar.

## A dónde se llega en el próximo mapa: {"kind": "warp", "warp": id, "facing": dir} o
## {"kind": "connection", "coords": Vector2i, "facing": dir, "flags": flags del jugador}.
static var pending: Dictionary = {}
## Nombre del último lugar cuyo cartel se enseñó (para no repetirlo al volver al mismo lugar).
static var last_place_name := ""
## Traspaso de un cruce en curso (lo lee el _ready del mapa nuevo): {"from": mapa viejo,
## "carried": objetos que pasan (jugador y seguidores), "followers": RpgFollowers}.
static var handoff: Dictionary = {}
## Escenas de mapa cargadas (las conexiones se precargan): ruta -> PackedScene.
static var _scenes := {}
static var _fade_layer: CanvasLayer
static var _fade_rect: ColorRect


# --- Fundido a negro (sobrevive al cambio de escena) ---------------------------------------------

static func _fade_node() -> ColorRect:
	if _fade_rect != null and is_instance_valid(_fade_rect):
		return _fade_rect
	var tree := Engine.get_main_loop() as SceneTree
	_fade_layer = CanvasLayer.new()
	_fade_layer.name = "RpgScreenFade"
	_fade_layer.layer = 90
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0, 0, 0, 0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)
	tree.root.add_child.call_deferred(_fade_layer)
	return _fade_rect


## Funde a negro (alpha 1) o desde negro (alpha 0). Devuelve el Tween.
static func fade(alpha: float, seconds: float) -> Tween:
	var r := _fade_node()
	var tw := r.create_tween()
	tw.tween_property(r, "color:a", alpha, maxf(seconds, 0.001))
	return tw


static func set_black(on: bool) -> void:
	_fade_node().color.a = 1.0 if on else 0.0


static func is_black() -> bool:
	return _fade_rect != null and is_instance_valid(_fade_rect) and _fade_rect.color.a > 0.99


# --- Escenas ---------------------------------------------------------------------------------------

## Empieza a cargar una escena de mapa en segundo plano.
static func preload_map(path: String) -> void:
	if path.is_empty() or _scenes.has(path) or not ResourceLoader.exists(path):
		return
	ResourceLoader.load_threaded_request(path)
	_scenes[path] = null


## La escena de un mapa (espera a que acabe de cargar si estaba en ello).
static func map_scene(path: String) -> PackedScene:
	if _scenes.get(path) != null:
		return _scenes[path]
	var s: PackedScene = null
	if _scenes.has(path) and ResourceLoader.load_threaded_get_status(path) != ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		s = ResourceLoader.load_threaded_get(path)
	if s == null:
		s = load(path)
	_scenes[path] = s
	return s


## Cambia al mapa de destino de un warp (sin animación: la hacen las tareas).
static func go_through(map: RpgMap, warp: RpgWarp) -> void:
	pending = {"kind": "warp", "warp": warp.target_warp, "facing": map.player.facing_direction if map.player else 1,
		"from": map.scene_file_path}
	map.warp_started.emit(warp)
	map.get_tree().change_scene_to_packed(map_scene(warp.target_map))


## Pasa al mapa de una conexión sin cambiar de escena de golpe. `c` es la entrada de
## RpgMap.connected (su "offset": dónde empieza el otro mapa, en casillas de este).
static func cross(map: RpgMap, c: Dictionary) -> void:
	var conn: RpgMapConnection = c["connection"]
	var off: Vector2i = c["offset"]
	var other: RpgMap = map.take_prepared(conn.map)
	if other == null:
		other = map_scene(conn.map).instantiate() as RpgMap
	# El jugador del otro mapa sobra: pasa el de ahora.
	var own := _find_player(other)
	var slot: Node = other
	if own != null:
		slot = own.get_parent()
		slot.remove_child(own)
		own.free()
	var carried: Array = [map.player]
	if map.followers != null:
		carried.append_array(map.followers.chain())
	for o in carried:
		_shift(o, -off)
		o.get_parent().remove_child(o)
		slot.add_child(o)
		o.map = other
	var fol := map.followers
	if fol != null:
		map.remove_child(fol)
		other.add_child(fol)
		fol.map = other
		map.followers = null
	# La cámara del jugador sigue igual: el mapa viejo ya no la toca al irse.
	map.detach_camera()
	handoff = {"from": map, "carried": carried, "followers": fol, "path": map.scene_file_path}
	pending = {"kind": "seamless"}
	other.position = map.position + Vector2(off * RpgMap.TILE)
	var tree := map.get_tree()
	var parent := map.get_parent()
	parent.add_child(other)   # _ready: toma el traspaso (capas del viejo, jugador, seguidores)
	tree.current_scene = other
	handoff = {}
	# Fuera del árbol ya no se ve ni corre; se libera unos fotogramas después, para no sumar ese
	# coste al fotograma del cruce.
	parent.remove_child(map)
	tree.create_timer(0.25).timeout.connect(map.free)


static func _find_player(n: Node) -> PlayerAvatar:
	for c in n.get_children():
		if c is PlayerAvatar:
			return c
		var p := _find_player(c)
		if p != null:
			return p
	return null


## Mueve un objeto `d` casillas (todas sus coordenadas y su posición en píxeles).
static func _shift(o: ObjectEvent, d: Vector2i) -> void:
	o.current_coords += d
	o.previous_coords += d
	o.initial_coords += d
	o.sprite.x += d.x * RpgMap.TILE
	o.sprite.y += d.y * RpgMap.TILE
	o.position = Vector2(o.sprite.x, o.sprite.y)
	o.shift_follow_state(d)


# --- Tareas ----------------------------------------------------------------------------------------

## La animación de una puerta: un Sprite2D sobre su casilla que pasa por los fotogramas de
## `warp.door_frames` (FieldAnimateDoorOpen / FieldAnimateDoorClose).
class DoorAnim:
	var sprite: Sprite2D
	var warp: RpgWarp
	var frames: Array = []
	var index := 0
	var timer := 0
	var done := true

	func _init(map: RpgMap, w: RpgWarp) -> void:
		warp = w
		sprite = Sprite2D.new()
		sprite.centered = false
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = Vector2(w.tile() * RpgMap.TILE + w.door_offset) + Vector2(0, RpgMap.TILE - w.door_size.y)
		# Sobre las capas de prioridad 2 (va después en el árbol) y bajo los personajes.
		sprite.z_index = RpgMap.bg_z(2)
		sprite.visible = false
		map.add_child(sprite)

	## Abre (0 -> último) o cierra (último -> 0). Al cerrar del todo, el sprite se quita (vuelve el
	## tile cerrado del mapa).
	func start(open: bool) -> void:
		var n := warp.door_frame_count()
		frames = range(n) if open else range(n - 1, -1, -1)
		index = 0
		timer = 0
		done = n == 0
		if not done:
			sprite.texture = warp.door_frame(frames[0])
			sprite.visible = true

	## Deja la puerta abierta del todo (FieldSetDoorOpened).
	func set_open() -> void:
		var n := warp.door_frame_count()
		if n > 0:
			sprite.texture = warp.door_frame(n - 1)
			sprite.visible = true

	func update() -> void:
		if done:
			return
		timer += 1
		if timer < warp.door_frame_ticks:
			return
		timer = 0
		index += 1
		if index >= frames.size():
			done = true
			if frames[-1] == 0:
				sprite.visible = false
			return
		sprite.texture = warp.door_frame(frames[index])

	func free_sprite() -> void:
		if is_instance_valid(sprite):
			sprite.queue_free()


static func _play(map: RpgMap, stream: AudioStream) -> void:
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = stream
	map.get_tree().root.add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


## Task_DoDoorWarp: entrar por una puerta.
class DoorEnterTask:
	extends RpgTask
	var map: RpgMap
	var warp: RpgWarp
	var door: DoorAnim
	var state := 0
	var wait := 0

	func _init(m: RpgMap, w: RpgWarp) -> void:
		map = m
		warp = w

	func run() -> void:
		var p := map.player
		match state:
			0:
				for o in map.objects:
					if o != p:
						o.freeze()
				RpgMapTravel._play(map, warp.sound_open)
				door = DoorAnim.new(map, warp)
				door.start(true)
				state = 1
			1:
				door.update()
				if door.done:
					p.clear_held_movement_if_active()
					p.set_held_movement(ObjectEvent.get_walk_normal_movement_action(warp.enter_direction))
					state = 2
			2:
				if p.check_held_movement_status() == 1:
					p.clear_held_movement_if_finished()
					p.invisible = true
					RpgMapTravel._play(map, warp.sound_close)
					door.start(false)
					state = 3
			3:
				door.update()
				if door.done:
					RpgMusic.fade_out(warp.fade_time * 2.0)
					RpgMapTravel.fade(1.0, warp.fade_time)
					wait = int(warp.fade_time * 60.0) + 2
					state = 4
			4:
				wait -= 1
				if wait <= 0:
					done = true
					RpgMapTravel.go_through(map, warp)


## Task_ExitDoor: salir por una puerta al llegar.
class DoorExitTask:
	extends RpgTask
	var map: RpgMap
	var warp: RpgWarp
	var door: DoorAnim
	var state := 0
	var wait := 0

	func _init(m: RpgMap, w: RpgWarp) -> void:
		map = m
		warp = w
		door = DoorAnim.new(map, warp)
		door.set_open()
		map.player.invisible = true

	func run() -> void:
		var p := map.player
		match state:
			0:
				for o in map.objects:
					if o != p:
						o.freeze()
				RpgMapTravel.fade(0.0, warp.fade_time)
				wait = int(warp.fade_time * 60.0)
				state = 1
			1:
				wait -= 1
				if wait <= 0:
					p.invisible = false
					p.set_held_movement(ObjectEvent.get_walk_normal_movement_action(warp.exit_direction))
					state = 2
			2:
				if p.check_held_movement_status() == 1:
					RpgMapTravel._play(map, warp.sound_close)
					door.start(false)
					p.clear_held_movement_if_finished()
					state = 3
			3:
				door.update()
				if door.done:
					door.free_sprite()
					done = true
					map.release_controls()
					map.arrival_finished.emit()


## DoWarp: fundido y cambio de mapa (felpudos con flecha, escaleras, warps al pisar).
class FadeWarpTask:
	extends RpgTask
	var map: RpgMap
	var warp: RpgWarp
	var wait := -1

	func _init(m: RpgMap, w: RpgWarp) -> void:
		map = m
		warp = w

	func run() -> void:
		if wait < 0:
			for o in map.objects:
				o.freeze()
			RpgMapTravel._play(map, warp.sound_open)
			RpgMusic.fade_out(warp.fade_time * 2.0)
			RpgMapTravel.fade(1.0, warp.fade_time)
			wait = int(warp.fade_time * 60.0) + 2
			return
		wait -= 1
		if wait <= 0:
			done = true
			RpgMapTravel.go_through(map, warp)


## Llegada sin puerta: el jugador ya está en su casilla; se quita el fundido.
class FadeArrivalTask:
	extends RpgTask
	var map: RpgMap
	var wait := -1
	var time := 0.25

	func _init(m: RpgMap, seconds: float) -> void:
		map = m
		time = seconds

	func run() -> void:
		if wait < 0:
			RpgMapTravel.fade(0.0, time)
			wait = int(time * 60.0)
			return
		wait -= 1
		if wait <= 0:
			done = true
			map.release_controls()
			map.arrival_finished.emit()
