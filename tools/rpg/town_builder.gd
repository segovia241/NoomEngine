extends SceneTree
## Se ejecuta DENTRO de un proyecto generado por Nova (lo lanza tools/rpg/build_town_maps.gd) y
## crea con Godot los mapas de la plantilla con rutas res:// del proyecto:
##   res://data/tilesets/unova_outside.tres     tiles de 8 px de graphics/tilesets/unova/outside.png
##   res://data/tilesets/unova_pokecenter.tres  tiles de 16 px de graphics/tilesets/unova/pokecenter.png
##   res://scenes/maps/pokecenter.tscn          el interior del Centro Pokémon
##   res://scenes/maps/route_1.tscn             la Ruta 1 (conectada al norte del pueblo)
##   res://scenes/maps/map_test.tscn            el pueblo, con el Centro Pokémon, su puerta, la
##                                              conexión con la Ruta 1, su nombre y su música
## Los recursos (tilesets, música, cartel) los hace antes tools/rpg/build_town_assets.py.

const TILE := 16
const PC_DOOR := Vector2i(38, 26)          # casilla de la puerta del Centro en el pueblo
const ROUTE_SIZE := Vector2i(20, 30)
const ROUTE_OFFSET := 24                   # x de la ruta respecto al pueblo (camino x 9-10 = 33-34)
const ELEVATION := 3
## Hierba alta del tileset de pokeemerald (Outside de PokeDestiny, MB_TALL_GRASS) y su variante
## oscura (tile alternativo con MB_LONG_GRASS: la hierba oscura de B2W2, con combates dobles).
const TALL_GRASS := Vector2i(1, 1)
const DARK_GRASS_ALT := 1

var outside_ts: TileSet
var pc_ts: TileSet
var perm_ts: TileSet
var perm_source := 0


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://data/tilesets")
	outside_ts = _make_tileset("res://graphics/tilesets/unova/outside.png", 8)
	_save(outside_ts, "res://data/tilesets/unova_outside.tres")
	pc_ts = _make_tileset("res://graphics/tilesets/unova/pokecenter.png", 16)
	# El frente del mostrador (fila 26 del tileset): se habla con la enfermera por encima (MB_COUNTER).
	for x in 5:
		(pc_ts.get_source(0) as TileSetAtlasSource).get_tile_data(Vector2i(x, 26), 0).set_custom_data("behavior", RpgConst.MB_COUNTER)
	_save(pc_ts, "res://data/tilesets/unova_pokecenter.tres")
	outside_ts = load("res://data/tilesets/unova_outside.tres")
	pc_ts = load("res://data/tilesets/unova_pokecenter.tres")
	perm_ts = load("res://data/tilesets/permissions.tres")
	perm_source = perm_ts.get_source_id(0)
	var town: Node = (load("res://scenes/maps/map_test.tscn") as PackedScene).instantiate()
	_make_pokecenter(town)
	_make_route(town)
	_edit_town(town)
	print("TOWN_BUILDER OK")
	quit()


func _save(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("No se pudo guardar %s (%d)" % [path, err])


## Un TileSet con un tile por cada casilla no vacía de la imagen y el custom data «behavior».
func _make_tileset(png: String, size: int) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(size, size)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "behavior")
	ts.set_custom_data_layer_type(0, TYPE_INT)
	var tex: Texture2D = load(png)
	var img := tex.get_image()
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(size, size)
	ts.add_source(src, 0)
	for ty in img.get_height() / size:
		for tx in img.get_width() / size:
			if not img.get_region(Rect2i(tx * size, ty * size, size, size)).is_invisible():
				src.create_tile(Vector2i(tx, ty))
	return ts


func _layer(name: String, ts: TileSet) -> TileMapLayer:
	var l := TileMapLayer.new()
	l.name = name
	l.tile_set = ts
	return l


func _own(n: Node, root: Node) -> void:
	n.owner = root
	for c in n.get_children():
		_own(c, root)


## Un RpgMap nuevo con las capas y el jugador del pueblo (copiado, con sus gráficos).
func _new_map(name: String, town: Node, graphics_ts: TileSet, layers: Array) -> Node2D:
	var root := Node2D.new()
	root.name = name
	root.set_script(town.get_script())
	for ln in layers:
		root.add_child(_layer(ln, graphics_ts))
	var perm := _layer("Permissions", perm_ts)
	perm.modulate = Color(1, 1, 1, 0.5)
	root.add_child(perm)
	var objects := Node2D.new()
	objects.name = "Objects"
	root.add_child(objects)
	var player: Node = town.find_child("Player", true, false).duplicate()
	objects.add_child(player)
	var warps := Node2D.new()
	warps.name = "Warps"
	root.add_child(warps)
	return root


