class_name GeneradorTiles3D
extends RefCounted
## Crea tiles 3D a partir de PNG (texturas o sprites 2D), sin Blender: es lo que hace el diálogo «Nuevo
## tile…» del editor de mapas 3D de Nova y el script del tileset Básico de la plantilla
## (tools/rpg/build_tiles3d_basico.gd). docs/EDITOR_MAPAS_3D_TILES.md, «Creador de tiles».
##
## - Suelo: la tapa (se repite en el mundo); con imagen de borde, el atlas de autotile de 47 (o 16)
##   piezas (Autotile3D.generar_atlas); pared y cornisa para cuando la casilla queda más alta (montaña).
## - Agua: como el suelo, animada (varios PNG de fotogramas, o uno que se desplaza: `animar_desplazando`),
##   con su orilla como borde y el tipo de agua de B2W2 (Surf).
## - Objeto: un sprite en cruz, plano o bloque, que puede bloquear.
## Los PNG se copian a la carpeta del tileset (graphics/tiles3d/<tileset>/) y el tile se añade al JSON.

static var error := ""


## Un tileset nuevo (vacío) del proyecto `raiz_abs`: data/tiles3d/<nombre>.json y su carpeta.
static func nuevo_tileset(raiz_abs: String, nombre: String, titulo: String = "") -> Tileset3D:
	var t := Tileset3D.new()
	t.raiz_abs = raiz_abs
	t.ruta = "res://%s/%s.json" % [Tileset3D.CARPETA_DATOS, nombre]
	t.carpeta = "res://%s/%s" % [Tileset3D.CARPETA_GRAFICOS, nombre]
	t.nombre = titulo if not titulo.is_empty() else nombre.capitalize()
	DirAccess.make_dir_recursive_absolute(t.a_abs(t.carpeta))
	return t


## Pared, cornisa y escalón del tileset (para los tiles que no traen los suyos): rutas o Image.
static func poner_por_defecto(ts: Tileset3D, pared: Variant, cornisa: Variant = null, escalon: Variant = null,
		salto: Variant = null) -> void:
	for par in [["pared", pared], ["cornisa", cornisa], ["escalon", escalon], ["salto", salto]]:
		var im := imagen(par[1])
		if im != null:
			ts.set(par[0], guardar_png(ts, im, "_" + str(par[0])))


## Un nombre de archivo limpio a partir del nombre del tile.
static func limpio(texto: String) -> String:
	var s := texto.to_lower().strip_edges()
	for par in [["á", "a"], ["é", "e"], ["í", "i"], ["ó", "o"], ["ú", "u"], ["ñ", "n"], ["ü", "u"]]:
		s = s.replace(par[0], par[1])
	var out := ""
	for ch in s:
		out += ch if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9") else "_"
	while out.contains("__"):
		out = out.replace("__", "_")
	out = out.trim_prefix("_").trim_suffix("_")
	return out if not out.is_empty() else "tile"


## Carga un PNG del disco (ruta absoluta o una Image ya cargada).
static func imagen(fuente: Variant) -> Image:
	if fuente is Image:
		var im := (fuente as Image).duplicate() as Image
		im.convert(Image.FORMAT_RGBA8)
		return im
	if fuente is String and not (fuente as String).is_empty():
		var img := Image.load_from_file(fuente)
		if img != null and not img.is_empty():
			img.convert(Image.FORMAT_RGBA8)
			return img
	return null


## Guarda una imagen en la carpeta del tileset con un nombre libre; devuelve el nombre del PNG. Si ya hay
## un PNG igual en la carpeta (la misma textura en dos tiles), lo reutiliza.
static func guardar_png(ts: Tileset3D, img: Image, base: String) -> String:
	var dir := ts.a_abs(ts.carpeta)
	DirAccess.make_dir_recursive_absolute(dir)
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".png") and _misma(dir.path_join(f), img):
			return f
	var nombre := base + ".png"
	var i := 2
	while FileAccess.file_exists(dir.path_join(nombre)) and not _misma(dir.path_join(nombre), img):
		nombre = "%s_%d.png" % [base, i]
		i += 1
	img.save_png(dir.path_join(nombre))
	return nombre


