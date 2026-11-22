class_name PksEtiquetas
extends RefCounted
## Las etiquetas de un script .pks del proyecto (para el desplegable «Script» de los eventos), y
## «Nuevo script»: añadir un esqueleto al archivo sin romperlo.
## Contrato: main/Tool/editor_mapas/CONTRATOS.md, 8.1 («Scripts (2C)»).
##
## Se compila con el compilador de verdad (addons/nova_script: PksParser para saber qué es cada
## nombre y en qué línea está, PksProgram.from_source para las etiquetas que de verdad salen y el
## error), nunca con expresiones regulares. Con caché por archivo: si no cambia (fecha y texto),
## no se vuelve a compilar.
##
## Cómo se asigna un script en el motor (RpgMap._run_object_script / _run_label):
##   - RpgMap.script_file = «res://scripts/maps/<mapa>.pks» (el .pks del mapa) y
##     RpgMap.map_scripts_label (los mapscripts; vacío = los primeros del archivo);
##   - ObjectEvent.script_label / RpgCoordEvent.script_label = «Etiqueta» (del script_file del
##     mapa) o «res://otro.pks:Etiqueta» (de otro archivo).
## Los nombres siguen el estilo de pokeemerald: «<Prefijo>_EventScript_<Nodo>» y
## «<Prefijo>_MapScripts», con <Prefijo> el nombre del .pks en PascalCase (map_test → MapTest,
## emerald_town → EmeraldTown; el Centro y la tienda de Esmeralda usan el del pueblo).
##
##   var pk := PksEtiquetas.de_mapa(mapa)
##   pk.etiquetas()                       # los scripts del archivo, ordenados
##   pk.comprobar("MapTest_EventScript_X") # «» si existe; si no, el aviso para el usuario

## Qué es cada etiqueta del archivo.
enum Tipo {
	SCRIPT,          # script Nombre { ... }
	MAPSCRIPTS,      # mapscripts Nombre { ... }
	MAPSCRIPT,       # los scripts en línea de un mapscripts (Nombre_MAP_SCRIPT_ON_LOAD…)
	TEXTO,           # text Nombre {...} y los textos en línea (Nombre_Text_0)
	MOVIMIENTO,      # movement Nombre {...} y los moves(...) en línea (Nombre_Movement_0)
	TIENDA,          # mart Nombre { ... }
	RAW,             # etiquetas de un bloque raw (ensamblador): no se sabe si son scripts
	INTERNO,         # las que pone el compilador al partir un script en trozos (Nombre_1, Nombre_2…)
}

## Esqueletos de «Nuevo script».
enum Plantilla { PNJ, CARTEL, DISPARADOR, OBJETO, MAPA }

const NOMBRES_PLANTILLA: PackedStringArray = ["PNJ", "Cartel", "Disparador", "Objeto", "Scripts del mapa"]
const TEXTO_DEFECTO: PackedStringArray = ["¡Hola!", "Aquí pone algo.", "¡Eh, tú! ¡Espera!", "", ""]
const CARPETA_SCRIPTS := "res://scripts/maps"

var proyecto: ProyectoMapas
var ruta_res: String = ""            # el .pks («» si el mapa no tiene script_file)
var error: String = ""               # «» = compila; si no, el del compilador («archivo: line N: …») o que no existe
var existe_archivo: bool = false
var fecha: int = 0
var programa: PksProgram             # el compilado (null si no compila o no existe)
## {nombre: {"tipo": Tipo, "linea": int}} (línea 1 = la primera; -1 si no se sabe).
var info: Dictionary = {}
## true si no compila y las etiquetas son las de la última vez que compiló.
var etiquetas_antiguas: bool = false

## Caché: ruta_abs → {"fecha": int, "hash": int, "pk": PksEtiquetas, "buena": PksEtiquetas}.
static var _cache: Dictionary = {}


# --- Fábricas -------------------------------------------------------------------------------

