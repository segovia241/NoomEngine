class_name TscnDocumento
extends RefCounted
## Un .tscn o un .tres ([gd_scene] o [gd_resource]) como lista de secciones: [ext_resource],
## [sub_resource], [resource], [node], [connection], [editable]. Cada sección guarda su texto
## original y solo las modificadas se reescriben: sin cambios, texto() es byte a byte el archivo
## leído (uid, unique_id, format=3 o 4, líneas en blanco, cadenas de varias líneas,
## PackedByteArray en base64…). Contrato: main/Tool/editor_mapas/CONTRATOS.md, sección 2.
##
## No usa NovaProject ni el árbol: trabaja con rutas absolutas. Los errores esperables van a
## `error` (en español); los métodos que pueden fallar devuelven un Error de Godot.

var ruta_abs: String = ""             # de dónde se leyó ("" si se creó de un texto)
var error: String = ""
var fecha_mod: int = 0                # FileAccess.get_modified_time al leer o guardar
var secciones: Array[TscnSeccion] = []  # todas, en orden del archivo (la 0 es gd_scene / gd_resource)

## Lo que hubiera antes de la primera sección (normalmente nada).
var _preambulo: String = ""
## Se añadió, quitó o movió alguna sección desde que se leyó o guardó.
var _estructura_cambiada: bool = false
## Tamaño del archivo al leer o guardar (para notar cambios dentro del mismo segundo).
var _tamano: int = -1

const _REF := '(ExtResource|SubResource)\\(\\s*"([^"]*)"\\s*\\)'


# --- Leer -------------------------------------------------------------------------------------

## Nunca null: si falla, error relleno.
static func leer(ruta: String) -> TscnDocumento:
	var doc := TscnDocumento.new()
	doc.ruta_abs = ruta
	if not FileAccess.file_exists(ruta):
		doc.error = "No existe el archivo: %s" % ruta
		return doc
	var bytes := FileAccess.get_file_as_bytes(ruta)
	if bytes.is_empty() and FileAccess.get_open_error() != OK:
		doc.error = "No se pudo leer %s (%s)" % [ruta, error_string(FileAccess.get_open_error())]
		return doc
	doc._cargar(bytes.get_string_from_utf8())
	doc.fecha_mod = FileAccess.get_modified_time(ruta)
	doc._tamano = bytes.size()
	if not doc.error.is_empty():
		doc.error = "%s: %s" % [ruta.get_file(), doc.error]
	return doc


## Nunca null.
static func desde_texto(texto_escena: String) -> TscnDocumento:
	var doc := TscnDocumento.new()
	doc._cargar(texto_escena)
	return doc


## Solo la raíz, sin leer el archivo entero (para descubrir mapas deprisa):
## {"nombre": String, "tipo": String, "script": String (ruta_res o ""), "instancia": String (ruta_res o "")}
## o {} si no es una escena.
static func leer_raiz(ruta: String) -> Dictionary:
	var f := FileAccess.open(ruta, FileAccess.READ)
	if f == null:
		return {}
	var lineas := PackedStringArray()
	var en_raiz := false
	while not f.eof_reached():
		var linea := f.get_line()
		if linea.begins_with("["):
			if en_raiz:
				break
			if linea.begins_with("[node "):
				en_raiz = true
		lineas.append(linea)
		if lineas.size() == 1 and not linea.begins_with("[gd_scene"):
			return {}
	f.close()
	var doc := TscnDocumento.new()
	if not doc._analizar("\n".join(lineas) + "\n", doc.secciones):
		return {}
	var r := doc.raiz()
	if r == null:
		return {}
	var script_ruta := ""
	var ref: Variant = r.valor("script")
	if ref is TscnRef and ref.es_ext() and doc.ext(ref.id) != null:
		script_ruta = doc.ext(ref.id).atributo("path")
	var instancia := ""
	if r.atributos.has("instance"):
		var inst: Variant = TscnValor.leer(r.atributos["instance"])
		if inst is TscnRef and doc.ext(inst.id) != null:
			instancia = doc.ext(inst.id).atributo("path")
	return {"nombre": r.nombre(), "tipo": r.tipo(), "script": script_ruta, "instancia": instancia}


# --- Escribir ---------------------------------------------------------------------------------