static func _misma(ruta: String, img: Image) -> bool:
	var otra := Image.load_from_file(ruta)
	if otra == null or otra.get_size() != img.get_size():
		return false
	otra.convert(Image.FORMAT_RGBA8)
	return otra.get_data() == img.get_data()


## Fotogramas de agua desde un solo PNG: la textura desplazada `paso` píxeles en diagonal en cada
## fotograma (como el agua de B2W2, que se mueve), en una tira horizontal.
static func animar_desplazando(img: Image, fotogramas: int = 4, paso: Vector2i = Vector2i(1, 1)) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var tira := Image.create_empty(w * fotogramas, h, false, Image.FORMAT_RGBA8)
	for f in fotogramas:
		for y in h:
			for x in w:
				tira.set_pixel(f * w + x, y, img.get_pixel(posmod(x - paso.x * f, w), posmod(y - paso.y * f, h)))
	return tira


## Une varios fotogramas (del mismo tamaño) en una tira horizontal.
static func tira(fotogramas: Array) -> Image:
	var imgs: Array[Image] = []
	for f: Variant in fotogramas:
		var im := imagen(f)
		if im != null:
			imgs.append(im)
	if imgs.is_empty():
		return null
	var w := imgs[0].get_width()
	var h := imgs[0].get_height()
	var out := Image.create_empty(w * imgs.size(), h, false, Image.FORMAT_RGBA8)
	for i in imgs.size():
		var im := imgs[i]
		if im.get_size() != Vector2i(w, h):
			im.resize(w, h, Image.INTERPOLATE_NEAREST)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(i * w, 0))
	return out


## Añade un tile de suelo (o de agua con `agua`). `opciones`:
##   tapa (ruta o Image; o `fotogramas_png`: lista de rutas/Image para agua animada; o `desplazar`:
##   número de fotogramas generados desplazando la tapa), fps, borde (ruta/Image o lista de
##   [ruta/Image, ancho en texels]: capas del borde, la última encima), piezas (47 o 16), une_con,
##   pared, cornisa, capas ([[ruta/Image, altura]]; con una lista de imágenes en vez de una, la capa
##   se anima con esos fotogramas: [[[f1, f2, …], altura, fps]], las flores de B2W2), tipo, nombre;
##   autotile (ruta/Image de un atlas ya hecho) y formato_autotile (Autotile3D.FORMATOS: nova47, nova16,
##   rpgmaker_a2): en vez de generar el borde, se importa (con sus piezas completas; sin tapa, la tapa es
##   la pieza rodeada; si sus piezas no miden 16 × texels, el tile lleva sus propios `texels`).
## Devuelve el id (0 si falla, con `error`).
static func anadir_suelo(ts: Tileset3D, opciones: Dictionary, agua: bool = false) -> int:
	var tile := tile_suelo(ts, opciones, agua)
	return ts.anadir(tile) if not tile.is_empty() else 0


