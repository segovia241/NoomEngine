class_name EscenasProtegidas
extends RefCounted
## Decisión 6 (docs/EDITOR_MAPAS_DISENO.md): las herramientas pueden crear escenas nuevas, pero
## nunca reescriben una .tscn que ya exista (las escenas existentes se editan a mano en Nova).
## Lo mismo hacen tools/rpg/build_town_maps.gd, tools/rpg/build_map_test.gd y
## escribir_escena_nueva de tools/emerald/convert_emerald_tileset.py.


## false si es una .tscn que ya existe.
static func puede_escribir(ruta_abs: String) -> bool:
	return not (ruta_abs.get_extension().to_lower() == "tscn" and FileAccess.file_exists(ruta_abs))


## Escribe solo si no existe (a .tmp y renombra). ERR_ALREADY_EXISTS si existe (no toca nada).
static func escribir_nueva(ruta_abs: String, texto: String) -> Error:
	if FileAccess.file_exists(ruta_abs):
		return ERR_ALREADY_EXISTS
	var carpeta := ruta_abs.get_base_dir()
	if not DirAccess.dir_exists_absolute(carpeta):
		if DirAccess.make_dir_recursive_absolute(carpeta) != OK:
			return ERR_FILE_CANT_WRITE
	var tmp := ruta_abs + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return ERR_FILE_CANT_WRITE
	f.store_string(texto)
	f.close()
	if FileAccess.file_exists(ruta_abs):   # alguien la creó mientras tanto
		DirAccess.remove_absolute(tmp)
		return ERR_ALREADY_EXISTS
	if DirAccess.rename_absolute(tmp, ruta_abs) != OK:
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CANT_WRITE
	return OK