## El .pks del mapa (su script_file). Si no tiene, ruta_res «» y error relleno.
static func de_mapa(mapa: MapaDoc) -> PksEtiquetas:
	var ruta := str(mapa.cabecera.valor(&"script_file")) if mapa != null and mapa.cabecera != null else ""
	if ruta.is_empty():
		var pk := PksEtiquetas.new()
		pk.proyecto = mapa.proyecto if mapa != null else null
		pk.error = "El mapa no tiene script .pks (script_file)."
		return pk
	return de_archivo(mapa.proyecto, ruta)


## Un .pks del proyecto (ruta_res). Nunca null. Con caché por fecha y texto.
static func de_archivo(proy: ProyectoMapas, ruta: String) -> PksEtiquetas:
	var abs := proy.a_abs(ruta) if proy != null else ruta
	if not FileAccess.file_exists(abs):
		_cache.erase(abs)
		var pk := PksEtiquetas.new()
		pk.proyecto = proy
		pk.ruta_res = ruta
		pk.error = "No existe el archivo %s." % ruta
		return pk
	var f := FileAccess.get_modified_time(abs)
	var texto := FileAccess.get_file_as_string(abs)
	var h := texto.hash()
	var c: Dictionary = _cache.get(abs, {})
	if not c.is_empty() and c["fecha"] == f and c["hash"] == h:
		return c["pk"]
	var pk := de_texto(texto, ruta, proy)
	pk.existe_archivo = true
	pk.fecha = f
	var buena: PksEtiquetas = pk if pk.error.is_empty() else c.get("buena", null)
	if not pk.error.is_empty() and buena != null:
		# No compila: se ofrecen las etiquetas de la última vez que compiló (con el error a la vista).
		pk.info = buena.info.duplicate(true)
		pk.etiquetas_antiguas = true
	_cache[abs] = {"fecha": f, "hash": h, "pk": pk, "buena": buena}
	return pk


## Compila un texto (sin caché ni disco): para el editor de texto, que compila al vuelo.
static func de_texto(texto: String, ruta: String = "", proy: ProyectoMapas = null) -> PksEtiquetas:
	var pk := PksEtiquetas.new()
	pk.proyecto = proy
	pk.ruta_res = ruta
	pk.programa = PksProgram.from_source(texto, ruta if not ruta.is_empty() else "script.pks")
	if not pk.programa.error.is_empty():
		pk.error = pk.programa.error
		pk.programa = null
		return pk
	var de_raw := pk._leer_ast(texto)
	# Lo demás del ensamblador: las de los bloques raw y los trozos que hace el compilador.
	for nombre: String in pk.programa.labels:
		if not pk.info.has(nombre):
			var i: int = pk.programa.labels[nombre]
			var linea := int(pk.programa.ops[i]["line"]) if i < pk.programa.ops.size() else -1
			pk.info[nombre] = {"tipo": Tipo.RAW if de_raw.has(nombre) else Tipo.INTERNO,
				"linea": int(de_raw.get(nombre, linea if linea > 0 else -1))}
	return pk


## Todos los .pks del proyecto (ProyectoMapas.scripts_pks), cada uno con sus etiquetas.
static func listar(proy: ProyectoMapas) -> Array[PksEtiquetas]:
	var r: Array[PksEtiquetas] = []
	for ruta in proy.scripts_pks():
		r.append(de_archivo(proy, ruta))
	return r


static func limpiar_cache() -> void:
	_cache.clear()


# --- Consultas ------------------------------------------------------------------------------

## Las etiquetas que se pueden poner en un evento, ordenadas: los script y las de bloques raw.
## Con tipos se eligen otras (p. ej. [Tipo.MAPSCRIPTS] para map_scripts_label).
func etiquetas(tipos: Array = [Tipo.SCRIPT, Tipo.RAW]) -> PackedStringArray:
	var r := PackedStringArray()
	for nombre: String in info:
		if int(info[nombre]["tipo"]) in tipos:
			r.append(nombre)
	r.sort()
	return r