## El tile de suelo de `opciones` (como anadir_suelo) sin añadirlo; vacío si falla (con `error`).
static func tile_suelo(ts: Tileset3D, opciones: Dictionary, agua: bool = false) -> Dictionary:
	error = ""
	var nombre := str(opciones.get("nombre", "Agua" if agua else "Suelo"))
	var base := limpio(nombre)
	var tile := {"nombre": nombre, "clase": Tileset3D.CLASE_AGUA if agua else Tileset3D.CLASE_SUELO}
	# Un atlas de autotile ya hecho (RPG Maker, Tiled, el de Nova).
	var importado: Image = null
	var lado_imp := 0
	var formato := str(opciones.get("formato_autotile", "nova47"))
	var fuente_auto: Variant = opciones.get("autotile")
	if fuente_auto != null:
		var im_auto := imagen(fuente_auto)
		if im_auto == null:
			error = "No se pudo leer el autotile (PNG)."
			return {}
		importado = Autotile3D.importar(im_auto, formato)
		lado_imp = Autotile3D.lado_pieza(im_auto, formato)
		if lado_imp < 2:
			error = "El autotile es demasiado pequeño para el formato elegido."
			return {}
	var tapa: Image = null
	var fot := 1
	if opciones.has("fotogramas_png"):
		tapa = tira(opciones["fotogramas_png"])
		fot = (opciones["fotogramas_png"] as Array).size()
	else:
		tapa = imagen(opciones.get("tapa"))
		if tapa != null and int(opciones.get("desplazar", 0)) > 1:
			fot = int(opciones["desplazar"])
			tapa = animar_desplazando(tapa, fot)
	if tapa == null and importado != null:
		tapa = Autotile3D.pieza_rodeada(importado, Autotile3D.piezas_de(formato), lado_imp)
	if tapa == null:
		error = "Falta la textura del suelo (PNG)."
		return {}
	tile["tapa"] = guardar_png(ts, tapa, base)
	if fot > 1:
		tile["fotogramas"] = fot
		tile["fps"] = float(opciones.get("fps", 4.0))
	var celda := int(16 * ts.texels)
	var capas_borde := _capas_borde(opciones.get("borde"), celda)
	if importado != null:
		var piezas_imp := Autotile3D.piezas_de(formato)
		tile["borde"] = guardar_png(ts, importado, base + "_autotile%d" % piezas_imp)
		tile["piezas"] = piezas_imp
		if lado_imp != celda:
			tile["texels"] = lado_imp / 16.0
	elif not capas_borde.is_empty():
		var piezas := 16 if int(opciones.get("piezas", 47)) == 16 else 47
		var atlas := Autotile3D.generar_atlas(capas_borde, celda, piezas)
		tile["borde"] = guardar_png(ts, atlas, base + "_borde%d" % piezas)
		tile["piezas"] = piezas
	if opciones.has("une_con"):
		tile["une_con"] = opciones["une_con"]
	for campo in ["pared", "cornisa"]:
		var im := imagen(opciones.get(campo))
		if im != null:
			tile[campo] = guardar_png(ts, im, base + "_" + campo)
	var capas := []
	for capa: Variant in opciones.get("capas", []):
		if capa[0] is Array:
			var tc := tira(capa[0])
			if tc != null:
				capas.append([guardar_png(ts, tc, base + "_capa%d" % capas.size()), float(capa[1]),
						(capa[0] as Array).size(), float(capa[2]) if (capa as Array).size() > 2 else 4.0])
			continue
		var im := imagen(capa[0])
		if im != null:
			capas.append([guardar_png(ts, im, base + "_capa%d" % capas.size()), float(capa[1])])
	if not capas.is_empty():
		tile["capas"] = capas
	tile["tipo"] = int(opciones.get("tipo", Tileset3D.TIPO_AGUA if agua else Tileset3D.TIPO_SUELO))
	return tile


## Las capas del borde: una imagen (ancho = su alto, como mucho media casilla) o [[imagen, ancho], …].
static func _capas_borde(borde: Variant, celda: int) -> Array:
	var out := []
	if borde == null:
		return out
	var lista: Array = borde if borde is Array and not (borde as Array).is_empty() and (borde as Array)[0] is Array else [[borde, 0]]
	for capa: Array in lista:
		var im := imagen(capa[0])
		if im == null:
			continue
		var ancho := int(capa[1]) if capa.size() > 1 and int(capa[1]) > 0 else mini(im.get_height(), celda / 2)
		out.append([im, ancho])
	return out


## Añade un objeto: `opciones` sprite (ruta/Image), forma ("cruz", "plano", "bloque"), alto, bloquea,
## tipo, tapa y pared (el bloque; si no, el sprite), nombre. Devuelve el id (0 si falla).
static func anadir_objeto(ts: Tileset3D, opciones: Dictionary) -> int:
	var tile := tile_objeto(ts, opciones)
	return ts.anadir(tile) if not tile.is_empty() else 0


