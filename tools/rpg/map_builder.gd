extends SceneTree
## Se ejecuta DENTRO de un proyecto generado por Nova (lo lanza tools/rpg/build_map_test.gd)
## para crear con Godot los recursos del RPG base con rutas res:// del proyecto:
##   res://data/tilesets/emerald.tres     tileset del mapa (Outside de PokeDestiny + general de
##                                         pokeemerald por capas) con custom data "behavior"
##   res://data/tilesets/emerald_inside.tres, emerald_special.tres
##   res://data/tilesets/permissions.tres  permisos (colisión x elevación, imagen de Porymap)
##   res://data/characters/*.tres          RpgObjectGraphics (Brendan y personajes de PokeDestiny)
##   res://scenes/maps/map_test.tscn       la escena base (MapTest de PokeDestiny ampliado)
## Entorno: POKEDESTINY_MAP (map_test.tscn original), BEHAVIORS_DIR (tools/rpg/data).

const TILE := 16
const OUTSIDE := 0
const GENERAL_BOTTOM := 1
const GENERAL_TOP := 2

## Casillas de la capa de objetos de MapTest que se pueden pisar (flores y alfombra de la puerta).
const PASSABLE_MIDDLE := [Vector2i(3, 0), Vector2i(7, 0)]
## Estanque de PokeDestiny (bloque 3x3 de Outside): esquinas, bordes y centro.
const POND := {"tl": Vector2i(0, 51), "t": Vector2i(1, 51), "tr": Vector2i(2, 51), "l": Vector2i(0, 52),
	"c": Vector2i(1, 52), "r": Vector2i(2, 52), "bl": Vector2i(0, 53), "b": Vector2i(1, 53), "br": Vector2i(2, 53)}
const TALL_GRASS := Vector2i(1, 1)
## Salientes del tileset general de pokeemerald (MB_JUMP_SOUTH)
const LEDGE_SOUTH := [Vector2i(5, 27), Vector2i(6, 27)]
const SIGN_TILE := Vector2i(3, 152)

var behaviors := {}


func _initialize() -> void:
	var dir := OS.get_environment("BEHAVIORS_DIR")
	for n in ["outside", "inside", "special", "emerald_general"]:
		behaviors[n] = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("behaviors_%s.json" % n)))["tiles"]
	_apply_overrides()
	DirAccess.make_dir_recursive_absolute("res://data/tilesets")
	DirAccess.make_dir_recursive_absolute("res://data/characters")
	DirAccess.make_dir_recursive_absolute("res://scenes/maps")
	var ts := _make_tileset({OUTSIDE: ["res://graphics/tilesets/emerald/Outside.png", "outside"],
		GENERAL_BOTTOM: ["res://graphics/tilesets/emerald_general/bottom.png", "emerald_general"],
		GENERAL_TOP: ["res://graphics/tilesets/emerald_general/top.png", ""]})
	_save(ts, "res://data/tilesets/emerald.tres")
	_save(_make_tileset({0: ["res://graphics/tilesets/emerald/Inside.png", "inside"]}), "res://data/tilesets/emerald_inside.tres")
	_save(_make_tileset({0: ["res://graphics/tilesets/emerald/Special.png", "special"]}), "res://data/tilesets/emerald_special.tres")
	var perm := _make_permissions_tileset()
	_save(perm, "res://data/tilesets/permissions.tres")
	_make_characters()
	_make_scene(load("res://data/tilesets/emerald.tres"), load("res://data/tilesets/permissions.tres"))
	print("MAP_BUILDER OK")
	quit()


func _save(res: Resource, path: String) -> void:
	var err := ResourceSaver.save(res, path)
	if err != OK:
		push_error("No se pudo guardar %s (%d)" % [path, err])


## Correcciones a mano: el bloque de estanque de PokeDestiny es agua de estanque entera.
func _apply_overrides() -> void:
	for k in POND:
		var c: Vector2i = POND[k]
		behaviors["outside"]["%d,%d" % [c.x, c.y]] = RpgConst.MB_POND_WATER