## Todas (= PksProgram.labels, más las del AST), ordenadas.
func todas() -> PackedStringArray:
	var r := PackedStringArray(info.keys())
	r.sort()
	return r


## Tipo de una etiqueta del archivo, o -1 si no está.
func tipo_de(etiqueta: String) -> int:
	return int(info[etiqueta]["tipo"]) if info.has(etiqueta) else -1


## Línea de la etiqueta en el .pks (1 = la primera), o -1 si no está.
func linea_de(etiqueta: String) -> int:
	var r := PksEtiquetas.separar(etiqueta, ruta_res)
	var pk := self if r["ruta"] == ruta_res else PksEtiquetas.de_archivo(proyecto, r["ruta"])
	return int(pk.info[r["etiqueta"]]["linea"]) if pk.info.has(r["etiqueta"]) else -1


## Si la etiqueta está (también «res://x.pks:Etiqueta», que mira en ese archivo).
func existe(etiqueta: String) -> bool:
	return comprobar(etiqueta).is_empty()


## «» si el script_label vale; si no, el aviso para el usuario. «» también si está vacío.
func comprobar(script_label: String) -> String:
	if script_label.strip_edges().is_empty():
		return ""
	var r := PksEtiquetas.separar(script_label, ruta_res)
	var ruta: String = r["ruta"]
	var etq: String = r["etiqueta"]
	if ruta.is_empty():
		return "El mapa no tiene script .pks (script_file): «%s» no se puede ejecutar." % etq
	var pk := self if ruta == ruta_res else PksEtiquetas.de_archivo(proyecto, ruta)
	if pk.info.is_empty() and pk.programa == null and not pk.error.is_empty() and not FileAccess.file_exists(pk._abs(ruta)):
		return pk.error
	if not pk.info.has(etq):
		if not pk.error.is_empty():
			return "%s no compila: %s" % [ruta.get_file(), pk.error]
		return "La etiqueta «%s» no está en %s." % [etq, ruta.get_file()]
	var t := pk.tipo_de(etq)
	if t == Tipo.TEXTO or t == Tipo.MOVIMIENTO or t == Tipo.TIENDA or t == Tipo.MAPSCRIPTS or t == Tipo.INTERNO:
		return "«%s» no es un script (es %s)." % [etq, ["", "unos mapscripts", "", "un texto", "un movimiento",
			"una tienda", "", "un trozo que el compilador saca de otro script"][t]]
	if not pk.error.is_empty():
		return "%s no compila: %s" % [ruta.get_file(), pk.error]
	return ""


## Parte un script_label como RpgMap._run_label: {"ruta": ruta_res del .pks, "etiqueta": String}.
## Sin «.pks:», la ruta es la del mapa (script_file).
static func separar(script_label: String, script_file: String) -> Dictionary:
	if script_label.contains(".pks:"):
		return {"ruta": script_label.get_slice(".pks:", 0) + ".pks", "etiqueta": script_label.get_slice(".pks:", 1)}
	return {"ruta": script_file, "etiqueta": script_label}


## Al revés: el script_label que hay que poner para esa etiqueta de ese archivo desde un mapa
## cuyo script_file es script_file.
static func unir(ruta: String, etiqueta: String, script_file: String) -> String:
	if etiqueta.is_empty():
		return ""
	if ruta.is_empty() or ruta == script_file:
		return etiqueta
	return "%s:%s" % [ruta, etiqueta]


# --- Nuevo script ---------------------------------------------------------------------------

## Prefijo de las etiquetas de un .pks: su nombre en PascalCase (map_test.pks → MapTest).
static func prefijo(ruta: String) -> String:
	var r := ""
	for parte in ruta.get_file().get_basename().split("_", false):
		var p := identificador("x" + parte).substr(1)   # «1» de route_1 vale (no va al principio)
		if not p.is_empty():
			r += p[0].to_upper() + p.substr(1)
	r = identificador(r)
	return r if not r.is_empty() else "Mapa"


