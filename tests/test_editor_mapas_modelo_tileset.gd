extends Node
## Editor de mapas, fase 0B: LectorTileset y CatalogoMetatiles con los TileSet reales de la
## plantilla (Unova, los de Esmeralda hechos a mano y los de pokeemerald convertidos) en un
## proyecto nuevo:
##   - lee todos los .tres de tipo TileSet del proyecto, sus fuentes, texturas, tiles, custom data
##     y animaciones, y lo compara con lo que carga Godot dentro del proyecto (load() del .tres);
##   - caché por ruta y fecha, cambio_en_disco, errores (archivo que no existe, no es un TileSet);
##   - CatalogoMetatiles frente al tileset.json del convertidor: celdas de abajo y arriba,
##     layer_type, behavior, colisión y elevación sugeridas, etiquetas, reparto NORMAL / COVERED /
##     SPLIT en Bottom / Middle / Top, y de las celdas al id.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_modelo_tileset.tscn

var failures := 0
var _base := ""

## Firma de un TileSet vivo (la usan el test y la sonda dentro del proyecto, con el mismo código).
const FIRMA := """extends RefCounted
static func firma(ts: TileSet) -> String:
	var out: Array = [ts.tile_size]
	var capas: Array = []
	for k in ts.get_custom_data_layers_count():
		capas.append([ts.get_custom_data_layer_name(k), ts.get_custom_data_layer_type(k)])
	out.append(capas)
	var ids: Array = []
	for i in ts.get_source_count():
		ids.append(ts.get_source_id(i))
	ids.sort()
	for id in ids:
		var src: TileSetAtlasSource = ts.get_source(id)
		var fuente: Array = [id, src.texture.get_size() if src.texture else Vector2.ZERO,
			src.texture_region_size, src.margins, src.separation]
		var tiles: Array = []
		for t in src.get_tiles_count():
			var c := src.get_tile_id(t)
			var tile: Array = [c, src.get_tile_size_in_atlas(c), src.get_tile_texture_region(c, 0),
				src.get_tile_animation_columns(c), src.get_tile_animation_separation(c)]
			var fot: Array = []
			for f in src.get_tile_animation_frames_count(c):
				fot.append(snappedf(src.get_tile_animation_frame_duration(c, f), 0.0001))
			tile.append(fot)
			for a in src.get_alternative_tiles_count(c):
				var alt := src.get_alternative_tile_id(c, a)
				var td := src.get_tile_data(c, alt)
				var cd: Array = []
				for k in ts.get_custom_data_layers_count():
					cd.append(td.get_custom_data_by_layer_id(k))
				tile.append([alt, td.modulate, td.flip_h, td.flip_v, td.transpose, td.z_index, cd])
			tiles.append(tile)
		fuente.append(tiles)
		out.append(fuente)
	return var_to_str(out)
"""