func _make_tileset(sources: Dictionary) -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	ts.add_custom_data_layer()
	ts.set_custom_data_layer_name(0, "behavior")
	ts.set_custom_data_layer_type(0, TYPE_INT)
	for id in sources:
		var tex: Texture2D = load(sources[id][0])
		var img := tex.get_image()
		var src := TileSetAtlasSource.new()
		src.texture = tex
		src.texture_region_size = Vector2i(TILE, TILE)
		ts.add_source(src, id)
		var beh: Dictionary = behaviors.get(sources[id][1], {})
		for y in img.get_height() / TILE:
			for x in img.get_width() / TILE:
				if img.get_region(Rect2i(x * TILE, y * TILE, TILE, TILE)).is_invisible():
					continue
				var c := Vector2i(x, y)
				src.create_tile(c)
				var b: int = int(beh.get("%d,%d" % [x, y], 0))
				if b != 0:
					src.get_tile_data(c, 0).set_custom_data("behavior", b)
	return ts


## Columna 0 = pasable, 1 = bloqueado; fila = elevación (0..15), como collisions.png de Porymap.
func _make_permissions_tileset() -> TileSet:
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://graphics/tilesets/permissions.png")
	src.texture_region_size = Vector2i(TILE, TILE)
	ts.add_source(src, 0)
	for y in 16:
		for x in 2:
			src.create_tile(Vector2i(x, y))
	return ts


func _graphics(path: String, sheet: String, frame: Vector2i, table: int, frame_map: Array = [], shadow: int = 1) -> RpgObjectGraphics:
	var g := RpgObjectGraphics.new()
	g.texture = load(sheet)
	g.frame_size = frame
	g.anim_table = table
	g.frame_map = PackedInt32Array(frame_map)
	g.shadow_size = shadow
	_save(g, path)
	return load(path)


func _make_characters() -> void:
	var A := RpgObjectGraphics.AnimTable
	var base := "res://graphics/characters/brendan/"
	# Jugador a pie: la hoja 3×4 de PokeDestiny (las bicis, el surf y la pose son de Brendan)
	var player := RpgObjectGraphics.from_sheet_3x4(load("res://graphics/characters/pokedestiny/test_player_ow.png"), true)
	_save(player, "res://data/characters/player_normal.tres")
	_graphics("res://data/characters/brendan_mach_bike.tres", base + "mach_bike.png", Vector2i(32, 32), A.STANDARD)
	_graphics("res://data/characters/brendan_acro_bike.tres", base + "acro_bike.png", Vector2i(32, 32), A.ACRO_BIKE)
	_graphics("res://data/characters/brendan_surfing.tres", base + "surfing.png", Vector2i(32, 32), A.SURFING,
		[0, 2, 4, 0, 0, 2, 2, 4, 4, 1, 3, 5])
	_graphics("res://data/characters/brendan_field_move.tres", base + "field_move.png", Vector2i(32, 32), A.FIELD_MOVE)
	for n in ["test_player_ow", "test_player_ow_b"]:
		var g := RpgObjectGraphics.from_sheet_3x4(load("res://graphics/characters/pokedestiny/%s.png" % n))
		g.shadow_size = RpgObjectGraphics.ShadowSize.M
		_save(g, "res://data/characters/pokedestiny_%s.tres" % n.trim_prefix("test_"))


# ---------------------------------------------------------------------------
# Escena
# ---------------------------------------------------------------------------

func _layer_data(txt: String, name: String) -> PackedByteArray:
	var re := RegEx.create_from_string('\\[node name="%s" type="TileMapLayer"[^\\]]*\\]\\ntile_map_data = PackedByteArray\\("([^"]*)"\\)' % name)
	var m := re.search(txt)
	return Marshalls.base64_to_raw(m.get_string(1)) if m != null else PackedByteArray()