## Sin cambios = el original byte a byte.
func texto() -> String:
	var partes := PackedStringArray([_preambulo])
	for s in secciones:
		partes.append(s.texto())
	return "".join(partes)


## Escribe a <ruta>.tmp y renombra. Antes vuelve a leer el texto nuevo y comprueba que da las
## mismas secciones (si no: ERR_INVALID_DATA y no escribe). Actualiza fecha_mod.
func guardar(ruta: String = "") -> Error:
	var destino := ruta if not ruta.is_empty() else ruta_abs
	if destino.is_empty():
		error = "No hay a dónde guardar (el documento no viene de un archivo)"
		return ERR_FILE_NOT_FOUND
	var t := texto()
	var motivo := _comprobar_texto(t)
	if not motivo.is_empty():
		error = "No se guardó %s: el texto nuevo no se vuelve a leer igual (%s)" % [destino.get_file(), motivo]
		return ERR_INVALID_DATA
	var tmp := destino + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		error = "No se pudo escribir %s (%s)" % [tmp, error_string(FileAccess.get_open_error())]
		return ERR_FILE_CANT_WRITE
	var bytes := t.to_utf8_buffer()
	f.store_buffer(bytes)
	var err_escritura := f.get_error()
	f.close()
	if err_escritura != OK:
		DirAccess.remove_absolute(tmp)
		error = "No se pudo escribir %s (%s)" % [tmp, error_string(err_escritura)]
		return ERR_FILE_CANT_WRITE
	var err := DirAccess.rename_absolute(tmp, destino)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		error = "No se pudo renombrar %s a %s (%s)" % [tmp.get_file(), destino.get_file(), error_string(err)]
		return ERR_FILE_CANT_WRITE
	ruta_abs = destino
	fecha_mod = FileAccess.get_modified_time(destino)
	_tamano = bytes.size()
	for s in secciones:
		s.original = s.texto()
		s.modificada = false
	_estructura_cambiada = false
	error = ""
	return OK


## La fecha (o el tamaño) del archivo ya no es la de cuando se leyó o guardó.
func cambio_en_disco() -> bool:
	if ruta_abs.is_empty():
		return false
	if not FileAccess.file_exists(ruta_abs):
		return true
	if FileAccess.get_modified_time(ruta_abs) != fecha_mod:
		return true
	if _tamano >= 0:
		var f := FileAccess.open(ruta_abs, FileAccess.READ)
		if f != null and f.get_length() != _tamano:
			return true
	return false


## [gd_scene] (si no, [gd_resource]).
func es_escena() -> bool:
	return not secciones.is_empty() and secciones[0].cabecera == "gd_scene"


## Alguna sección modificada, añadida o quitada.
func modificado() -> bool:
	if _estructura_cambiada:
		return true
	for s in secciones:
		if s.modificada:
			return true
	return false


# --- Recursos externos e internos ---------------------------------------------------------------

## Id o "".
func ext_por_ruta(ruta_res: String) -> String:
	for s in secciones:
		if s.cabecera == "ext_resource" and s.atributo("path") == ruta_res:
			return s.atributo("id")
	return ""


func ext(id: String) -> TscnSeccion:
	return _por_id("ext_resource", id)


## Reutiliza el que haya con esa ruta; si no, añade uno sin uid, con id «<n>_nova».
func anadir_ext(tipo: String, ruta_res: String) -> String:
	var ya := ext_por_ruta(ruta_res)
	if not ya.is_empty():
		return ya
	var n := 1
	var ultimo := 0
	for i in secciones.size():
		if secciones[i].cabecera == "ext_resource":
			n += 1
			ultimo = i
	while ext("%d_nova" % n) != null:
		n += 1
	var id := "%d_nova" % n
	var s := _nueva_seccion("ext_resource")
	s.atributos["type"] = TscnValor.escribir(tipo)
	s.atributos["path"] = TscnValor.escribir(ruta_res)
	s.atributos["id"] = TscnValor.escribir(id)
	_insertar_en(ultimo + 1, s)
	return id


func sub(id: String) -> TscnSeccion:
	return _por_id("sub_resource", id)