const SONDA := """extends Node
func _ready() -> void:
	var firma: GDScript = load("res://firma_tileset.gd")
	var res := {}
	for ruta in %s:
		var ts: TileSet = load(ruta)
		res[ruta] = firma.firma(ts) if ts != null else "NULL"
	var f := FileAccess.open("res://firmas_godot.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res))
	f.close()
	print("SONDA OK")
	get_tree().quit(0)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_modelo_tileset_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	var creado := manager.create_project(_base, "Tilesets")
	check(creado == OK, "proyecto creado")
	if creado != OK:
		_terminar()
		return
	var proj := manager.project_path
	var proyecto := ProyectoMapas.abrir(proj)
	LectorTileset.vaciar_cache()

	var rutas := _tilesets_del_proyecto(proj, proj)
	rutas.sort()
	print("TileSet del proyecto: %d %s" % [rutas.size(), rutas])
	for r in ["res://data/tilesets/pokeemerald_general_petalburg.tres",
			"res://data/tilesets/pokeemerald_building_pokemon_center.tres",
			"res://data/tilesets/pokeemerald_building_shop.tres",
			"res://data/tilesets/unova_outside.tres", "res://data/tilesets/unova_pokecenter.tres",
			"res://data/tilesets/emerald.tres", "res://data/tilesets/permissions.tres"]:
		check(r in rutas, "la plantilla trae " + r)

	var firma_gd := GDScript.new()
	firma_gd.source_code = FIRMA
	firma_gd.reload()
	var firmas_lector := {}
	for r in rutas:
		var lt := LectorTileset.leer(r, proyecto)
		firmas_lector[r] = firma_gd.firma(lt.tile_set)
		_comprobar_lectura(lt, proj.path_join(r.trim_prefix("res://")))

	_comprobar_cache_y_errores(proyecto, proj)
	for n in ["general_petalburg", "building_pokemon_center", "building_shop"]:
		_comprobar_catalogo(proyecto, n)
	_comprobar_concretos(proyecto)
	_comparar_con_godot(proj, rutas, firmas_lector)
	_terminar()


## Todo lo de un tileset contra su texto, sin Godot.
func _comprobar_lectura(lt: LectorTileset, ruta_abs: String) -> void:
	var r := lt.ruta_res
	check(lt.error.is_empty(), "%s: sin error (%s)" % [r, lt.error])
	var texto := FileAccess.get_file_as_string(ruta_abs)
	var n_fuentes := RegEx.create_from_string("(?m)^sources/\\d+ = ").search_all(texto).size()
	check(lt.fuentes().size() == n_fuentes and n_fuentes > 0, "%s: %d fuentes" % [r, n_fuentes])
	var bien := true
	var tiles_texto := 0
	var tiles_lector := 0
	for bloque in texto.split("[sub_resource").slice(1):
		tiles_texto += RegEx.create_from_string("(?m)^\\d+:\\d+/0 = ").search_all(bloque).size()
	for f in lt.fuentes():
		var tex := lt.textura(f)
		bien = bien and tex != null and not lt.nombre_fuente(f).is_empty()
		var lista := lt.tiles(f)
		tiles_lector += lista.size()
		for c in lista:
			var reg := lt.region(f, c)
			bien = bien and reg.size == lt.tile_set.get_source(f).texture_region_size \
				and Rect2i(Vector2i.ZERO, Vector2i(tex.get_size())).encloses(reg)
	check(bien, "%s: texturas, nombres y regiones dentro de la textura" % r)
	check(tiles_lector == tiles_texto, "%s: %d tiles (texto: %d)" % [r, tiles_lector, tiles_texto])
	var capas := PackedStringArray()
	for m in RegEx.create_from_string('(?m)^custom_data_layer_\\d+/name = "([^"]*)"').search_all(texto):
		capas.append(m.get_string(1))
	check(lt.capas_custom_data() == capas, "%s: capas de custom data %s" % [r, capas])
	var meta := "layer_type" in capas
	check(lt.es_de_metatiles() == meta and (lt.catalogo() != null) == meta,
		"%s: es_de_metatiles = %s" % [r, meta])


func _comprobar_cache_y_errores(proyecto: ProyectoMapas, proj: String) -> void:
	var r := "res://data/tilesets/unova_pokecenter.tres"
	var a := LectorTileset.leer(r, proyecto)
	check(LectorTileset.leer(r, proyecto) == a, "caché: dos lecturas sin cambios dan el mismo objeto")
	check(proyecto.tileset(r) == a, "ProyectoMapas.tileset usa la misma caché")
	check(not a.cambio_en_disco(), "cambio_en_disco = false sin tocar nada")
	# Copia que se cambia en disco
	var copia := "res://data/tilesets/copia_prueba.tres"
	var abs_copia := proj.path_join(copia.trim_prefix("res://"))
	var texto := FileAccess.get_file_as_string(proj.path_join(r.trim_prefix("res://")))
	_escribir(abs_copia, texto)
	var c1 := LectorTileset.leer(copia, proyecto)
	check(c1.error.is_empty(), "copia leída")
	OS.delay_msec(1100)
	_escribir(abs_copia, texto.replace('custom_data_layer_0/name = "behavior"', 'custom_data_layer_0/name = "otra"'))
	check(c1.cambio_en_disco(), "cambio_en_disco = true tras reescribir")
	var c2 := LectorTileset.leer(copia, proyecto)
	check(c2 != c1 and c2.capas_custom_data() == PackedStringArray(["otra"]), "tras el cambio se vuelve a leer")
	LectorTileset.vaciar_cache()
	check(LectorTileset.leer(r, proyecto) != a, "vaciar_cache: objeto nuevo")
	# Errores
	var no := LectorTileset.leer("res://data/tilesets/no_existe.tres", proyecto)
	check(no != null and not no.error.is_empty() and no.tile_set != null and no.fuentes().is_empty(),
		"un tileset que no existe da error (%s)" % no.error)
	OS.delay_msec(1100)
	_escribir(abs_copia, '[gd_resource type="Resource" format=3]\n\n[resource]\n')
	var malo := LectorTileset.leer(copia, proyecto)
	check(not malo.error.is_empty() and malo.catalogo() == null, "un .tres que no es TileSet da error (%s)" % malo.error)
	var sin_tex := texto.replace("res://graphics/", "res://graphics/no_esta/")
	OS.delay_msec(1100)
	_escribir(abs_copia, sin_tex)
	var falta := LectorTileset.leer(copia, proyecto)
	check(not falta.error.is_empty() and falta.fuentes().is_empty(), "textura que falta: error (%s)" % falta.error)
	DirAccess.remove_absolute(abs_copia)


## El catálogo frente al tileset.json del convertidor (la verdad de tools/emerald).
func _comprobar_catalogo(proyecto: ProyectoMapas, nombre: String) -> void:
	var r := "res://data/tilesets/pokeemerald_%s.tres" % nombre
	var lt := LectorTileset.leer(r, proyecto)
	var cat := lt.catalogo()
	check(cat != null and cat.lector == lt and lt.catalogo() == cat, "%s: catálogo (el mismo cada vez)" % nombre)
	if cat == null:
		return
	check(not lt.json.is_empty() and lt.json.get("name") == nombre, "%s: tileset.json leído" % nombre)
	var meta: Dictionary = lt.json.get("metatiles", {})
	check(cat.ids().size() == meta.size() and meta.size() > 100, "%s: %d metatiles (json: %d)" % [nombre, cat.ids().size(), meta.size()])
	var fallos := PackedStringArray()
	var tipos := {}
	for k: String in meta:
		var id := k.to_int()
		var m: Dictionary = meta[k]
		var b: Array = m["bottom"]
		var abajo := Vector4i(int(b[0]), int(b[1]), int(b[2]), 0)
		var arriba := CatalogoMetatiles.VACIA
		if m["top"] != null:
			arriba = Vector4i(int(m["top"][0]), int(m["top"][1]), int(m["top"][2]), 0)
		var col: int = int(m["collision"]) if m["collision"] != null else 0
		var ele: int = int(m["elevation"]) if m["elevation"] != null else 3
		var lt_tipo: int = int(m["layer_type"])
		tipos[lt_tipo] = true
		var esperado := {"Bottom": CatalogoMetatiles.VACIA, "Middle": CatalogoMetatiles.VACIA, "Top": CatalogoMetatiles.VACIA}
		match lt_tipo:
			CatalogoMetatiles.COVERED:
				esperado["Bottom"] = abajo
				esperado["Middle"] = arriba
			CatalogoMetatiles.SPLIT:
				esperado["Bottom"] = abajo
				esperado["Top"] = arriba
			_:
				esperado["Middle"] = abajo
				esperado["Top"] = arriba
		var ok := cat.existe(id) and cat.abajo(id) == abajo and cat.arriba(id) == arriba \
			and cat.tipo_capa(id) == lt_tipo and cat.comportamiento(id) == int(m["behavior"]) \
			and cat.colision(id) == col and cat.elevacion(id) == ele \
			and cat.celdas(id) == esperado and cat.id_de(esperado) == id \
			and cat.id_de_celda(abajo) == id and (arriba == CatalogoMetatiles.VACIA or cat.id_de_celda(arriba) == id) \
			and cat.es_primario(id) == (id < 0x200)
		if not ok:
			fallos.append(k)
	check(fallos.is_empty(), "%s: abajo, arriba, layer_type, behavior, colisión, elevación, celdas e id_de de cada metatile %s"
		% [nombre, fallos.slice(0, 10)])
	check(tipos.has(CatalogoMetatiles.NORMAL) and tipos.has(CatalogoMetatiles.COVERED), "%s: hay NORMAL y COVERED" % nombre)
	# Primarios y secundarios
	var prim := 0
	var sec := 0
	for id in cat.ids():
		if cat.es_primario(id):
			prim += 1
		else:
			sec += 1
	check(prim > 0 and sec > 0, "%s: %d primarios y %d secundarios" % [nombre, prim, sec])
	# Los que no existen
	check(not cat.existe(0x3FF) and cat.abajo(0x3FF) == CatalogoMetatiles.VACIA and cat.id_de_celda(CatalogoMetatiles.VACIA) == -1
		and cat.id_de({}) == -1, "%s: metatile que no existe y celdas vacías" % nombre)
	# Las animaciones del json están en las fuentes animadas con sus fotogramas
	var anims: Dictionary = lt.json.get("anims", {})
	var mal_anim := PackedStringArray()
	for k: String in anims:
		var id := k.get_slice(":", 0).to_int()
		var capa := k.get_slice(":", 1).to_int()
		var celda := cat.abajo(id) if capa == 0 else cat.arriba(id)
		var an := lt.animacion(celda.x, Vector2i(celda.y, celda.z))
		var info: Dictionary = anims[k]
		var bien: bool = not an.is_empty() and an["fotogramas"].size() == int(info["frames"]) \
			and is_equal_approx(an["fotogramas"][0], float(info["duration"])) and an["columnas"] == 0 \
			and lt.nombre_fuente(celda.x) == ("anim_bottom" if capa == 0 else "anim_top")
		if not bien:
			mal_anim.append(k)
	check(mal_anim.is_empty(), "%s: %d animaciones con sus fotogramas %s" % [nombre, anims.size(), mal_anim.slice(0, 10)])


## Valores concretos conocidos de la plantilla.
func _comprobar_concretos(proyecto: ProyectoMapas) -> void:
	var lt := LectorTileset.leer("res://data/tilesets/pokeemerald_general_petalburg.tres", proyecto)
	var cat := lt.catalogo()
	check(lt.fuentes() == PackedInt32Array([0, 1, 2, 3]), "petalburg: fuentes 0..3")
	check([lt.nombre_fuente(0), lt.nombre_fuente(1), lt.nombre_fuente(2), lt.nombre_fuente(3)] == ["bottom", "top", "anim_bottom", "anim_top"],
		"petalburg: nombres de fuente bottom, top, anim_bottom, anim_top")
	check(lt.capas_custom_data() == PackedStringArray(["behavior", "metatile", "layer_type", "collision", "elevation"]),
		"petalburg: custom data behavior, metatile, layer_type, collision, elevation")
	# 0x061: la puerta del Centro Pokémon
	check(cat.comportamiento(0x061) == RpgConst.MB_ANIMATED_DOOR and cat.tipo_capa(0x061) == CatalogoMetatiles.COVERED,
		"0x061: MB_ANIMATED_DOOR y COVERED")
	check(cat.abajo(0x061) == Vector4i(0, 1, 12, 0) and cat.colision(0x061) == 1, "0x061: abajo en (1, 12) de bottom, colisión 1")
	check(cat.etiqueta(0x061) == "METATILE_General_Door_PokeCenter", "0x061: etiqueta de la puerta (%s)" % cat.etiqueta(0x061))
	check(cat.celdas(0x061) == {"Bottom": Vector4i(0, 1, 12, 0), "Middle": CatalogoMetatiles.VACIA, "Top": CatalogoMetatiles.VACIA},
		"0x061: celdas solo en Bottom")
	check(lt.custom_data(Vector4i(0, 1, 12, 0), "behavior") == 105 and lt.custom_data(Vector4i(0, 1, 12, 0), "no_hay") == null
		and lt.custom_data(Vector4i(7, 0, 0, 0), "behavior") == null, "custom_data: valor, capa que no hay y fuente que no hay")
	# 44: agua animada (abajo en anim_bottom, 8 fotogramas de 16 ticks; arriba en top)
	check(cat.abajo(44) == Vector4i(2, 0, 0, 0) and cat.arriba(44) == Vector4i(1, 4, 5, 0) and cat.comportamiento(44) == 21,
		"44: agua, abajo animada y arriba fija")
	var an := lt.animacion(2, Vector2i(0, 0))
	check(an.get("fotogramas", PackedFloat32Array()).size() == 8 and is_equal_approx(an["fotogramas"][0], 16.0 / 60.0)
		and an["separacion"] == Vector2i.ZERO, "animacion: 8 fotogramas de 16/60 s")
	check(lt.animacion(0, Vector2i(0, 0)).is_empty(), "animacion: {} si no está animado")
	# Secundario: 0x200 en la fila 64
	check(cat.existe(0x200) and cat.abajo(0x200) == Vector4i(0, 0, 64, 0) and not cat.es_primario(0x200),
		"0x200: secundario, en la fila 64")
	# id_de con las capas de un mapa: la celda de abajo manda aunque haya otra cosa arriba
	var celdas := cat.celdas(44)
	check(cat.id_de(celdas) == 44 and cat.id_de({"Top": cat.arriba(44)}) == 44, "id_de: por la de abajo y, si no, por la de arriba")
	# Unova: tiles de 8x8, una fuente, sin metatiles
	var unova := LectorTileset.leer("res://data/tilesets/unova_outside.tres", proyecto)
	check(unova.tam_tile == Vector2i(8, 8) and unova.fuentes().size() == 1 and unova.catalogo() == null,
		"unova_outside: 8x8, una fuente, sin catálogo")
	# emerald.tres: tres fuentes, una alternativa con modulate y custom data
	var em := LectorTileset.leer("res://data/tilesets/emerald.tres", proyecto)
	check(em.fuentes().size() == 3 and em.custom_data(Vector4i(0, 1, 1, 1), "behavior") == 3
		and em.custom_data(Vector4i(0, 1, 1, 0), "behavior") == 2, "emerald: 3 fuentes y la alternativa 1 de (1, 1)")
	var perm := LectorTileset.leer("res://data/tilesets/permissions.tres", proyecto)
	check(perm.tiles(0).size() == 32 and perm.capas_custom_data().is_empty(), "permissions: 32 tiles sin custom data")


## Godot carga cada TileSet dentro del proyecto y la firma debe ser la misma que la del lector.
func _comparar_con_godot(proj: String, rutas: PackedStringArray, firmas_lector: Dictionary) -> void:
	_escribir(proj.path_join("firma_tileset.gd"), FIRMA)
	_escribir(proj.path_join("sonda.gd"), SONDA % var_to_str(Array(rutas)))
	_escribir(proj.path_join("sonda.tscn"), '[gd_scene format=3]\n\n[ext_resource type="Script" path="res://sonda.gd" id="1"]\n\n[node name="Sonda" type="Node"]\nscript = ExtResource("1")\n')
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://sonda.tscn"], out, true)
	var log_text := "".join(out)
	check(code == 0 and "SONDA OK" in log_text, "sonda de Godot en el proyecto (código %d)" % code)
	var datos: Variant = JSON.parse_string(FileAccess.get_file_as_string(proj.path_join("firmas_godot.json")))
	if not datos is Dictionary:
		print(log_text.left(1500))
		check(false, "firmas de Godot leídas")
		return
	for r in rutas:
		var igual: bool = datos.get(r, "") == firmas_lector[r]
		check(igual, "%s: igual que el TileSet que carga Godot" % r)
		if not igual:
			print(String(datos.get(r, "")).left(400))
			print(String(firmas_lector[r]).left(400))


func _tilesets_del_proyecto(raiz: String, carpeta: String) -> PackedStringArray:
	var res := PackedStringArray()
	var d := DirAccess.open(carpeta)
	if d == null:
		return res
	for sub in d.get_directories():
		if sub in ProyectoMapas.EXCLUIDAS:
			continue
		res.append_array(_tilesets_del_proyecto(raiz, carpeta.path_join(sub)))
	for f in d.get_files():
		if f.ends_with(".tres"):
			var fa := FileAccess.open(carpeta.path_join(f), FileAccess.READ)
			if fa != null and fa.get_line().begins_with('[gd_resource type="TileSet"'):
				res.append("res://" + carpeta.path_join(f).trim_prefix(raiz).trim_prefix("/"))
	return res


func _escribir(ruta: String, texto: String) -> void:
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func _terminar() -> void:
	LectorTileset.vaciar_cache()
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


func _borrar_carpeta(ruta: String) -> void:
	if not ruta.begins_with(OS.get_temp_dir()):
		push_error("Solo se borran carpetas temporales: " + ruta)
		return
	var d := DirAccess.open(ruta)
	if d == null:
		return
	d.include_hidden = true
	for sub in d.get_directories():
		_borrar_carpeta(ruta.path_join(sub))
	for f in d.get_files():
		DirAccess.remove_absolute(ruta.path_join(f))
	DirAccess.remove_absolute(ruta)
