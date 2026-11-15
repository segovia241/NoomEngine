extends Node
## Pruebas del RPG base (addons/nova_rpg) contra el comportamiento de pokeemerald, fotograma a
## fotograma. Los valores esperados salen de las tablas del código de C:
##   andar 1 px x 16 (sStep1Funcs), correr/surf 2 px x 8, girar en el sitio 8 fotogramas
##   (WALK_IN_PLACE_FAST), choque 32 (WALK_IN_PLACE_SLOW), salto de saliente 32 con sJumpY_High,
##   bici de carreras 16 -> 8 -> 4 fotogramas por casilla (sMachBikeSpeedCallbacks)...
##   godot --headless --path . res://tests/test_rpg_movement.tscn

const C := preload("res://addons/nova_rpg/rpg_const.gd")

var failures := 0
var checks := 0
## Comportamientos de tile que usan las pruebas (uno por casilla del atlas de prueba).
var behaviors := [0, C.MB_JUMP_SOUTH, C.MB_POND_WATER, C.MB_IMPASSABLE_WEST, C.MB_IMPASSABLE_EAST,
	C.MB_TALL_GRASS, C.MB_ICE, C.MB_BUMPY_SLOPE, C.MB_VERTICAL_RAIL, C.MB_NO_RUNNING]