## props: [[clave, valor], ...] con valores de TscnValor. Id «<Tipo>_nova<n>». Se coloca tras
## los sub_resource que haya (antes del primer [node] o del [resource]).
func anadir_sub(tipo: String, props: Array) -> String:
	var n := 1
	while sub("%s_nova%d" % [tipo, n]) != null:
		n += 1
	var id := "%s_nova%d" % [tipo, n]
	var s := _nueva_seccion("sub_resource")
	s.atributos["type"] = TscnValor.escribir(tipo)
	s.atributos["id"] = TscnValor.escribir(id)
	for p in props:
		s.poner(p[0], p[1])
	var donde := -1
	for i in secciones.size():
		var c := secciones[i].cabecera
		if c == "sub_resource":
			donde = i + 1
		elif donde < 0 and c in ["node", "resource", "connection", "editable"]:
			donde = i
	if donde < 0:
		donde = secciones.size()
	_insertar_en(donde, s)
	return id


func quitar_sub(id: String) -> void:
	var s := sub(id)
	if s == null:
		return
	_quitar_en(secciones.find(s))


## Quita los ext_resource y sub_resource que ya nadie nombra (lo llama MapaDoc.guardar).
func limpiar_huerfanos() -> void:
	var re := RegEx.create_from_string(_REF)
	while true:
		var usados := {}
		for s in secciones:
			for m in re.search_all(s.texto()):
				usados[m.get_string(1) + ":" + m.get_string(2)] = true
		var quitar: Array[int] = []
		for i in secciones.size():
			var s := secciones[i]
			if s.cabecera == "ext_resource" and not usados.has("ExtResource:" + s.atributo("id")):
				quitar.append(i)
			elif s.cabecera == "sub_resource" and not usados.has("SubResource:" + s.atributo("id")):
				quitar.append(i)
		if quitar.is_empty():
			break
		quitar.reverse()
		for i in quitar:
			_quitar_en(i)


# --- Nodos ------------------------------------------------------------------------------------

func nodos() -> Array[TscnSeccion]:
	var r: Array[TscnSeccion] = []
	for s in secciones:
		if s.cabecera == "node":
			r.append(s)
	return r


func raiz() -> TscnSeccion:
	for s in secciones:
		if s.cabecera == "node" and not s.atributos.has("parent"):
			return s
	return null


## «.», «Objects/Vecina», o null.
func nodo(ruta: String) -> TscnSeccion:
	var r := _normalizar(ruta)
	for s in secciones:
		if s.cabecera == "node" and s.ruta() == r:
			return s
	return null


## Directos, en orden.
func hijos(ruta: String) -> Array[TscnSeccion]:
	var r := _normalizar(ruta)
	var lista: Array[TscnSeccion] = []
	for s in secciones:
		if s.cabecera == "node" and s.atributos.has("parent") and _normalizar(s.atributo("parent")) == r:
			lista.append(s)
	return lista


## Añade un [node] (padre «.» o ruta). antes_de: ruta de un hermano ("" = al final de los hijos
## del padre, tras el último descendiente). Error ERR_ALREADY_EXISTS → null y error relleno.
func anadir_nodo(nombre: String, tipo: String, padre: String, props: Array, antes_de: String = "") -> TscnSeccion:
	return _anadir_nodo(nombre, "type", TscnValor.escribir(tipo), padre, props, antes_de)


## Igual, pero con instance=ExtResource(id) en vez de type.
func anadir_instancia(nombre: String, ext_id: String, padre: String, props: Array, antes_de: String = "") -> TscnSeccion:
	if ext(ext_id) == null:
		error = "No hay ningún recurso externo con id «%s»" % ext_id
		return null
	return _anadir_nodo(nombre, "instance", TscnValor.escribir(TscnRef.ext(ext_id)), padre, props, antes_de)


## Con sus hijos y sus [connection] (y los [editable] de dentro).
func quitar_nodo(ruta: String) -> void:
	var r := _normalizar(ruta)
	if r == ".":
		push_error("TscnDocumento.quitar_nodo: no se puede quitar la raíz")
		return
	if nodo(r) == null:
		return
	var indices: Array[int] = []
	for i in secciones.size():
		var s := secciones[i]
		match s.cabecera:
			"node":
				if _dentro(s.ruta(), r):
					indices.append(i)
			"connection":
				if _dentro(_normalizar(s.atributo("from")), r) or _dentro(_normalizar(s.atributo("to")), r):
					indices.append(i)
			"editable":
				if _dentro(_normalizar(s.atributo("path")), r):
					indices.append(i)
	indices.reverse()
	for i in indices:
		_quitar_en(i)