func _perm(perm: TileMapLayer, x: int, y: int, blocked: bool) -> void:
	perm.set_cell(Vector2i(x, y), perm_source, Vector2i(1 if blocked else 0, ELEVATION))


func _warp(parent: Node, id: StringName, kind: int, tile: Vector2i, target: String, target_warp: StringName,
		enter_dir: int, exit_dir: int) -> RpgWarp:
	var w := RpgWarp.new()
	w.name = "Warp_" + String(id)
	w.id = id
	w.kind = kind
	w.set_tile(tile)
	w.target_map = target
	w.target_warp = target_warp
	w.enter_direction = enter_dir
	w.exit_direction = exit_dir
	w.sound_open = load("res://audio/sfx/field/door_open.ogg")
	w.sound_close = load("res://audio/sfx/field/door_close.ogg")
	parent.add_child(w)
	return w


# --- Centro Pokémon (pokecenter.png, tiles de 16) -------------------------------------------------

func _make_pokecenter(town: Node) -> void:
	var size := Vector2i(11, 10)
	var root := _new_map("PokemonCenter", town, pc_ts, ["Bottom", "Middle", "Top"])
	root.set("map_size", size)
	root.set("map_name", "Centro Pokémon")
	# En los interiores no sale el cartel (como en B2W2): al volver al pueblo tampoco se repite.
	root.set("show_map_name", false)
	root.set("name_icon", load("res://graphics/ui/place_name/icon_city.png"))
	root.set("music", load("res://data/music/pokemon_center.tres"))
	root.set("environment", "indoor")
	root.set("post_fx", false)
	root.set("party_followers", true)
	var bottom: TileMapLayer = root.get_node("Bottom")
	var middle: TileMapLayer = root.get_node("Middle")
	var perm: TileMapLayer = root.get_node("Permissions")
	# Fondo negro alrededor de la sala
	var void_bg := ColorRect.new()
	void_bg.name = "Void"
	void_bg.color = Color.BLACK
	void_bg.position = Vector2(-400, -400)
	void_bg.size = Vector2(size * TILE) + Vector2(800, 800)
	void_bg.z_index = -1
	root.add_child(void_bg)
	root.move_child(void_bg, 0)
	# Suelo (bloque de baldosas 8x4) y pared del fondo (filas 4-5 del tileset, sin huecos)
	for y in size.y:
		for x in size.x:
			if y < 2:
				bottom.set_cell(Vector2i(x, y), 0, Vector2i(2 + x % 2, 4 + y))
			else:
				bottom.set_cell(Vector2i(x, y), 0, Vector2i(x % 8, 8 + (y - 2) % 4))
			_perm(perm, x, y, y < 2)
	# Muebles: [columna y fila en el tileset, ancho, alto, casilla en la sala]
	var props := [
		[Vector2i(0, 24), 5, 3, Vector2i(3, 2)],     # mostrador
		[Vector2i(5, 24), 2, 2, Vector2i(8, 2)],     # máquina de curación
		[Vector2i(6, 31), 2, 3, Vector2i(9, 5)],     # PCs
		[Vector2i(2, 29), 3, 2, Vector2i(0, 6)],     # sofá
		[Vector2i(6, 34), 1, 2, Vector2i(0, 2)],     # planta
		[Vector2i(7, 34), 1, 2, Vector2i(10, 2)],    # planta
	]
	for p in props:
		for dy in p[2]:
			for dx in p[1]:
				var at: Vector2i = p[0] + Vector2i(dx, dy)
				var cell: Vector2i = p[3] + Vector2i(dx, dy)
				middle.set_cell(cell, 0, at)
				_perm(perm, cell.x, cell.y, true)
	# Felpudo de salida (2 casillas) con sus warps: abajo, a la puerta del pueblo.
	for i in 2:
		middle.set_cell(Vector2i(5 + i, 9), 0, Vector2i(1 + i, 21))
		_warp(root.get_node("Warps"), &"exit" if i == 0 else &"exit_2", RpgWarp.Kind.ARROW, Vector2i(5 + i, 9),
			"res://scenes/maps/map_test.tscn", &"pokecenter_door", RpgConst.DIR_SOUTH, RpgConst.DIR_NORTH)
	var player: Node2D = root.get_node("Objects/Player")
	player.position = Vector2(5, 8) * TILE
	_pokecenter_events(root)
	_own_all(root)
	_save_scene(root, "res://scenes/maps/pokecenter.tscn")