## El .pks que le toca a un mapa que no tiene: scripts/maps/<archivo del mapa>.pks.
static func ruta_propuesta(mapa: MapaDoc) -> String:
	return CARPETA_SCRIPTS.path_join(mapa.ruta_res.get_file().get_basename() + ".pks")


## «<Prefijo>_EventScript_<Nodo>» (o «<Prefijo>_MapScripts»), libre en este archivo. Si ya está,
## «…Nodo2», «…Nodo3» (sin «_2»: así es como el compilador llama a los trozos de un script).
func etiqueta_propuesta(nodo: String, plantilla: int = Plantilla.PNJ, ruta: String = "") -> String:
	var r := ruta if not ruta.is_empty() else ruta_res
	var base := prefijo(r) + ("_MapScripts" if plantilla == Plantilla.MAPA else "_EventScript_" + identificador(nodo, "Evento"))
	var nombre := base
	var n := 2
	while info.has(nombre):
		nombre = "%s%d" % [base, n]
		n += 1
	return nombre


## Un nombre válido de etiqueta: letras ASCII, cifras y «_» (sin tildes ni espacios).
static func identificador(texto: String, si_vacio: String = "") -> String:
	var t := texto.strip_edges()
	const CON := "áàäâÁÀÄÂéèëêÉÈËÊíìïîÍÌÏÎóòöôÓÒÖÔúùüûÚÙÜÛñÑçÇ"
	const SIN := "aaaaAAAAeeeeEEEEiiiiIIIIooooOOOOuuuuUUUUnNcC"
	var r := ""
	var mayus := false
	for c in t:
		var ch: String = c
		var i := CON.find(ch)
		if i >= 0:
			ch = SIN[i]
		var u := ch.unicode_at(0)
		var ok := ch == "_" or (u >= 48 and u <= 57) or (u >= 65 and u <= 90) or (u >= 97 and u <= 122)
		if not ok:
			mayus = true   # «mi vecino» → «miVecino»
			continue
		r += ch.to_upper() if mayus and not r.is_empty() else ch
		mayus = false
	while not r.is_empty() and r.unicode_at(0) >= 48 and r.unicode_at(0) <= 57:
		r = r.substr(1)
	return r if not r.is_empty() else si_vacio


## El texto del esqueleto (sin salto final). texto: el mensaje (las líneas en blanco son
## párrafos, como en Poryscript); «"» se cambia por «”», que el lenguaje no deja escapar.
static func esqueleto(etiqueta: String, plantilla: int, texto: String = "") -> String:
	var t := texto.strip_edges()
	if t.is_empty():
		t = TEXTO_DEFECTO[plantilla] if plantilla < TEXTO_DEFECTO.size() else ""
	match plantilla:
		Plantilla.CARTEL:
			return "script %s {\n    msgbox(%s, MSGBOX_SIGN)\n    end\n}" % [etiqueta, _cadena(t, 11)]
		Plantilla.DISPARADOR:
			return ("// Disparador de casillas: para que no se repita, ponle trigger_var / done_flag en el\n" +
				"// disparador o un setflag / setvar aquí.\nscript %s {\n    lockall\n    msgbox(%s)\n" +
				"    releaseall\n    end\n}") % [etiqueta, _cadena(t, 11)]
		Plantilla.OBJETO:
			return "script %s {\n    lock\n    finditem(ITEM_POTION)\n    release\n    end\n}" % etiqueta
		Plantilla.MAPA:
			return ("mapscripts %s {\n    // Al llegar al mapa, antes de verlo (clima, flags, vars…).\n" +
				"    MAP_SCRIPT_ON_TRANSITION {\n    }\n}") % etiqueta
	return "script %s {\n    lock\n    faceplayer\n    msgbox(%s)\n    release\n    end\n}" % [etiqueta, _cadena(t, 11)]