func check(cond: bool, label: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("  FAIL ", label)


func _ready() -> void:
	test_walk()
	test_turn_in_place()
	test_run()
	test_bump()
	test_collisions()
	test_elevation()
	test_objects_block_previous_tile()
	test_ledge()
	test_directional_impassable()
	test_forced_movement_ice()
	test_npc_walk_back_and_forth()
	test_npc_wander_deterministic()
	test_mach_bike()
	test_acro_bike()
	test_surf()
	test_interaction()
	test_anim_alternation()
	test_sheet_3x4()
	print("\n%d comprobaciones" % checks)
	print("RESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# ---------------------------------------------------------------------------
# Mapa de prueba
# ---------------------------------------------------------------------------

func make_map(size := Vector2i(20, 20)) -> RpgMap:
	var map := RpgMap.new()
	map.auto_step = false
	map.rng_seed = 1234
	map.map_size = size
	var ts := TileSet.new()
	ts.tile_size = Vector2i(16, 16)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "behavior")
	ts.set_custom_data_layer_type(0, TYPE_INT)
	var src := TileSetAtlasSource.new()
	src.texture = ImageTexture.create_from_image(Image.create(16 * behaviors.size(), 16, false, Image.FORMAT_RGBA8))
	src.texture_region_size = Vector2i(16, 16)
	ts.add_source(src, 0)
	for i in behaviors.size():
		src.create_tile(Vector2i(i, 0))
		src.get_tile_data(Vector2i(i, 0), 0).set_custom_data("behavior", behaviors[i])
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = ts
	map.add_child(ground)
	var pts := TileSet.new()
	pts.tile_size = Vector2i(16, 16)
	var psrc := TileSetAtlasSource.new()
	psrc.texture = ImageTexture.create_from_image(Image.create(32, 256, false, Image.FORMAT_RGBA8))
	psrc.texture_region_size = Vector2i(16, 16)
	pts.add_source(psrc, 0)
	for y in 16:
		for x in 2:
			psrc.create_tile(Vector2i(x, y))
	var perm := TileMapLayer.new()
	perm.name = RpgMap.PERMISSIONS_LAYER
	perm.tile_set = pts
	map.add_child(perm)
	for y in size.y:
		for x in size.x:
			perm.set_cell(Vector2i(x, y), 0, Vector2i(0, 3))
			ground.set_cell(Vector2i(x, y), 0, Vector2i(0, 0))
	return map


func gfx(table := RpgObjectGraphics.AnimTable.STANDARD, w := 16) -> RpgObjectGraphics:
	var g := RpgObjectGraphics.new()
	g.texture = ImageTexture.create_from_image(Image.create(w * 27, 32, false, Image.FORMAT_RGBA8))
	g.frame_size = Vector2i(w, 32)
	g.anim_table = table
	return g


func add_player(map: RpgMap, tile: Vector2i) -> PlayerAvatar:
	var p := PlayerAvatar.new()
	p.name = "Player"
	p.graphics = gfx(RpgObjectGraphics.AnimTable.BRENDAN_MAY_NORMAL)
	p.graphics_mach_bike = gfx(RpgObjectGraphics.AnimTable.STANDARD, 32)
	p.graphics_acro_bike = gfx(RpgObjectGraphics.AnimTable.ACRO_BIKE, 32)
	p.graphics_surfing = gfx(RpgObjectGraphics.AnimTable.SURFING, 32)
	p.position = Vector2(tile * 16)
	map.add_child(p)
	return p


func add_npc(map: RpgMap, tile: Vector2i, type: int, rx := 0, ry := 0) -> ObjectEvent:
	var o := ObjectEvent.new()
	o.name = "Npc%d" % map.get_child_count()
	o.graphics = gfx()
	o.movement_type = type
	o.range_x = rx
	o.range_y = ry
	o.position = Vector2(tile * 16)
	map.add_child(o)
	return o


func start(map: RpgMap) -> void:
	add_child(map)
	# Primer fotograma sin entrada: efectos de suelo al aparecer (elevación desde el mapa)
	tick(map, 0)


func tick(map: RpgMap, held: int, n := 1) -> void:
	for i in n:
		map.forced_held_keys = held
		map.read_keys()
		map.step()


func set_perm(map: RpgMap, c: Vector2i, collision: int, elevation: int) -> void:
	(map.get_node(RpgMap.PERMISSIONS_LAYER) as TileMapLayer).set_cell(c, 0, Vector2i(collision, elevation))


func set_behavior(map: RpgMap, c: Vector2i, b: int) -> void:
	(map.get_node("Ground") as TileMapLayer).set_cell(c, 0, Vector2i(behaviors.find(b), 0))


func finish(map: RpgMap) -> void:
	map.queue_free()


# ---------------------------------------------------------------------------
# Pruebas
# ---------------------------------------------------------------------------

func test_walk() -> void:
	print("andar")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	start(map)
	check(p.current_elevation == 3, "al aparecer toma la elevación del mapa (3): %d" % p.current_elevation)
	# Mira al sur: abajo anda sin girar
	tick(map, RpgInput.DOWN)
	check(p.current_coords == Vector2i(5, 6) and p.previous_coords == Vector2i(5, 5), "el paso reserva destino y origen")
	check(p.sprite.y == 5 * 16 + 1, "1 px en el primer fotograma (sStep1Funcs): %d" % p.sprite.y)
	check(p.movement_action_id == C.MOVEMENT_ACTION_WALK_NORMAL_DOWN, "acción WALK_NORMAL_DOWN")
	tick(map, RpgInput.DOWN, 15)
	check(p.sprite.y == 6 * 16, "16 fotogramas por casilla: %d" % p.sprite.y)
	check(p.previous_coords == Vector2i(5, 6), "al terminar el paso previous = current")
	tick(map, RpgInput.DOWN)
	check(p.current_coords == Vector2i(5, 7) and p.sprite.y == 6 * 16 + 1, "sigue andando sin pausa entre casillas")
	tick(map, 0, 15)
	tick(map, 0, 3)
	check(p.sprite.y == 7 * 16 and p.current_coords == Vector2i(5, 7), "al soltar termina la casilla y se para")
	finish(map)


func test_turn_in_place() -> void:
	print("girar en el sitio")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	start(map)
	tick(map, RpgInput.RIGHT)
	check(p.facing_direction == C.DIR_EAST and p.current_coords == Vector2i(5, 5), "gira sin moverse")
	check(p.movement_action_id == C.MOVEMENT_ACTION_WALK_IN_PLACE_FAST_RIGHT, "WALK_IN_PLACE_FAST (girar)")
	check(p.running_state == C.TURN_DIRECTION, "runningState TURN_DIRECTION")
	tick(map, RpgInput.RIGHT, 7)
	check(p.sprite.x == 80, "8 fotogramas girando")
	tick(map, RpgInput.RIGHT)
	check(p.current_coords == Vector2i(6, 5) and p.sprite.x == 81, "en el fotograma 9 empieza a andar: %d" % p.sprite.x)
	# Toque corto: solo gira
	var map2 := make_map()
	var q := add_player(map2, Vector2i(5, 5))
	start(map2)
	tick(map2, RpgInput.LEFT)
	tick(map2, 0, 20)
	check(q.facing_direction == C.DIR_WEST and q.current_coords == Vector2i(5, 5), "un toque de dirección solo gira")
	finish(map)
	finish(map2)


func test_run() -> void:
	print("correr")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	start(map)
	tick(map, RpgInput.DOWN | RpgInput.B)
	check(p.movement_action_id == C.MOVEMENT_ACTION_PLAYER_RUN_DOWN, "B: PLAYER_RUN")
	check(p.test_flags(C.PLAYER_AVATAR_FLAG_DASH), "flag DASH")
	check(p.sprite.y == 82, "2 px por fotograma: %d" % p.sprite.y)
	tick(map, RpgInput.DOWN | RpgInput.B, 7)
	check(p.sprite.y == 96, "8 fotogramas por casilla corriendo: %d" % p.sprite.y)
	# No se puede correr sobre MB_NO_RUNNING
	var map2 := make_map()
	var q := add_player(map2, Vector2i(5, 5))
	set_behavior(map2, Vector2i(5, 5), C.MB_NO_RUNNING)
	start(map2)
	tick(map2, RpgInput.DOWN | RpgInput.B)
	check(q.movement_action_id == C.MOVEMENT_ACTION_WALK_NORMAL_DOWN, "MB_NO_RUNNING: anda en vez de correr")
	finish(map)
	finish(map2)


func test_bump() -> void:
	print("chocar")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	set_perm(map, Vector2i(5, 6), 1, 3)
	var sounds: Array = []
	p.sound_requested.connect(func(s): sounds.append(s))
	start(map)
	tick(map, RpgInput.DOWN)
	check(p.movement_action_id == C.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_DOWN and p.current_coords == Vector2i(5, 5),
		"contra una pared: WALK_IN_PLACE_SLOW sin moverse")
	check(sounds == [&"wall_hit"], "sonido de choque")
	tick(map, RpgInput.DOWN, 31)
	check(sounds.size() == 1, "el choque dura 32 fotogramas")
	tick(map, RpgInput.DOWN)
	check(sounds.size() == 2, "y se repite mientras se mantiene la dirección")
	finish(map)


func test_collisions() -> void:
	print("colisiones (GetCollisionAtCoords)")
	var map := make_map(Vector2i(10, 10))
	var p := add_player(map, Vector2i(0, 0))
	var npc := add_npc(map, Vector2i(4, 4), C.MOVEMENT_TYPE_FACE_DOWN)
	set_perm(map, Vector2i(2, 0), 1, 3)
	start(map)
	check(p.get_collision_at_coords(1, 0, C.DIR_EAST) == C.COLLISION_NONE, "casilla libre")
	check(p.get_collision_at_coords(2, 0, C.DIR_EAST) == C.COLLISION_IMPASSABLE, "casilla bloqueada")
	check(p.get_collision_at_coords(-1, 0, C.DIR_WEST) == C.COLLISION_IMPASSABLE, "fuera del mapa")
	check(p.get_collision_at_coords(4, 4, C.DIR_SOUTH) == C.COLLISION_OBJECT_EVENT, "otro objeto")
	npc.range_x = 1
	npc.initial_coords = Vector2i(4, 4)
	check(npc.get_collision_at_coords(6, 4, C.DIR_EAST) == C.COLLISION_OUTSIDE_RANGE, "fuera del rango del NPC")
	check(npc.get_collision_at_coords(5, 4, C.DIR_EAST) == C.COLLISION_NONE, "dentro del rango")
	finish(map)


func test_elevation() -> void:
	print("elevación")
	var map := make_map(Vector2i(10, 10))
	var p := add_player(map, Vector2i(1, 1))
	set_perm(map, Vector2i(2, 1), 0, 4)
	set_perm(map, Vector2i(1, 2), 0, 0)
	set_perm(map, Vector2i(0, 1), 0, 15)
	start(map)
	check(p.get_collision_at_coords(2, 1, C.DIR_EAST) == C.COLLISION_ELEVATION_MISMATCH, "otra elevación bloquea")
	check(p.get_collision_at_coords(1, 2, C.DIR_SOUTH) == C.COLLISION_NONE, "elevación 0 (transición) no bloquea")
	check(p.get_collision_at_coords(0, 1, C.DIR_WEST) == C.COLLISION_NONE, "elevación 15 (multinivel) no bloquea")
	# Al pisar una casilla de transición la elevación pasa a 0 (y previous se queda en 3)
	tick(map, RpgInput.DOWN, 16)
	tick(map, 0, 2)
	check(p.current_elevation == 0 and p.previous_elevation == 3, "transición: elevación 0, previous 3 (%d, %d)" % [p.current_elevation, p.previous_elevation])
	check(ObjectEvent.are_elevations_compatible(0, 4), "objeto a elevación 0 es compatible con cualquiera")
	finish(map)


func test_objects_block_previous_tile() -> void:
	print("objetos ocupan current y previous")
	var map := make_map(Vector2i(10, 10))
	var p := add_player(map, Vector2i(2, 2))
	var npc := add_npc(map, Vector2i(5, 5), C.MOVEMENT_TYPE_NONE)
	start(map)
	npc.set_held_movement(C.MOVEMENT_ACTION_WALK_NORMAL_LEFT)
	tick(map, 0)
	check(npc.current_coords == Vector2i(4, 5) and npc.previous_coords == Vector2i(5, 5), "NPC a mitad de paso")
	check(p.get_collision_at_coords(5, 5, C.DIR_EAST) == C.COLLISION_OBJECT_EVENT, "la casilla que deja sigue bloqueada")
	check(p.get_collision_at_coords(4, 5, C.DIR_EAST) == C.COLLISION_OBJECT_EVENT, "la casilla a la que va está bloqueada")
	tick(map, 0, 15)
	check(p.get_collision_at_coords(5, 5, C.DIR_EAST) == C.COLLISION_NONE, "al terminar el paso la deja libre")
	finish(map)


func test_ledge() -> void:
	print("salientes")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	set_perm(map, Vector2i(5, 6), 1, 3)
	set_behavior(map, Vector2i(5, 6), C.MB_JUMP_SOUTH)
	var sounds: Array = []
	p.sound_requested.connect(func(s): sounds.append(s))
	start(map)
	tick(map, RpgInput.DOWN)
	check(p.movement_action_id == C.MOVEMENT_ACTION_JUMP_2_DOWN, "salto JUMP_2 aunque el saliente sea impasable")
	check(sounds == [&"ledge"], "sonido de saliente")
	check(p.sprite.y2 == -4 and p.sprite.y == 81, "altura inicial sJumpY_High[0] = -4: y2=%d y=%d" % [p.sprite.y2, p.sprite.y])
	check(p.has_shadow, "sombra durante el salto")
	var ys: Array = [p.sprite.y2]
	for i in 31:
		tick(map, RpgInput.DOWN)
		ys.append(p.sprite.y2)
		if i == 14:
			check(p.current_coords == Vector2i(5, 7), "a mitad del salto avanza la segunda casilla")
	var expect := []
	for t in 32:
		expect.append([-4, -6, -8, -10, -11, -12, -12, -12, -11, -10, -9, -8, -6, -4, 0, 0][t >> 1])
	expect[31] = 0
	check(ys == expect, "curva de altura del salto (32 fotogramas)")
	check(p.sprite.y == 7 * 16 and not p.has_shadow, "aterriza dos casillas más abajo")
	# Desde abajo, el saliente es una pared
	var map2 := make_map()
	var q := add_player(map2, Vector2i(5, 7))
	set_perm(map2, Vector2i(5, 6), 1, 3)
	set_behavior(map2, Vector2i(5, 6), C.MB_JUMP_SOUTH)
	start(map2)
	tick(map2, RpgInput.UP, 9)
	check(q.current_coords == Vector2i(5, 7) and q.movement_action_id == C.MOVEMENT_ACTION_WALK_IN_PLACE_SLOW_UP, "desde abajo choca")
	finish(map)
	finish(map2)


func test_directional_impassable() -> void:
	print("bloqueos por dirección")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	set_behavior(map, Vector2i(6, 5), C.MB_IMPASSABLE_WEST)
	set_behavior(map, Vector2i(5, 4), C.MB_IMPASSABLE_EAST)
	start(map)
	check(p.get_collision_at_coords(6, 5, C.DIR_EAST) == C.COLLISION_IMPASSABLE, "MB_IMPASSABLE_WEST no deja entrar desde el oeste")
	check(p.get_collision_at_coords(5, 4, C.DIR_NORTH) == C.COLLISION_NONE, "MB_IMPASSABLE_EAST no bloquea al entrar desde el sur")
	finish(map)


func test_forced_movement_ice() -> void:
	print("hielo (movimiento forzado)")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 2))
	for y in range(3, 8):
		set_behavior(map, Vector2i(5, y), C.MB_ICE)
	start(map)
	tick(map, RpgInput.DOWN, 16)
	tick(map, 0, 60)
	check(p.current_coords == Vector2i(5, 8), "resbala hasta salir del hielo: %s" % p.current_coords)
	finish(map)


