class_name NuevoMapa3D
extends RefCounted
## Crea un mapa 3D nuevo en el proyecto, sin trozos de B2W2: solo la capa de terreno editable
## (TerrenoEditableBW2) con un rectángulo llano de casillas de un material, que luego se sube, se baja, se
## pinta y se amplía con los pinceles de terreno, y los nodos Props y Personajes vacíos. Escribe
## data/mapas3d/<zona>.json (cámara, fondo y llegada de B2W2) y scenes/maps3d/<zona>.tscn (script
## Mapa3DBW2), así sale en el editor y en DEBUG > Mapas 3D. docs/EDITOR_MAPAS_3D.md, «Mapas nuevos».

const CARPETA_TEXTURAS := "graphics/bw2_campo/mapas/texturas"
## La cámara del campo de B2W2 (la de Ciudad Hiún) y el color de fondo.
const CAMARA := {"distancia": 237, "pitch": 9688, "yaw": 0, "fov": 3640, "cerca": 1.0, "lejos": 1024.0, "objetivo": [0.0, 4.0, 0.0]}
const FONDO := [0.5161, 0.7742, 0.9677]
const MAXIMO := 128
## El paquete de animaciones de patrón de las texturas (AnimacionesPatronBW2) que usan los mapas nuevos.
const ANIMACIONES := "graphics/bw2_campo/mapas/animaciones_patron/0/animaciones.json"
## Texturas que necesita la capa para verse bien (las de la hierba, el camino, el agua y la pared).
const NECESARIAS := ["grass01ax", "michi01b", "ike01", "yamagake01"]

static var error := ""


## Juegos de texturas del proyecto que tienen las texturas de la capa (res://…), el de Ciudad Hiún primero.
static func juegos_de_texturas(raiz_abs: String) -> PackedStringArray:
	var out := PackedStringArray()
	var base := raiz_abs.path_join(CARPETA_TEXTURAS)
	for d in DirAccess.get_directories_at(base):
		var ok := true
		for t in NECESARIAS:
			ok = ok and FileAccess.file_exists(base.path_join(d).path_join(t + ".png"))
		if ok:
			out.append("res://" + CARPETA_TEXTURAS.path_join(d))
	out.sort()
	var hiun := "res://" + CARPETA_TEXTURAS.path_join("aspertia_city")
	if out.has(hiun):
		out.remove_at(out.find(hiun))
		out.insert(0, hiun)
	return out


## ¿Vale como nombre de zona? (minúsculas, cifras y _, sin repetir).
static func zona_valida(raiz_abs: String, zona: String) -> String:
	if zona.is_empty():
		return "Falta el nombre de la zona."
	if not RegEx.create_from_string("^[a-z][a-z0-9_]*$").search(zona):
		return "La zona va en minúsculas, cifras y _ (p. ej. «ruta_nueva»)."
	if FileAccess.file_exists(raiz_abs.path_join(Mapa3DDoc.DATOS).path_join(zona + ".json")) \
			or FileAccess.file_exists(raiz_abs.path_join(Mapa3DDoc.ESCENAS).path_join(zona + ".tscn")):
		return "Ya hay un mapa «%s»." % zona
	return ""


## Crea el mapa: `ancho` × `alto` casillas de `material` (CapaTerreno3D.MAT_*) a altura 0, desde la
## casilla (0, 0). Devuelve OK o el error (en `error`).
static func crear(raiz_abs: String, zona: String, nombre: String, ancho: int, alto: int,
		texturas: String = "", material: int = CapaTerreno3D.MAT_HIERBA) -> Error:
	error = zona_valida(raiz_abs, zona)
	if not error.is_empty():
		return ERR_INVALID_PARAMETER
	if ancho < 1 or alto < 1 or ancho > MAXIMO or alto > MAXIMO:
		error = "El tamaño va de 1 a %d casillas." % MAXIMO
		return ERR_INVALID_PARAMETER
	if texturas.is_empty():
		var juegos := juegos_de_texturas(raiz_abs)
		texturas = juegos[0] if not juegos.is_empty() else CapaTerreno3D.TEXTURAS_DEFECTO
	var capa := CapaTerreno3D.new()
	capa.texturas = texturas
	var m := clampi(material, 0, CapaTerreno3D.MATERIALES.size() - 1)
	for z in alto:
		for x in ancho:
			capa.celdas[Vector2i(x, z)] = [0, CapaTerreno3D.forma_de(m), int(CapaTerreno3D.MATERIALES[m][4])]
	var info := {
		"zona": zona, "nombre": nombre if not nombre.is_empty() else zona.capitalize(),
		"fuente": "Nova (editor de mapas 3D, mapa nuevo)", "casilla": 16, "trozo": 512,
		"camara": CAMARA, "fondo": FONDO, "llegada": [ancho / 2, alto / 2], "exterior": true,
		"planos": [], "trozos": [], "props": [], "repeticion": {}, "warps": [], "clima": "CLEAR",
	}
	# Las animaciones de patrón de B2W2 (la orilla kawa_fuchi de los bordes del agua), si el proyecto las tiene.
	if FileAccess.file_exists(raiz_abs.path_join(ANIMACIONES)):
		info["animacion_patron"] = 0
	DirAccess.make_dir_recursive_absolute(raiz_abs.path_join(Mapa3DDoc.DATOS))
	DirAccess.make_dir_recursive_absolute(raiz_abs.path_join(Mapa3DDoc.ESCENAS))
	var f := FileAccess.open(raiz_abs.path_join(Mapa3DDoc.DATOS).path_join(zona + ".json"), FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir el JSON del mapa."
		return ERR_CANT_CREATE
	f.store_string(JSON.stringify(info, "\t", false))
	f.close()
	var raiz := zona.to_pascal_case() + "3D"
	var t := "[gd_scene load_steps=3 format=3]\n\n"
	t += '[ext_resource type="Script" path="res://scripts/maps3d/mapa3d_bw2.gd" id="1"]\n'
	t += '[ext_resource type="Script" path="%s" id="2"]\n\n' % CapaTerreno3D.SCRIPT
	t += '[node name="%s" type="Node3D"]\nscript = ExtResource("1")\ndatos = "res://%s/%s.json"\n\n' % [raiz, Mapa3DDoc.DATOS, zona]
	t += '[node name="Trozos" type="Node3D" parent="."]\n\n'
	t += '[node name="Props" type="Node3D" parent="."]\n\n'
	t += '[node name="Personajes" type="Node3D" parent="."]\n\n'
	t += '[node name="%s" type="Node3D" parent="."]\nscript = ExtResource("2")\n' % CapaTerreno3D.NODO
	t += "casillas = %s\n" % TscnValor.escribir(capa.datos())
	t += 'texturas = "%s"\n' % texturas
	f = FileAccess.open(raiz_abs.path_join(Mapa3DDoc.ESCENAS).path_join(zona + ".tscn"), FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir la escena del mapa."
		return ERR_CANT_CREATE
	f.store_string(t)
	f.close()
	return OK