## Actualiza parent= de los descendientes y las [connection].
func renombrar_nodo(ruta: String, nombre: String) -> Error:
	var s := nodo(ruta)
	if s == null:
		error = "No existe el nodo «%s»" % ruta
		return ERR_DOES_NOT_EXIST
	if not _nombre_valido(nombre):
		return ERR_INVALID_PARAMETER
	var vieja := s.ruta()
	if vieja == ".":
		s.poner_atributo("name", nombre)
		return OK
	var nueva := _hija(_normalizar(s.atributo("parent")), nombre)
	if nueva == vieja:
		return OK
	if nodo(nueva) != null:
		error = "Ya hay un nodo «%s»" % nueva
		return ERR_ALREADY_EXISTS
	s.poner_atributo("name", nombre)
	_cambiar_rutas(vieja, nueva, nodos())
	return OK


func mover_nodo(ruta: String, padre: String, antes_de: String = "") -> Error:
	var s := nodo(ruta)
	var p := nodo(padre)
	if s == null or p == null:
		error = "No existe el nodo «%s»" % (ruta if s == null else padre)
		return ERR_DOES_NOT_EXIST
	var vieja := s.ruta()
	var padre_n := p.ruta()
	if vieja == "." or _dentro(padre_n, vieja):
		error = "No se puede mover «%s» dentro de sí mismo" % vieja
		return ERR_INVALID_PARAMETER
	var nueva := _hija(padre_n, s.nombre())
	if nueva != vieja and nodo(nueva) != null:
		error = "Ya hay un nodo «%s»" % nueva
		return ERR_ALREADY_EXISTS
	if not antes_de.is_empty():
		if _dentro(_normalizar(antes_de), vieja):
			error = "No se puede poner «%s» delante de sí mismo" % vieja
			return ERR_INVALID_PARAMETER
		var h := nodo(antes_de)
		if h == null or _normalizar(h.atributo("parent")) != padre_n:
			error = "«%s» no es hijo de «%s»" % [antes_de, padre_n]
			return ERR_DOES_NOT_EXIST
	# Saca el bloque (el nodo y sus descendientes, estén donde estén) y lo pone junto.
	var bloque: Array[TscnSeccion] = []
	for i in range(secciones.size() - 1, -1, -1):
		var x := secciones[i]
		if x.cabecera == "node" and _dentro(x.ruta(), vieja):
			bloque.push_front(x)
			_quitar_en(i)
	s.poner_atributo("parent", padre_n)
	_cambiar_rutas(vieja, nueva, bloque)
	var donde := _indice_insercion(padre_n, antes_de)
	for k in bloque.size():
		_insertar_en(donde + k, bloque[k])
	return OK


## Texto de un nodo y sus descendientes (y sus [connection]), para copiar, borrar y deshacer.
func bloque_nodo(ruta: String) -> String:
	var r := _normalizar(ruta)
	if nodo(r) == null:
		return ""
	var nodos_txt := PackedStringArray()
	var otros := PackedStringArray()
	for s in secciones:
		match s.cabecera:
			"node":
				if _dentro(s.ruta(), r):
					nodos_txt.append(s.texto())
			"connection":
				if _dentro(_normalizar(s.atributo("from")), r) or _dentro(_normalizar(s.atributo("to")), r):
					otros.append(s.texto())
			"editable":
				if _dentro(_normalizar(s.atributo("path")), r):
					otros.append(s.texto())
	var t := "".join(nodos_txt)
	if not t.ends_with("\n\n") and not otros.is_empty():
		t += "\n"
	return t + "".join(otros)


