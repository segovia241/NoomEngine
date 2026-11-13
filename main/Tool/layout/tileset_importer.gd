extends RefCounted
class_name TilesetImporter

## Convierte un atlas PNG en un TileSet de Godot (.tres de texto) dentro del
## proyecto del usuario. Se escribe a mano porque ResourceSaver guardaría rutas
## relativas al proyecto del editor y no al proyecto abierto.


## Motivo del último fallo de import_atlas (para mostrarlo en la UI).
static var last_error: String = ""


## Nova nunca sobrescribe archivos existentes del proyecto: si el PNG o el
## .tres de destino ya existen, se aborta y hay que resolverlo desde Godot
## (renombrar, borrar o editar el recurso en el propio editor).
## Devuelve la ruta res:// del TileSet creado, o "" si falla.
static func import_atlas(source_png: String, tile_set_name: String, tile_size: Vector2i) -> String:
	last_error = ""

	if NovaProject.path_project.is_empty() or tile_size.x <= 0 or tile_size.y <= 0:
		return ""

	var tile_set_abs: String = NovaProject.get_path_tileset().path_join(tile_set_name + ".tres")

	if FileAccess.file_exists(tile_set_abs):
		last_error = "Ya existe '%s'. Nova no sobrescribe archivos; edítalo o bórralo desde Godot." % tile_set_abs.get_file()
		return ""

	var image := Image.load_from_file(source_png)

	if image == null or image.is_empty():
		push_error("No se pudo leer el atlas: " + source_png)
		return ""

	var texture_res_path: String = NovaProject.to_resource_path(source_png)

	# Si el PNG está fuera del proyecto, se copia a graphics/tilesets
	if texture_res_path.is_empty():
		DirAccess.make_dir_recursive_absolute(NovaProject.get_path_tileset_graphics())
		var dest: String = NovaProject.get_path_tileset_graphics().path_join(source_png.get_file())

		if FileAccess.file_exists(dest):
			# Mismo contenido: se reutiliza. Distinto: se aborta sin tocarlo.
			var existing := Image.load_from_file(dest)

			if existing == null or existing.get_data() != image.get_data() \
					or existing.get_size() != image.get_size():
				last_error = "Ya existe un '%s' distinto en graphics/tilesets. Nova no lo sobrescribe: renombra el PNG de origen o resuélvelo desde Godot." % dest.get_file()
				return ""
		elif image.save_png(dest) != OK:
			last_error = "No se pudo copiar el PNG al proyecto."
			return ""

		texture_res_path = NovaProject.to_resource_path(dest)

	var columns: int = image.get_width() / tile_size.x
	var rows: int = image.get_height() / tile_size.y

	if columns <= 0 or rows <= 0:
		return ""

	var text: String = '[gd_resource type="TileSet" format=3]\n\n'
	text += '[ext_resource type="Texture2D" path="%s" id="1_atlas"]\n\n' % texture_res_path
	text += '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_1"]\n'
	text += 'texture = ExtResource("1_atlas")\n'
	text += 'texture_region_size = Vector2i(%d, %d)\n' % [tile_size.x, tile_size.y]

	for y in rows:
		for x in columns:
			text += "%d:%d/0 = 0\n" % [x, y]

	text += "\n[resource]\n"
	text += "tile_size = Vector2i(%d, %d)\n" % [tile_size.x, tile_size.y]
	text += 'sources/0 = SubResource("TileSetAtlasSource_1")\n'

	DirAccess.make_dir_recursive_absolute(NovaProject.get_path_tileset())

	var file := FileAccess.open(tile_set_abs, FileAccess.WRITE)

	if file == null:
		return ""

	file.store_string(text)
	file.close()

	TileSetCache.clear()
	return NovaProject.to_resource_path(tile_set_abs)


static func tile_set_exists(tile_set_name: String) -> bool:
	return FileAccess.file_exists(
		NovaProject.get_path_tileset().path_join(tile_set_name + ".tres")
	)


## Lista las rutas res:// de los TileSets del proyecto.
static func list_tile_sets() -> Array[String]:
	var result: Array[String] = []
	var dir := DirAccess.open(NovaProject.get_path_tileset())

	if dir == null:
		return result

	var files: PackedStringArray = dir.get_files()
	files.sort()

	for file_name in files:
		if file_name.ends_with(".tres"):
			result.append(
				NovaProject.to_resource_path(
					NovaProject.get_path_tileset().path_join(file_name)
				)
			)

	return result