## La enfermera tras el mostrador (se le habla desde la casilla (5, 5)), el PC, dos personas y la
## máquina de curación con los huecos de las Balls (scripts en res://scripts/maps/pokecenter.pks).
func _pokecenter_events(root: Node) -> void:
	root.set("script_file", "res://scripts/maps/pokecenter.pks")
	var objects := root.get_node("Objects")
	var nurse := _object(objects, "Enfermera", Vector2i(5, 3), "res://data/characters/bw2/nurse.tres", RpgConst.MOVEMENT_TYPE_FACE_DOWN, 1)
	nurse.set("script_label", "PokemonCenter_EventScript_Enfermera")
	for i in 2:
		var pc := _object(objects, "PC" if i == 0 else "PC_2", Vector2i(9 + i, 7), "", RpgConst.MOVEMENT_TYPE_INVISIBLE, 2 + i)
		pc.set("script_label", "PokemonCenter_EventScript_PC")
	_object(objects, "Caballero", Vector2i(8, 6), "res://data/characters/bw2/scientist_m.tres", RpgConst.MOVEMENT_TYPE_FACE_RIGHT, 4).set("message",
		"Estoy mirando las cajas del PC y\nrepasando mi viaje.\n\nYa sabes: dónde conocí a este Pokémon\no dónde capturé a aquel otro...\n\nLe doy vueltas a esas cosas.\n\nIgual cambio de equipo y vuelvo\na alguno de esos sitios.")
	_object(objects, "Chica", Vector2i(3, 8), "res://data/characters/bw2/lass.tres", RpgConst.MOVEMENT_TYPE_LOOK_AROUND, 5).set("message",
		"¡Hala! ¡Una Pokédex!\nOye, ¿cuántos Pokémon llevas vistos?")
	# Los seis huecos verdes de la máquina (casillas (8, 2)-(9, 3)): 2 columnas por 3 filas.
	var machine := Node2D.new()
	machine.name = "MaquinaCuracion"
	machine.position = Vector2(8, 2) * TILE
	root.add_child(machine)
	root.move_child(machine, root.get_node("Warps").get_index())
	for i in 6:
		var m := Marker2D.new()
		m.name = "Ball%d" % (i + 1)
		m.position = Vector2(13 + 5 * (i % 2), 12 + 4 * (i / 2))
		machine.add_child(m)


func _object(parent: Node, name: String, tile: Vector2i, graphics: String, movement: int, local_id: int) -> Node2D:
	var o := Node2D.new()
	o.set_script(load("res://addons/nova_rpg/object_event.gd"))
	o.name = name
	o.position = Vector2(tile * TILE)
	if not graphics.is_empty():
		o.set("graphics", load(graphics))
	o.set("movement_type", movement)
	o.set("local_id", local_id)
	parent.add_child(o)
	return o


# --- Ruta 1 (outside.png, tiles de 8) --------------------------------------------------------------