## Vuelve a meter un bloque_nodo (deshacer un borrado, pegar). Error si el nombre ya existe.
func insertar_bloque(texto_bloque: String, padre: String, antes_de: String = "") -> Error:
	var trozos: Array[TscnSeccion] = []
	if not _analizar(texto_bloque, trozos) or trozos.is_empty() or trozos[0].cabecera != "node":
		error = "El bloque no empieza por un [node]"
		return ERR_PARSE_ERROR
	var p := nodo(padre)
	if p == null:
		error = "No existe el nodo «%s»" % padre
		return ERR_DOES_NOT_EXIST
	var padre_n := p.ruta()
	var b := trozos[0]
	if not _nombre_valido(b.nombre()):
		return ERR_PARSE_ERROR
	var vieja := b.ruta()
	var nueva := _hija(padre_n, b.nombre())
	if nodo(nueva) != null:
		error = "Ya hay un nodo «%s»" % nueva
		return ERR_ALREADY_EXISTS
	if not antes_de.is_empty():
		var h := nodo(antes_de)
		if h == null or _normalizar(h.atributo("parent")) != padre_n:
			error = "«%s» no es hijo de «%s»" % [antes_de, padre_n]
			return ERR_DOES_NOT_EXIST
	var nodos_b: Array[TscnSeccion] = []
	var otros: Array[TscnSeccion] = []
	for s in trozos:
		if s.cabecera == "node":
			nodos_b.append(s)
		elif s.cabecera == "connection" or s.cabecera == "editable":
			otros.append(s)
	b.poner_atributo("parent", padre_n)
	for s in nodos_b.slice(1):
		s.poner_atributo("parent", _prefijo(_normalizar(s.atributo("parent")), vieja, nueva))
	for s in otros:
		_cambiar_ruta_de(s, vieja, nueva)
	var donde := _indice_insercion(padre_n, antes_de)
	for k in nodos_b.size():
		_insertar_en(donde + k, nodos_b[k])
	for s in otros:
		_insertar_en(secciones.size(), s)
	return OK


## [connection] con from o to = ruta.
func conexiones_de(ruta: String) -> Array[TscnSeccion]:
	var r := _normalizar(ruta)
	var lista: Array[TscnSeccion] = []
	for s in secciones:
		if s.cabecera == "connection" and (_normalizar(s.atributo("from")) == r or _normalizar(s.atributo("to")) == r):
			lista.append(s)
	return lista


# --- Interno: análisis --------------------------------------------------------------------------

func _cargar(t: String) -> void:
	secciones.clear()
	_estructura_cambiada = false
	if not _analizar(t, secciones):
		return
	if secciones.is_empty() or not (secciones[0].cabecera in ["gd_scene", "gd_resource"]):
		error = "No es una escena (.tscn) ni un recurso (.tres) de Godot"


## Parte el texto en secciones (en `salida`). false + error si una cabecera no se entiende.
## El primer trozo sin sección va a _preambulo (solo al cargar un documento).
func _analizar(t: String, salida: Array[TscnSeccion]) -> bool:
	var n := t.length()
	var i := 0
	while i < n and t[i] != "[":
		var e := t.find("\n", i)
		i = n if e < 0 else e + 1
	if is_same(salida, secciones):
		_preambulo = t.substr(0, i)
	while i < n:
		var ini := i
		var s := TscnSeccion.new()
		# Cabecera: [nombre clave=valor clave=valor]
		var j := i + 1
		while j < n and not (t[j] in [" ", "]", "\n"]):
			j += 1
		s.cabecera = t.substr(i + 1, j - i - 1)
		while true:
			while j < n and (t[j] == " " or t[j] == "\t"):
				j += 1
			if j >= n or t[j] == "\n":
				error = "Cabecera sin cerrar: %s" % t.substr(ini, mini(80, n - ini))
				return false
			if t[j] == "]":
				j += 1
				break
			var eq := t.find("=", j)
			var fin_linea := t.find("\n", j)
			if eq < 0 or (fin_linea >= 0 and eq > fin_linea):
				error = "Cabecera que no se entiende: %s" % t.substr(ini, mini(80, n - ini))
				return false
			var clave := t.substr(j, eq - j).strip_edges()
			j = eq + 1
			var largo := TscnValor._largo(t, j, true)
			if largo <= 0:
				error = "Atributo «%s» sin valor: %s" % [clave, t.substr(ini, mini(80, n - ini))]
				return false
			s.atributos[clave] = t.substr(j, largo)
			j += largo
		var e2 := t.find("\n", j)
		j = n if e2 < 0 else e2 + 1
		# Propiedades hasta la siguiente cabecera (una línea que empieza por «[» fuera de un valor).
		var fin_contenido := j
		while j < n:
			if t[j] == "[":
				break
			var fl := t.find("\n", j)
			if fl < 0:
				fl = n
			var linea := t.substr(j, fl - j)
			if linea.strip_edges().is_empty():
				j = mini(fl + 1, n)
				continue
			var eq := -1
			if t[j] == '"':
				var lc := TscnValor._largo(t, j, true)
				eq = t.find("=", j + lc)
			else:
				eq = t.find("=", j)
			if eq < 0 or eq >= fl:
				s.propiedades.append(["", linea.trim_suffix("\r")])
				j = mini(fl + 1, n)
				fin_contenido = j
				continue
			var clave := t.substr(j, eq - j).strip_edges()
			var v := eq + 1
			while v < n and (t[v] == " " or t[v] == "\t"):
				v += 1
			var largo := TscnValor.largo_valor(t, v)
			s.propiedades.append([clave, t.substr(v, largo)])
			var fv := t.find("\n", v + largo)
			j = n if fv < 0 else fv + 1
			fin_contenido = j
		s.original = t.substr(ini, j - ini)
		s._cola = t.substr(fin_contenido, j - fin_contenido)
		salida.append(s)
		i = j
	return true