func test_npc_walk_back_and_forth() -> void:
	print("NPC: ir y volver")
	var map := make_map()
	var p := add_player(map, Vector2i(1, 1))
	var npc := add_npc(map, Vector2i(10, 10), C.MOVEMENT_TYPE_WALK_LEFT_AND_RIGHT, 2, 0)
	start(map)
	var xs := {}
	for i in 300:
		tick(map, 0)
		xs[npc.current_coords.x] = true
		check(npc.current_coords.y == 10 and abs(npc.current_coords.x - 10) <= 2, "no sale del rango")
	var k := xs.keys()
	k.sort()
	# MovementType_WalkBackAndForth: va del inicio al extremo del rango (lado de su dirección
	# inicial, oeste) y vuelve al inicio; no cruza al otro lado.
	check(k == [8, 9, 10], "va y vuelve entre el inicio y el extremo oeste: %s" % [k])
	finish(map)


func test_npc_wander_deterministic() -> void:
	print("NPC: deambular con Random() de pokeemerald")
	var traces := []
	for run in 2:
		var map := make_map()
		map.rng_seed = 0xBEEF
		add_player(map, Vector2i(1, 1))
		var npc := add_npc(map, Vector2i(10, 10), C.MOVEMENT_TYPE_WANDER_AROUND, 2, 2)
		start(map)
		var trace := []
		for i in 600:
			tick(map, 0)
			trace.append(npc.current_coords)
			if abs(npc.current_coords.x - 10) > 2 or abs(npc.current_coords.y - 10) > 2:
				check(false, "deambular fuera de rango")
				break
		traces.append(trace)
		finish(map)
	check(traces[0] == traces[1], "misma semilla, mismo recorrido")
	check(traces[0].any(func(c): return c != Vector2i(10, 10)), "se mueve")
	RpgRandom.seed(1)
	check(RpgRandom.next() == ((1103515245 + 24691) & 0xFFFFFFFF) >> 16, "Random() = (1103515245 * x + 24691) >> 16")