## «"texto"» para un .pks: varias líneas alineadas bajo la primera (como emerald_town.pks).
static func _cadena(texto: String, sangria: int) -> String:
	var lineas := texto.replace("\r", "").replace("\"", "”").split("\n")
	var r := ""
	for i in lineas.size():
		var l := lineas[i].strip_edges()
		if i == 0:
			r = l
		elif l.is_empty():
			r += "\n"
		else:
			r += "\n" + " ".repeat(sangria + 1) + l
	return "\"%s\"" % r


## Añade un esqueleto al .pks (lo crea si no existe, con su carpeta). Antes de escribir, compila
## el texto nuevo entero: si no compila (también si el archivo ya no compilaba), no toca nada.
## OK, ERR_ALREADY_EXISTS (la etiqueta ya está), ERR_PARSE_ERROR, ERR_FILE_CANT_WRITE,
## ERR_INVALID_PARAMETER (sin ruta o etiqueta no válida). El mensaje queda en error.
func anadir(etiqueta: String, plantilla: int, texto: String = "", ruta: String = "") -> Error:
	var r := ruta if not ruta.is_empty() else ruta_res
	if r.is_empty() or not r.ends_with(".pks"):
		error = "Falta la ruta del .pks."
		return ERR_INVALID_PARAMETER
	if identificador(etiqueta) != etiqueta:
		error = "«%s» no vale como etiqueta (solo letras sin tilde, cifras y «_»)." % etiqueta
		return ERR_INVALID_PARAMETER
	var abs := proyecto.a_abs(r) if proyecto != null else r
	var antes := FileAccess.get_file_as_string(abs) if FileAccess.file_exists(abs) else ""
	var nuevo := antes
	if antes.is_empty():
		nuevo = "// Scripts de eventos (lenguaje de Poryscript). Guía: docs/SCRIPTING.md.\n"
	elif not antes.ends_with("\n"):
		nuevo += "\n"
	nuevo += "\n" + esqueleto(etiqueta, plantilla, texto) + "\n"
	var pk_antes := de_texto(antes, r) if not antes.is_empty() else null
	if pk_antes != null and not pk_antes.error.is_empty():
		error = "%s no compila; arréglalo antes de añadir: %s" % [r.get_file(), pk_antes.error]
		return ERR_PARSE_ERROR
	if pk_antes != null and pk_antes.info.has(etiqueta):
		error = "La etiqueta «%s» ya está en %s." % [etiqueta, r.get_file()]
		return ERR_ALREADY_EXISTS
	var pk := de_texto(nuevo, r)
	if not pk.error.is_empty():
		error = "El script nuevo no compila (no se ha escrito nada): %s" % pk.error
		return ERR_PARSE_ERROR
	if _etiquetas_repetidas(pk.programa.source_inc):
		error = "«%s» choca con una etiqueta que saca el compilador de otro script (no se ha escrito nada)." % etiqueta
		return ERR_ALREADY_EXISTS
	var err := escribir(abs, nuevo)
	if err != OK:
		error = "No se pudo escribir %s." % r
		return err
	error = ""
	if r == ruta_res:
		var otro := de_archivo(proyecto, r)
		info = otro.info
		programa = otro.programa
		existe_archivo = true
		fecha = otro.fecha
		etiquetas_antiguas = false
	return OK