func _make_scene(ts: TileSet, perm_ts: TileSet) -> void:
	var src_txt := FileAccess.get_file_as_string(OS.get_environment("POKEDESTINY_MAP"))
	var root := RpgMap.new()
	root.name = "MapTest"
	root.set_script(load("res://scripts/maps/map_test.gd"))
	var names := ["Bottom", "Middle", "Top"]
	var originals := ["TileMapLayer", "TileMapLayer2", "TileMapLayer3"]
	var layers: Array[TileMapLayer] = []
	for i in 3:
		var l := TileMapLayer.new()
		l.name = names[i]
		l.tile_set = ts
		l.tile_map_data = _layer_data(src_txt, originals[i])
		root.add_child(l)
		l.owner = root
		layers.append(l)
	var bottom := layers[0]
	var middle := layers[1]
	var top := layers[2]

	# --- El mapa empieza en (0, 0): se desplazan las capas para que no haya coordenadas negativas
	var rect := bottom.get_used_rect()
	for l in layers:
		rect = rect.merge(l.get_used_rect())
	var offset := -rect.position
	for l in layers:
		var cells := {}
		for c in l.get_used_cells():
			cells[c] = [l.get_cell_source_id(c), l.get_cell_atlas_coords(c), l.get_cell_alternative_tile(c)]
		l.clear()
		for c in cells:
			l.set_cell(c + offset, cells[c][0], cells[c][1], cells[c][2])
	var size := rect.size

	var perm := TileMapLayer.new()
	perm.name = RpgMap.PERMISSIONS_LAYER
	perm.tile_set = perm_ts
	perm.modulate = Color(1, 1, 1, 0.5)
	root.add_child(perm)
	perm.owner = root

	# --- Permisos del pueblo: hierba pasable a elevación 3; objetos de la capa media bloqueados
	for y in size.y:
		for x in size.x:
			var c := Vector2i(x, y)
			var blocked := middle.get_cell_source_id(c) != -1 and not PASSABLE_MIDDLE.has(middle.get_cell_atlas_coords(c))
			perm.set_cell(c, 0, Vector2i(1 if blocked else 0, RpgConst.ELEVATION_DEFAULT))

	# --- Zona de pruebas al este del bosque (antes solo hierba; x >= 55 en el mapa nuevo)
	_build_test_area(bottom, middle, perm, offset)

	root.map_size = size
	# Bordes del mapa: los árboles del contorno ya bloquean; la hierba de fuera también es mapa.

	# --- Objetos
	var objects := Node2D.new()
	objects.name = "Objects"
	objects.y_sort_enabled = false
	root.add_child(objects)
	objects.owner = root
	var brendan := "res://data/characters/brendan_"
	var player := PlayerAvatar.new()
	player.name = "Player"
	player.graphics = load("res://data/characters/player_normal.tres")
	player.graphics_mach_bike = load(brendan + "mach_bike.tres")
	player.graphics_acro_bike = load(brendan + "acro_bike.tres")
	player.graphics_surfing = load(brendan + "surfing.tres")
	player.graphics_field_move = load(brendan + "field_move.tres")
	player.position = Vector2(Vector2i(10, 3) + offset) * TILE
	_add(objects, player, root)

	var npc_a: RpgObjectGraphics = load("res://data/characters/pokedestiny_player_ow.tres")
	var npc_b: RpgObjectGraphics = load("res://data/characters/pokedestiny_player_ow_b.tres")
	# El NPC de MapTest (iba y volvía 3 casillas a la izquierda)
	_npc(objects, root, "Paseante", npc_b, Vector2i(5, 3) + offset, RpgConst.MOVEMENT_TYPE_WALK_LEFT_AND_RIGHT, 2, 0,
		"¡Hola! Esto es el RPG base de Nova.\n\nEl movimiento y las colisiones son los de Pokémon Esmeralda: prueba a girar sin moverte, correr con B o chocar con una pared.")
	_npc(objects, root, "Vecino", npc_a, Vector2i(9, 9) + offset, RpgConst.MOVEMENT_TYPE_LOOK_AROUND, 0, 0,
		"Al este, pasando el bosque por arriba, hay un estanque para hacer Surf y unos salientes.")
	# Carteles (en Esmeralda son eventos de fondo; aquí, objetos invisibles con texto)
	for c in middle.get_used_cells():
		if middle.get_cell_atlas_coords(c) == SIGN_TILE:
			var sign := ObjectEvent.new()
			sign.name = "Cartel_%d_%d" % [c.x, c.y]
			sign.movement_type = RpgConst.MOVEMENT_TYPE_INVISIBLE
			sign.position = Vector2(c * TILE)
			sign.message = "PUEBLO DE PRUEBA\nUn lugar para probar el RPG base de Nova."
			_add(objects, sign, root)

	var area := Vector2i(55, 0)
	_npc(objects, root, "Excursionista", npc_a, area + Vector2i(4, 14), RpgConst.MOVEMENT_TYPE_WANDER_AROUND, 3, 3,
		"Deambulo sin salir de mi zona (MOVEMENT_TYPE_WANDER_AROUND, rango 3).")
	_npc(objects, root, "Vigía", npc_b, area + Vector2i(20, 8), RpgConst.MOVEMENT_TYPE_ROTATE_CLOCKWISE, 0, 0,
		"Giro en el sentido de las agujas del reloj cada 48 fotogramas.")
	_npc(objects, root, "Corredora", npc_b, area + Vector2i(2, 20), RpgConst.MOVEMENT_TYPE_WALK_SEQUENCE_UP_RIGHT_LEFT_DOWN, 2, 2,
		"Recorro siempre la misma ruta: arriba, derecha, izquierda y abajo.")
	_npc(objects, root, "Imitador", npc_a, area + Vector2i(12, 20), RpgConst.MOVEMENT_TYPE_COPY_PLAYER_OPPOSITE, 2, 2,
		"Me muevo al revés que tú. ¡Intenta pillarme!")
	_npc(objects, root, "Bicicletero", npc_a, area + Vector2i(6, 2), RpgConst.MOVEMENT_TYPE_FACE_DOWN, 0, 0, "")

	var scene := PackedScene.new()
	var err := scene.pack(root)
	if err != OK:
		push_error("pack %d" % err)
	_save(scene, "res://scenes/maps/map_test.tscn")