func test_mach_bike() -> void:
	print("bici de carreras")
	var map := make_map(Vector2i(60, 10))
	var p := add_player(map, Vector2i(1, 5))
	p.registered_bike = PlayerAvatar.BIKE_MACH
	start(map)
	tick(map, RpgInput.SELECT)
	tick(map, 0)
	check(p.test_flags(C.PLAYER_AVATAR_FLAG_MACH_BIKE), "Select: sube a la bici")
	# Mira al sur: gira a la derecha primero
	tick(map, RpgInput.RIGHT, 8)
	var start_x := p.sprite.x
	var per_tile := []
	var last := p.current_coords.x
	var count := 0
	for i in 80:
		tick(map, RpgInput.RIGHT)
		count += 1
		if p.sprite.x - start_x >= 16 * (per_tile.size() + 1):
			per_tile.append(count)
			count = 0
	check(per_tile.slice(0, 5) == [16, 8, 4, 4, 4], "acelera: 16, 8 y 4 fotogramas por casilla: %s" % [per_tile])
	check(p.get_player_speed() == C.PLAYER_SPEED_FASTEST, "velocidad máxima")
	finish(map)


func test_acro_bike() -> void:
	print("bici acrobática")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	p.registered_bike = PlayerAvatar.BIKE_ACRO
	start(map)
	tick(map, RpgInput.SELECT)
	tick(map, 0)
	check(p.test_flags(C.PLAYER_AVATAR_FLAG_ACRO_BIKE), "Select: sube a la acrobática")
	tick(map, RpgInput.B)
	check(p.acro_bike_state == C.ACRO_STATE_WHEELIE_STANDING, "B parado: caballito")
	check(p.movement_action_id == C.MOVEMENT_ACTION_ACRO_POP_WHEELIE_DOWN, "acción POP_WHEELIE")
	# 8 fotogramas de la animación del caballito (2 x 4) + 40 con B mantenido
	tick(map, RpgInput.B, 8 + 38)
	check(p.acro_bike_state == C.ACRO_STATE_WHEELIE_STANDING, "aún en caballito antes de 40 fotogramas")
	tick(map, RpgInput.B, 4)
	check(p.acro_bike_state == C.ACRO_STATE_BUNNY_HOP, "mantener B 40 fotogramas: saltos")
	tick(map, 0, 30)
	check(p.acro_bike_state == C.ACRO_STATE_NORMAL, "al soltar B vuelve a normal")
	# Moverse en la acrobática: FASTER (4 fotogramas por casilla), RIDE_WATER_CURRENT en el C
	tick(map, RpgInput.DOWN)
	check(p.movement_action_id == C.MOVEMENT_ACTION_RIDE_WATER_CURRENT_DOWN, "anda con RIDE_WATER_CURRENT")
	tick(map, RpgInput.DOWN, 5)
	tick(map, 0, 10)
	check(p.current_coords == Vector2i(5, 6) and p.sprite.y == 96, "6 fotogramas por casilla (MOVE_SPEED_FAST_2): y=%d" % p.sprite.y)
	finish(map)