func _make_route(town: Node) -> void:
	var root := _new_map("Route1", town, outside_ts, ["Bottom", "Middle", "Top"])
	root.set("map_size", ROUTE_SIZE)
	root.set("map_name", "Ruta 1")
	root.set("name_icon", load("res://graphics/ui/place_name/icon_route_1.png"))
	root.set("music", load("res://data/music/route_1.tres"))
	root.set("weather", RpgWeather.Kind.SUNNY)
	root.set("encounter_table", load("res://data/encounters/route_1.tres"))
	root.set("environment", "ground")
	var conn := RpgMapConnection.make(RpgMapConnection.Direction.SOUTH, "res://scenes/maps/map_test.tscn", -ROUTE_OFFSET)
	root.set("connections", [conn] as Array[RpgMapConnection])
	var bottom: TileMapLayer = root.get_node("Bottom")
	var middle: TileMapLayer = root.get_node("Middle")
	var top: TileMapLayer = root.get_node("Top")
	var perm: TileMapLayer = root.get_node("Permissions")
	var w8 := ROUTE_SIZE.x * 2
	var h8 := ROUTE_SIZE.y * 2
	# Hierba (fila 0, columnas 1-5 del tileset, alternando)
	for y in h8:
		for x in w8:
			bottom.set_cell(Vector2i(x, y), 0, Vector2i(1 + (x * 3 + y * 5) % 5, 0))
	for y in ROUTE_SIZE.y:
		for x in ROUTE_SIZE.x:
			_perm(perm, x, y, false)
	# Camino de tierra (bloque 4x4 con borde de hierba: filas 12-15, columnas 0-3)
	_path(middle, Rect2i(16, 14, 8, h8 - 14))         # casillas x 8-11, desde y 7 hasta abajo
	_path(middle, Rect2i(8, 6, 24, 10))               # explanada de arriba (x 4-15, y 3-7)
	# Árboles en los bordes (sello 3x6 de tiles de 8: filas 70-75, columnas 0-2), sin pisarse
	var tree := Rect2i(0, 70, 3, 6)
	for ty in range(-2, h8, 4):
		for tx in [0, 3]:
			_stamp_tree(middle, top, tree, Vector2i(tx, ty))
			_stamp_tree(middle, top, tree, Vector2i(w8 - 6 + tx, ty))
	for tx in range(6, w8 - 6, 3):
		_stamp_tree(middle, top, tree, Vector2i(tx, -2))
	# Colisión: los bordes de árboles (3 casillas a cada lado y 2 arriba)
	for y in ROUTE_SIZE.y:
		for x in ROUTE_SIZE.x:
			if x < 3 or x >= ROUTE_SIZE.x - 3 or y < 2:
				_perm(perm, x, y, true)
	# Hierba (capa de tiles de 16 con la hierba alta de pokeemerald: Outside.png no trae): hierba alta
	# a la izquierda del camino y hierba oscura (MB_LONG_GRASS: dobles) a la derecha.
	var grass := _layer("Grass", _emerald_with_dark_grass())
	root.add_child(grass)
	root.move_child(grass, bottom.get_index() + 1)
	root.set("layer_priorities", PackedInt32Array([3, 3, 2, 1]))
	for y in range(9, 15):
		for x in range(4, 8):
			grass.set_cell(Vector2i(x, y), 0, TALL_GRASS)
	for y in range(18, 24):
		for x in range(12, 16):
			grass.set_cell(Vector2i(x, y), 0, TALL_GRASS, DARK_GRASS_ALT)
	# Cartel
	var sign: Node = town.find_child("Cartel_30_18", true, false).duplicate()
	sign.name = "Cartel_Ruta1"
	sign.position = Vector2(13, 26) * TILE
	sign.set("message", "RUTA 1\nAl sur: Pueblo de Prueba")
	root.get_node("Objects").add_child(sign)
	var player: Node2D = root.get_node("Objects/Player")
	player.position = Vector2(9, 27) * TILE
	_own_all(root)
	_save_scene(root, "res://scenes/maps/route_1.tscn")


## El tileset de pokeemerald con la hierba oscura: el tile de hierba alta más oscuro y con
## MB_LONG_GRASS (se guarda en data/tilesets/emerald.tres).
func _emerald_with_dark_grass() -> TileSet:
	var ts: TileSet = load("res://data/tilesets/emerald.tres")
	var src := ts.get_source(0) as TileSetAtlasSource
	if not src.has_alternative_tile(TALL_GRASS, DARK_GRASS_ALT):
		src.create_alternative_tile(TALL_GRASS, DARK_GRASS_ALT)
	var d := src.get_tile_data(TALL_GRASS, DARK_GRASS_ALT)
	d.modulate = Color(0.62, 0.78, 0.62)
	d.set_custom_data("behavior", RpgConst.MB_LONG_GRASS)
	_save(ts, "res://data/tilesets/emerald.tres")
	return ts