## "" si el texto se relee en las mismas secciones; si no, qué falla.
func _comprobar_texto(t: String) -> String:
	var otro := TscnDocumento.desde_texto(t)
	if not otro.error.is_empty():
		return otro.error
	if otro.secciones.size() != secciones.size():
		return "%d secciones en vez de %d" % [otro.secciones.size(), secciones.size()]
	for i in secciones.size():
		var a := secciones[i]
		var b := otro.secciones[i]
		if a.texto() != b.original or a.cabecera != b.cabecera or a.atributos != b.atributos or a.propiedades != b.propiedades:
			return "la sección %d ([%s %s]) cambia" % [i, a.cabecera, a.atributos.get("name", a.atributos.get("id", ""))]
	return ""


# --- Interno: secciones ------------------------------------------------------------------------

func _por_id(cabecera: String, id: String) -> TscnSeccion:
	for s in secciones:
		if s.cabecera == cabecera and s.atributo("id") == id:
			return s
	return null


func _nueva_seccion(cabecera: String) -> TscnSeccion:
	var s := TscnSeccion.new()
	s.cabecera = cabecera
	s.modificada = true
	s._cola = "\n"
	return s


## Mete s en la posición i. La nueva se queda con la separación de la de antes, y la de antes
## pasa a separarse con una línea en blanco (o con nada entre dos ext_resource, como Godot).
func _insertar_en(i: int, s: TscnSeccion) -> void:
	if i > 0:
		var prev := secciones[i - 1]
		var cola_prev := prev._cola
		if prev.cabecera == "ext_resource" and s.cabecera == "ext_resource":
			s._poner_cola(cola_prev)
			prev._poner_cola("")
		else:
			var al_final := i == secciones.size()
			s._poner_cola(cola_prev if (al_final or not cola_prev.is_empty()) else "\n")
			prev._poner_cola("\n")
	secciones.insert(i, s)
	_sumar_load_steps(s, 1)
	_estructura_cambiada = true


## Quita la sección i; si dejaba la separación con la siguiente, pasa a la de antes.
func _quitar_en(i: int) -> void:
	if i < 0 or i >= secciones.size():
		return
	var s := secciones[i]
	if i > 0:
		var prev := secciones[i - 1]
		if i == secciones.size() - 1 or (prev._cola.is_empty() and not s._cola.is_empty()):
			prev._poner_cola(s._cola)
	secciones.remove_at(i)
	_sumar_load_steps(s, -1)
	_estructura_cambiada = true


## load_steps (si lo hay) sube o baja con los ext_resource / sub_resource que se añaden o quitan.
## Por diferencia: un load_steps que ya venía mal no se «arregla» (y deshacer lo deja igual).
func _sumar_load_steps(s: TscnSeccion, d: int) -> void:
	if secciones.is_empty() or s == secciones[0] or not (s.cabecera in ["ext_resource", "sub_resource"]):
		return
	var cab := secciones[0]
	if cab.cabecera in ["gd_scene", "gd_resource"] and cab.atributos.has("load_steps"):
		cab.poner_atributo("load_steps", str(int(cab.atributo("load_steps")) + d))