func test_surf() -> void:
	print("surf")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 3))
	for y in range(5, 10):
		for x in range(2, 9):
			set_perm(map, Vector2i(x, y), 0, 1)
			set_behavior(map, Vector2i(x, y), C.MB_POND_WATER)
	start(map)
	tick(map, RpgInput.DOWN, 16)
	tick(map, 0, 3)
	check(p.current_coords == Vector2i(5, 4), "frente al agua")
	tick(map, RpgInput.DOWN, 9)
	check(p.current_coords == Vector2i(5, 4), "el agua bloquea a pie (elevación 1)")
	check(p.is_facing_surfable_water(), "IsPlayerFacingSurfableFishableWater")
	tick(map, RpgInput.A)
	for i in 120:
		tick(map, 0)
	check(p.test_flags(C.PLAYER_AVATAR_FLAG_SURFING) and p.current_coords == Vector2i(5, 5), "A: salta al agua y surfea: %s" % p.current_coords)
	check(p.current_elevation == 1, "en el agua, elevación 1")
	check(p.surf_blob != null, "Pokémon de surf")
	tick(map, RpgInput.DOWN)
	check(p.movement_action_id == C.MOVEMENT_ACTION_WALK_FAST_DOWN, "surf: WALK_FAST (2 px por fotograma)")
	tick(map, RpgInput.DOWN, 7)
	tick(map, 0, 2)
	check(p.current_coords == Vector2i(5, 6), "una casilla en 8 fotogramas")
	# Volver a tierra: arriba hasta que baja del agua
	for i in 120:
		tick(map, RpgInput.UP)
		if not p.test_flags(C.PLAYER_AVATAR_FLAG_SURFING):
			break
	tick(map, 0, 60)
	check(not p.test_flags(C.PLAYER_AVATAR_FLAG_SURFING) and p.current_coords == Vector2i(5, 4),
		"al llegar a la orilla baja del agua: %s" % p.current_coords)
	check(p.surf_blob == null, "desaparece el Pokémon de surf")
	finish(map)