func _add(parent: Node, n: Node, root: Node) -> void:
	parent.add_child(n)
	n.owner = root


func _npc(parent: Node, root: Node, name: String, g: RpgObjectGraphics, tile: Vector2i, type: int, rx: int, ry: int, text: String) -> void:
	var o := ObjectEvent.new()
	o.name = name
	o.graphics = g
	o.movement_type = type
	o.range_x = rx
	o.range_y = ry
	o.position = Vector2(tile * TILE)
	o.message = text
	_add(parent, o, root)


## Estanque (agua a elevación 1), salientes (bloqueados, con MB_JUMP_SOUTH) e hierba alta.
func _build_test_area(_bottom: TileMapLayer, middle: TileMapLayer, perm: TileMapLayer, _offset: Vector2i) -> void:
	var a := Vector2i(55, 0)
	# Estanque de 9x7
	var p0 := a + Vector2i(8, 4)
	var w := 9
	var h := 7
	for y in h:
		for x in w:
			var k := ("t" if y == 0 else ("b" if y == h - 1 else "")) + ("l" if x == 0 else ("r" if x == w - 1 else ""))
			if k.is_empty():
				k = "c"
			var c := p0 + Vector2i(x, y)
			middle.set_cell(c, OUTSIDE, POND[k])
			perm.set_cell(c, 0, Vector2i(0, RpgConst.ELEVATION_SURF))
	# Fila de salientes que se saltan hacia el sur
	for x in 10:
		var c := a + Vector2i(1 + x, 13)
		middle.set_cell(c, GENERAL_BOTTOM, LEDGE_SOUTH[x % 2])
		perm.set_cell(c, 0, Vector2i(1, RpgConst.ELEVATION_DEFAULT))
	# Hierba alta
	for y in 4:
		for x in 5:
			middle.set_cell(a + Vector2i(14 + x, 15 + y), OUTSIDE, TALL_GRASS)