func _anadir_nodo(nombre: String, clave_tipo: String, crudo_tipo: String, padre: String, props: Array, antes_de: String) -> TscnSeccion:
	if not _nombre_valido(nombre):
		return null
	var p := nodo(padre)
	if p == null:
		error = "No existe el nodo «%s»" % padre
		return null
	var padre_n := p.ruta()
	var ruta := _hija(padre_n, nombre)
	if nodo(ruta) != null:
		error = "Ya hay un nodo «%s»" % ruta
		return null
	if not antes_de.is_empty():
		var h := nodo(antes_de)
		if h == null or _normalizar(h.atributo("parent")) != padre_n:
			error = "«%s» no es hijo de «%s»" % [antes_de, padre_n]
			return null
	var s := _nueva_seccion("node")
	# En el orden en que los escribe Godot.
	s.atributos["name"] = TscnValor.escribir(nombre)
	if clave_tipo == "type":
		s.atributos["type"] = crudo_tipo
		s.atributos["parent"] = TscnValor.escribir(padre_n)
	else:
		s.atributos["parent"] = TscnValor.escribir(padre_n)
		s.atributos[clave_tipo] = crudo_tipo
	var r := raiz()
	if r != null and r.atributos.has("unique_id"):
		s.atributos["unique_id"] = str(_unique_id_nuevo())
	for prop in props:
		s.poner(prop[0], prop[1])
	_insertar_en(_indice_insercion(padre_n, antes_de), s)
	return s


## Dónde va un nodo nuevo hijo de padre: delante de antes_de, o tras el último descendiente.
func _indice_insercion(padre: String, antes_de: String) -> int:
	if not antes_de.is_empty():
		return secciones.find(nodo(antes_de))
	# Los descendientes no tienen por qué ir seguidos (las escenas generadas por tools/ los
	# intercalan): tras el último que haya en el archivo.
	var ultimo := secciones.find(nodo(padre))
	for k in range(ultimo + 1, secciones.size()):
		var s := secciones[k]
		if s.cabecera == "node" and _dentro(s.ruta(), padre):
			ultimo = k
	return ultimo + 1


func _unique_id_nuevo() -> int:
	var usados := {}
	for s in nodos():
		if s.atributos.has("unique_id"):
			usados[s.atributos["unique_id"]] = true
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	while true:
		var id := rng.randi_range(1, 0x7FFFFFFF)
		if not usados.has(str(id)):
			return id
	return 1


## Cambia vieja → nueva en parent= de los nodos de `lista` que cuelgan de vieja, y en from/to de
## las [connection] y path de los [editable] de todo el documento.
func _cambiar_rutas(vieja: String, nueva: String, lista: Array) -> void:
	for s in lista:
		if not s.atributos.has("parent"):
			continue
		var p := _normalizar(s.atributo("parent"))
		if _dentro(p, vieja):
			s.poner_atributo("parent", _prefijo(p, vieja, nueva))
	for s in secciones:
		_cambiar_ruta_de(s, vieja, nueva)


func _cambiar_ruta_de(s: TscnSeccion, vieja: String, nueva: String) -> void:
	var claves: Array = []
	if s.cabecera == "connection":
		claves = ["from", "to"]
	elif s.cabecera == "editable":
		claves = ["path"]
	for k in claves:
		if not s.atributos.has(k):
			continue
		var v := _normalizar(s.atributo(k))
		if _dentro(v, vieja):
			s.poner_atributo(k, _prefijo(v, vieja, nueva))


func _nombre_valido(nombre: String) -> bool:
	if nombre.is_empty() or nombre.validate_node_name() != nombre or nombre == "." or nombre == "..":
		error = "Nombre de nodo no válido: «%s»" % nombre
		return false
	return true


static func _normalizar(ruta: String) -> String:
	var r := ruta.strip_edges()
	if r.is_empty() or r == "./" or r == ".":
		return "."
	r = r.trim_prefix("./").trim_suffix("/")
	return r


static func _hija(padre: String, nombre: String) -> String:
	return nombre if padre == "." else padre + "/" + nombre


## ruta es de o está dentro de de.
static func _dentro(ruta: String, de: String) -> bool:
	if de == ".":
		return true
	return ruta == de or ruta.begins_with(de + "/")


static func _prefijo(ruta: String, vieja: String, nueva: String) -> String:
	if ruta == vieja:
		return nueva
	if ruta.begins_with(vieja + "/"):
		return nueva + ruta.substr(vieja.length())
	return ruta