## El tile objeto de `opciones` sin añadirlo; vacío si falla (con `error`).
static func tile_objeto(ts: Tileset3D, opciones: Dictionary) -> Dictionary:
	error = ""
	var nombre := str(opciones.get("nombre", "Objeto"))
	var base := limpio(nombre)
	var forma := str(opciones.get("forma", "cruz"))
	if not Tileset3D.FORMAS.has(forma):
		forma = "cruz"
	var tile := {"nombre": nombre, "clase": Tileset3D.CLASE_OBJETO, "forma": forma,
			"bloquea": bool(opciones.get("bloquea", forma != "cruz"))}
	var spr := imagen(opciones.get("sprite"))
	if spr == null:
		error = "Falta el sprite del objeto (PNG)."
		return {}
	tile["sprite"] = guardar_png(ts, spr, base)
	for campo in ["tapa", "pared"]:
		var im := imagen(opciones.get(campo))
		if im != null:
			tile[campo] = guardar_png(ts, im, base + "_" + campo)
	if opciones.has("alto"):
		tile["alto"] = float(opciones["alto"])
	# Objetos de varias casillas: [ancho, alto] desde su casilla hacia el este y el sur.
	var hu: Variant = opciones.get("huella")
	if hu is Array and (hu as Array).size() >= 2 and (int(hu[0]) > 1 or int(hu[1]) > 1):
		tile["huella"] = [maxi(1, int(hu[0])), maxi(1, int(hu[1]))]
	if opciones.has("tipo"):
		tile["tipo"] = int(opciones["tipo"])
	return tile


## Cambia un tile que ya existe (mismo id: los mapas que lo usan lo ven cambiado al cargarse). `opciones`
## como al crearlo, solo con lo que cambia: los PNG que no se dan (tapa, sprite, borde, pared, cornisa,
## capas, la animación) se quedan los de antes; nombre, tipo, forma, alto y bloquea, los nuevos.
## Devuelve si se pudo (si no, `error`). Hay que guardar el tileset después.
static func actualizar(ts: Tileset3D, id: int, opciones: Dictionary) -> bool:
	error = ""
	if not ts.tiene(id):
		error = "No hay tile %d en el tileset." % id
		return false
	var viejo: Dictionary = ts.tile(id).duplicate(true)
	var objeto := ts.es_objeto(id)
	var op := opciones.duplicate()
	if not op.has("nombre"):
		op["nombre"] = viejo.get("nombre", "Tile")
	var principal := "sprite" if objeto else "tapa"
	var principal_viejo := not op.has(principal) and not op.has("autotile") and not op.has("fotogramas_png")
	if principal_viejo and viejo.has(principal):
		op[principal] = ts.a_abs(ts.ruta_png(str(viejo[principal])))
	for campo in ["pared", "cornisa", "tapa"]:
		if campo != principal and not op.has(campo) and viejo.has(campo):
			op[campo] = ts.a_abs(ts.ruta_png(str(viejo[campo])))
	for campo in ["tipo", "forma", "alto", "bloquea", "huella"]:
		if not op.has(campo) and viejo.has(campo):
			op[campo] = viejo[campo]
	var nuevo := tile_objeto(ts, op) if objeto else tile_suelo(ts, op, ts.clase(id) == Tileset3D.CLASE_AGUA)
	if nuevo.is_empty():
		return false
	if not objeto:
		if principal_viejo:
			for campo in ["tapa", "fotogramas", "fps"]:
				if viejo.has(campo) and not op.has("desplazar"):
					nuevo[campo] = viejo[campo]
		if not op.has("borde") and not op.has("autotile") and viejo.has("borde"):
			for campo in ["borde", "piezas", "texels"]:
				if viejo.has(campo):
					nuevo[campo] = viejo[campo]
		for campo in ["capas", "une_con"]:
			if not op.has(campo) and viejo.has(campo):
				nuevo[campo] = viejo[campo]
	nuevo["id"] = id
	ts.tiles[id] = nuevo
	return true
