class_name NuevoMapa3D
extends RefCounted
## Crea un mapa 3D nuevo en el proyecto, sin trozos de B2W2: por tiles (`crear_con_tiles`, el nodo
## Tiles3D: un rectángulo llano de un tile de suelo que luego se pinta como el 2D;
## docs/EDITOR_MAPAS_3D_TILES.md) o con la capa de terreno editable de antes (`crear`, TerrenoEditableBW2),
## y los nodos Props y Personajes vacíos. Escribe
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


## Crea el mapa por tiles (docs/EDITOR_MAPAS_3D_TILES.md): `ancho` × `alto` casillas del tile de suelo
## `tile` del tileset `tileset` (res://data/tiles3d/…; vacío = el Básico o el primero), a altura 0, desde
## la casilla (0, 0): el nodo Tiles3D, sin trozos ni capa de terreno. Devuelve OK o el error (en `error`).
static func crear_con_tiles(raiz_abs: String, zona: String, nombre: String, ancho: int, alto: int,
		tileset: String = "", tile: int = 0) -> Error:
	error = _comprobar(raiz_abs, zona, ancho, alto)
	if not error.is_empty():
		return ERR_INVALID_PARAMETER
	if tileset.is_empty():
		tileset = Tiles3DDoc.tileset_por_defecto(raiz_abs)
	if tileset.is_empty():
		error = "El proyecto no tiene tilesets 3D (data/tiles3d/): crea uno con «Nuevo tile…»."
		return ERR_UNCONFIGURED
	var ts := Tiles3DDoc.tileset(raiz_abs, tileset)
	if not ts.error.is_empty():
		error = ts.error
		return ERR_CANT_OPEN
	if tile <= 0 or not ts.tiene(tile) or ts.es_objeto(tile):
		var suelos := ts.ids(Tileset3D.CLASE_SUELO)
		tile = suelos[0] if not suelos.is_empty() else 0
	var r := RejillaTiles3D.new()
	r.tileset = ts
	if tile > 0:
		for z in alto:
			for x in ancho:
				r.pintar_suelo(Vector2i(x, z), tile, 0)
	var err := _escribir_datos(raiz_abs, zona, nombre, ancho, alto)
	if err != OK:
		return err
	var nodo := '[node name="%s" type="Node3D" parent="."]\nscript = ExtResource("2")\n' % Tiles3DDoc.NODO
	nodo += 'tileset = "%s"\n' % tileset
	nodo += "celdas = %s\n" % TscnValor.escribir(r.datos())
	return _escribir_escena(raiz_abs, zona, Tiles3DDoc.SCRIPT, nodo)


static func _comprobar(raiz_abs: String, zona: String, ancho: int, alto: int) -> String:
	var e := zona_valida(raiz_abs, zona)
	if not e.is_empty():
		return e
	if ancho < 1 or alto < 1 or ancho > MAXIMO or alto > MAXIMO:
		return "El tamaño va de 1 a %d casillas." % MAXIMO
	return ""


## data/mapas3d/<zona>.json: cámara y fondo de B2W2, llegada en medio, sin trozos.
static func _escribir_datos(raiz_abs: String, zona: String, nombre: String, ancho: int, alto: int) -> Error:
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
	return OK


## scenes/maps3d/<zona>.tscn: Mapa3DBW2 con Trozos, Props y Personajes vacíos y el nodo `nodo` (texto
## de la sección, con el script `script_nodo` como ExtResource("2")).
static func _escribir_escena(raiz_abs: String, zona: String, script_nodo: String, nodo: String) -> Error:
	var raiz := zona.to_pascal_case() + "3D"
	var t := "[gd_scene load_steps=3 format=3]\n\n"
	t += '[ext_resource type="Script" path="res://scripts/maps3d/mapa3d_bw2.gd" id="1"]\n'
	t += '[ext_resource type="Script" path="%s" id="2"]\n\n' % script_nodo
	t += '[node name="%s" type="Node3D"]\nscript = ExtResource("1")\ndatos = "res://%s/%s.json"\n\n' % [raiz, Mapa3DDoc.DATOS, zona]
	t += '[node name="Trozos" type="Node3D" parent="."]\n\n'
	t += '[node name="Props" type="Node3D" parent="."]\n\n'
	t += '[node name="Personajes" type="Node3D" parent="."]\n\n'
	t += nodo
	var f := FileAccess.open(raiz_abs.path_join(Mapa3DDoc.ESCENAS).path_join(zona + ".tscn"), FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir la escena del mapa."
		return ERR_CANT_CREATE
	f.store_string(t)
	f.close()
	return OK


## Crea el mapa con la capa de terreno de B2W2 (la de antes de los tiles): `ancho` × `alto` casillas de
## `material` (CapaTerreno3D.MAT_*) a altura 0, desde la casilla (0, 0). Devuelve OK o el error (en `error`).
static func crear(raiz_abs: String, zona: String, nombre: String, ancho: int, alto: int,
		texturas: String = "", material: int = CapaTerreno3D.MAT_HIERBA) -> Error:
	error = _comprobar(raiz_abs, zona, ancho, alto)
	if not error.is_empty():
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
	var err := _escribir_datos(raiz_abs, zona, nombre, ancho, alto)
	if err != OK:
		return err
	var nodo := '[node name="%s" type="Node3D" parent="."]\nscript = ExtResource("2")\n' % CapaTerreno3D.NODO
	nodo += "casillas = %s\n" % TscnValor.escribir(capa.datos())
	nodo += 'texturas = "%s"\n' % texturas
	return _escribir_escena(raiz_abs, zona, CapaTerreno3D.SCRIPT, nodo)
