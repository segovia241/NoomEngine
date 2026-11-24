class_name ProyectoDatos
extends RefCounted
## El proyecto abierto visto desde la pestaña «Datos» de Nova: rutas (res:// del proyecto ↔ disco)
## y las listas para los desplegables (clases y sprites de entrenador, músicas, objetos, .pks).
## No usa NovaProject ni el árbol: trabaja con la carpeta del proyecto (docs/NOVA_DATOS.md).

const DIR_ENTRENADORES := "res://data/trainers"
const DIR_OBJETOS := "res://data/items"
const DIR_ENCUENTROS := "res://data/encounters"
const DIR_MUSICA := "res://data/music"
const DIR_SPRITES_ENTRENADOR := "res://graphics/battle/trainers/front"
const DIR_ICONOS_OBJETO := "res://graphics/items"
const CLASES_ENTRENADOR := "res://data/trainer_classes.json"
## Carpetas que no se recorren al buscar .pks.
const EXCLUIDAS: PackedStringArray = [".godot", "addons", ".sandbox", ".git", ".import"]

var raiz_abs: String = ""
var error: String = ""


static func abrir(raiz: String) -> ProyectoDatos:
	var p := ProyectoDatos.new()
	p.raiz_abs = raiz.replace("\\", "/").simplify_path().trim_suffix("/")
	if not FileAccess.file_exists(p.raiz_abs.path_join("project.godot")):
		p.error = "No hay project.godot en %s" % p.raiz_abs
	return p


func a_abs(ruta_res: String) -> String:
	return raiz_abs.path_join(ruta_res.trim_prefix("res://"))


func a_res(ruta: String) -> String:
	var r := ruta.replace("\\", "/")
	if not r.begins_with(raiz_abs + "/"):
		return ""
	return "res://" + r.substr(raiz_abs.length() + 1)


func existe(ruta_res: String) -> bool:
	var a := a_abs(ruta_res)
	return FileAccess.file_exists(a) or DirAccess.dir_exists_absolute(a)


## Nombres (sin extensión) de los archivos `.ext` de una carpeta, ordenados.
func ids_en(carpeta_res: String, ext: String = "tres") -> PackedStringArray:
	var ids := PackedStringArray()
	for f in DirAccess.get_files_at(a_abs(carpeta_res)):
		if f.get_extension() == ext:
			ids.append(f.get_basename())
	ids.sort()
	return ids


## Un id válido para un archivo nuevo: minúsculas, dígitos y «_».
static func id_valido(texto: String) -> String:
	var out := ""
	var t := texto.strip_edges().to_lower().replace(" ", "_").replace("-", "_")
	for par in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ü", "u"], ["ñ", "n"]]:
		t = t.replace(par[0], par[1])
	for c in t:
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_":
			out += c
	return out


# --- Entrenadores ---------------------------------------------------------------------------

## Clases de B2W2 (data/trainer_classes.json): id -> {name, front, money, battle_music…}.
func clases_entrenador() -> Dictionary:
	var ruta := a_abs(CLASES_ENTRENADOR)
	if not FileAccess.file_exists(ruta):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(ruta))
	return v if v is Dictionary else {}


## Sprites de combate de entrenador del proyecto (carpetas de graphics/battle/trainers/front).
func sprites_entrenador() -> PackedStringArray:
	var l := PackedStringArray(DirAccess.get_directories_at(a_abs(DIR_SPRITES_ENTRENADOR)))
	l.sort()
	return l


## Retrato del sprite de entrenador (portrait.png, o el primer cuadro de frames.png), o null.
func retrato_entrenador(sprite: String) -> Texture2D:
	if sprite.is_empty():
		return null
	var carpeta := a_abs(DIR_SPRITES_ENTRENADOR).path_join(sprite)
	for f in ["portrait.png", "frames.png"]:
		var img := Image.load_from_file(carpeta.path_join(f)) if FileAccess.file_exists(carpeta.path_join(f)) else null
		if img != null:
			return ImageTexture.create_from_image(img)
	return null


## Músicas del proyecto (los .tres de data/music, que son RpgMusicTrack), como ruta res://.
func pistas_musica() -> PackedStringArray:
	var l := PackedStringArray()
	for id in ids_en(DIR_MUSICA):
		l.append(DIR_MUSICA.path_join(id + ".tres"))
	return l


# --- Objetos --------------------------------------------------------------------------------

func ids_objetos() -> PackedStringArray:
	return ids_en(DIR_OBJETOS)


## Icono de un objeto: el `icon` de su .tres o graphics/items/<id>.png. null si no hay.
func icono_objeto(id: String, icono_res: String = "") -> Texture2D:
	var ruta := a_abs(icono_res) if not icono_res.is_empty() else a_abs(DIR_ICONOS_OBJETO).path_join(id + ".png")
	if not FileAccess.file_exists(ruta):
		return null
	var img := Image.load_from_file(ruta)
	return ImageTexture.create_from_image(img) if img != null else null


# --- Scripts --------------------------------------------------------------------------------

## ruta res:// de todos los .pks del proyecto.
func scripts_pks() -> PackedStringArray:
	var l := PackedStringArray()
	_recorrer(raiz_abs, l)
	l.sort()
	return l


func _recorrer(carpeta: String, salida: PackedStringArray) -> void:
	for d in DirAccess.get_directories_at(carpeta):
		if d in EXCLUIDAS or d.begins_with("."):
			continue
		_recorrer(carpeta.path_join(d), salida)
	for f in DirAccess.get_files_at(carpeta):
		if f.get_extension() == "pks":
			salida.append(a_res(carpeta.path_join(f)))