func test_interaction() -> void:
	print("hablar con A")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	var npc := add_npc(map, Vector2i(5, 6), C.MOVEMENT_TYPE_FACE_UP)
	npc.message = "Hola"
	var talked := []
	map.object_interacted.connect(func(o): talked.append(o))
	start(map)
	tick(map, RpgInput.A)
	tick(map, 0, 3)
	check(talked == [npc], "señal object_interacted")
	check(npc.facing_direction == C.DIR_NORTH, "el NPC mira al jugador")
	check(map.message_box.is_open() and map.player_controls_locked, "mensaje abierto y controles bloqueados")
	tick(map, RpgInput.DOWN, 5)
	check(p.current_coords == Vector2i(5, 5), "no se mueve con el mensaje abierto")
	tick(map, RpgInput.A)
	tick(map, 0, 2)
	check(not map.message_box.is_open() and not map.player_controls_locked, "A cierra el mensaje y libera")
	finish(map)


func test_anim_alternation() -> void:
	print("animación (pasos alternos)")
	var map := make_map()
	var p := add_player(map, Vector2i(5, 5))
	start(map)
	var frames := []
	for i in 32:
		tick(map, RpgInput.DOWN)
		frames.append(p.sprite.image_value)
	# sAnim_GoSouth: 3 (8), 0 (8), 4 (8), 0 (8). Parado, FaceDirection deja la animación en el
	# comando 1; SetStepAnimHandleAlternation salta del 1 al 2: el primer paso usa la imagen 4,
	# el segundo (desde el comando 3) vuelve al 0: imagen 3. Pasos alternos.
	check(frames.slice(0, 8) == [4, 4, 4, 4, 4, 4, 4, 4] and frames.slice(8, 16) == [0, 0, 0, 0, 0, 0, 0, 0],
		"primer paso: imagen 4 y luego quieto: %s" % [frames.slice(0, 16)])
	check(frames.slice(16, 24) == [3, 3, 3, 3, 3, 3, 3, 3], "segundo paso: el otro pie (imagen 3): %s" % [frames.slice(16, 24)])
	finish(map)