## El contrato (8.1): añade el esqueleto al .pks del mapa (lo crea y pone script_file si falta, sin
## historial: la interfaz usa anadir + CmdPropiedad). Devuelve la etiqueta, o «» con error.
func nuevo_script(mapa: MapaDoc, nodo: String, texto: String, plantilla: int = Plantilla.PNJ) -> String:
	var sf := str(mapa.cabecera.valor(&"script_file"))
	var r := sf if not sf.is_empty() else ruta_propuesta(mapa)
	var base := self if r == ruta_res else PksEtiquetas.de_archivo(mapa.proyecto, r)
	if base.proyecto == null:
		base.proyecto = mapa.proyecto
	var etq := base.etiqueta_propuesta(nodo, plantilla, r)
	if base.anadir(etq, plantilla, texto, r) != OK:
		error = base.error
		return ""
	if sf.is_empty():
		mapa.cabecera.poner(&"script_file", r)
	if base != self:
		ruta_res = r
		info = base.info
		programa = base.programa
		existe_archivo = true
		fecha = base.fecha
	error = ""
	return etq


## Si el ensamblador define dos veces la misma etiqueta (el juego se quedaría con la última).
static func _etiquetas_repetidas(inc: String) -> bool:
	var vistas := {}
	for linea in inc.split("\n"):
		var t := linea.strip_edges()
		if t.begins_with("#") or t.begins_with("@") or t.begins_with("//"):
			continue
		var fin := PksProgram._label_end(t)
		if fin > 0:
			var n := t.substr(0, fin)
			if vistas.has(n):
				return true
			vistas[n] = true
	return false


## Escribe a <ruta>.tmp y renombra (crea la carpeta si falta).
static func escribir(ruta_abs: String, texto: String) -> Error:
	DirAccess.make_dir_recursive_absolute(ruta_abs.get_base_dir())
	var tmp := ruta_abs + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return ERR_FILE_CANT_WRITE
	f.store_string(texto)
	f.close()
	if DirAccess.rename_absolute(tmp, ruta_abs) != OK:
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CANT_WRITE
	return OK


func _abs(ruta: String) -> String:
	return proyecto.a_abs(ruta) if proyecto != null else ruta


# --- Lectura del AST ------------------------------------------------------------------------

## Lee los nombres del AST a info. Devuelve las etiquetas de los bloques raw: {nombre: línea}
## (leídas como las lee el juego, con PksProgram.load_inc del texto del bloque).
func _leer_ast(texto: String) -> Dictionary:
	var de_raw := {}
	var parser := PksParser.new(PksLexer.new(texto), PksCompiler.default_command_config(), PksCompiler.default_fonts())
	var prog := parser.parse_program()
	if prog == null:
		return de_raw
	for st: Variant in prog.top_level_statements:
		if st is PksAst.RawStatement:
			var trozo := PksProgram.new()
			trozo.load_inc(st.value)
			var linea := int(st.token.get("line", -1))
			for n: String in trozo.labels:
				de_raw[n] = linea
		elif st is PksAst.ScriptStatement:
			_poner(st.name, Tipo.SCRIPT, st.token)
		elif st is PksAst.MapScriptsStatement:
			_poner(st.name, Tipo.MAPSCRIPTS, st.token)
			for ms: Variant in st.map_scripts:
				if ms.script_stmt != null:
					_poner(ms.script_stmt.name, Tipo.MAPSCRIPT, ms.script_stmt.token)
			for tms: Variant in st.table_map_scripts:
				_poner(tms.name, Tipo.MAPSCRIPT, tms.type)
				for en: Variant in tms.entries:
					if en.script_stmt != null:
						_poner(en.script_stmt.name, Tipo.MAPSCRIPT, en.script_stmt.token)
		elif st is PksAst.MovementStatement:
			_poner(st.name, Tipo.MOVIMIENTO, st.token)
		elif st is PksAst.MartStatement:
			_poner(st.name, Tipo.TIENDA, st.token)
	for t: Variant in prog.texts:
		_poner(t.name, Tipo.TEXTO, t.token)
	return de_raw


func _poner(nombre: String, tipo: int, token: Dictionary) -> void:
	if nombre.is_empty() or info.has(nombre):
		return
	var linea := int(token.get("line", -1)) if token != null else -1
	info[nombre] = {"tipo": tipo, "linea": linea if linea > 0 else -1}