## Un rectángulo de camino (en tiles de 8): el borde con hierba del bloque de 4x4 (filas 12-15,
## columnas 0-3) y por dentro la tierra lisa (filas 12-13, columnas 4-7).
func _path(layer: TileMapLayer, r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var edge_x := 0 if x == r.position.x else (3 if x == r.end.x - 1 else -1)
			var edge_y := 0 if y == r.position.y else (3 if y == r.end.y - 1 else -1)
			if edge_x < 0 and edge_y < 0:
				layer.set_cell(Vector2i(x, y), 0, Vector2i(4 + (x - r.position.x) % 4, 12 + (y - r.position.y) % 2))
			else:
				var cx := edge_x if edge_x >= 0 else 1 + (x - r.position.x) % 2
				var cy := edge_y if edge_y >= 0 else 1 + (y - r.position.y) % 2
				layer.set_cell(Vector2i(x, y), 0, Vector2i(cx, 12 + cy))


## Un árbol: la copa (filas de arriba) en la capa Top y el tronco en Middle.
func _stamp_tree(middle: TileMapLayer, top: TileMapLayer, src: Rect2i, at: Vector2i) -> void:
	for dy in src.size.y:
		for dx in src.size.x:
			var cell := at + Vector2i(dx, dy)
			var atlas := src.position + Vector2i(dx, dy)
			if outside_ts.get_source(0).has_tile(atlas):
				(top if dy < src.size.y - 2 else middle).set_cell(cell, 0, atlas)


# --- El pueblo -------------------------------------------------------------------------------------

func _edit_town(town: Node) -> void:
	# Idempotente: si ya se había retocado, se quita lo añadido antes.
	for n in ["Buildings", "Warps"]:
		var old := town.get_node_or_null(n)
		if old != null:
			town.remove_child(old)
			old.free()
	town.set("map_name", "Pueblo de Prueba")
	town.set("name_icon", load("res://graphics/ui/place_name/icon_city.png"))
	town.set("music", load("res://data/music/nuvema_town.tres"))
	town.set("weather", RpgWeather.Kind.RAIN)
	town.set("encounter_table", load("res://data/encounters/pueblo_prueba.tres"))
	var conn := RpgMapConnection.make(RpgMapConnection.Direction.NORTH, "res://scenes/maps/route_1.tscn", ROUTE_OFFSET)
	town.set("connections", [conn] as Array[RpgMapConnection])
	# El Centro Pokémon (outside.png: filas 471-477, columnas 0-7) en una capa de tiles de 8 px,
	# con la puerta en PC_DOOR: el edificio empieza 2,5 casillas más arriba y una a la izquierda.
	var buildings := _layer("Buildings", outside_ts)
	town.add_child(buildings)
	town.move_child(buildings, town.get_node("Top").get_index())
	town.set("layer_priorities", PackedInt32Array([3, 2, 2, 1]))
	var origin8 := Vector2i((PC_DOOR.x - 1) * 2, PC_DOOR.y * 2 - 5)
	for dy in 7:
		for dx in 8:
			var atlas := Vector2i(dx, 471 + dy)
			if outside_ts.get_source(0).has_tile(atlas):
				buildings.set_cell(origin8 + Vector2i(dx, dy), 0, atlas)
	var perm: TileMapLayer = town.get_node("Permissions")
	for y in range(PC_DOOR.y - 3, PC_DOOR.y + 1):
		for x in range(PC_DOOR.x - 1, PC_DOOR.x + 3):
			_perm(perm, x, y, true)
	# La puerta: warp DOOR con la animación de doors_b.png (estilo 0, de cristal)
	var warps := Node2D.new()
	warps.name = "Warps"
	town.add_child(warps)
	var door := _warp(warps, &"pokecenter_door", RpgWarp.Kind.DOOR, PC_DOOR, "res://scenes/maps/pokecenter.tscn",
		&"exit", RpgConst.DIR_NORTH, RpgConst.DIR_SOUTH)
	door.door_frames = load("res://graphics/tilesets/unova/doors_b.png")
	door.door_column = 0
	door.door_offset = Vector2i(4, 0)
	door.sound_open = load("res://audio/sfx/field/door_auto.ogg")
	door.sound_close = null
	# El cartel que quedaba dentro del edificio, delante de él.
	var sign: Node2D = town.find_child("Cartel_38_23", true, false)
	if sign == null:
		sign = town.find_child("Cartel_PokemonCenter", true, false)
	if sign != null:
		# El cartel es un ObjectEvent invisible; su dibujo es un tile de la capa Middle: se mueven los dos.
		var old_tile := Vector2i((sign.position / TILE).floor())
		var new_tile := Vector2i(PC_DOOR.x + 2, PC_DOOR.y + 1)
		var middle: TileMapLayer = town.get_node("Middle")
		if middle.get_cell_source_id(old_tile) >= 0 and old_tile != new_tile:
			middle.set_cell(new_tile, middle.get_cell_source_id(old_tile), middle.get_cell_atlas_coords(old_tile))
			middle.erase_cell(old_tile)
		sign.name = "Cartel_PokemonCenter"
		sign.position = Vector2(new_tile * TILE)
		sign.set("message", "CENTRO POKéMON\n¡Cura a tus Pokémon!")
	_own_all(town)
	_save_scene(town, "res://scenes/maps/map_test.tscn")


func _own_all(root: Node) -> void:
	for c in root.get_children():
		_own(c, root)


func _save_scene(root: Node, path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(root)
	if err != OK:
		push_error("No se pudo empaquetar %s (%d)" % [path, err])
		return
	_save(ps, path)