func test_sheet_3x4() -> void:
	print("hoja 3x4 (96x128)")
	var tex := ImageTexture.create_from_image(Image.create(96, 128, false, Image.FORMAT_RGBA8))
	var g := RpgObjectGraphics.from_sheet_3x4(tex, true)
	check(g.frame_size == Vector2i(32, 32), "fotogramas de 32x32")
	# Filas: arriba (0-2), abajo (3-5), izquierda (6-8), derecha (9-11); columna 0 quieto
	var expect := {0: 3, 1: 0, 2: 6, 3: 4, 4: 5, 5: 1, 6: 2, 7: 7, 8: 8}
	for image in expect:
		var f: int = expect[image]
		var r: Array = g.frame_region(image, false)
		check(r[0] == Rect2((f % 3) * 32, (f / 3) * 32, 32, 32) and not r[1], "imagen %d -> fotograma %d" % [image, f])
	var east: Array = g.frame_region(2, true)
	check(east[0] == Rect2(0, 96, 32, 32) and not east[1], "mirar al este: walk_right_0 sin voltear")
	var run: Array = g.frame_region(12, false)
	check(run[0] == Rect2(32, 32, 32, 32), "correr al sur reutiliza walk_down_1")
	check(g.anim_table == RpgObjectGraphics.AnimTable.BRENDAN_MAY_NORMAL, "jugador: tabla con correr")
