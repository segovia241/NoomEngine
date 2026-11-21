extends Node
## Editor de mapas, paquete 0A (escenas): TscnDocumento, TscnSeccion, TscnValor, TscnRef,
## TscnArrayTipado y TscnCrudo (main/Tool/editor_mapas/nucleo/tscn/, contrato en
## main/Tool/editor_mapas/CONTRATOS.md, sección 2).
## - Ida y vuelta de cada tipo de TscnValor (y los que no entiende, crudos).
## - Todas las escenas y recursos de _templates/project_base (y los .tscn/.tres de main/ y
##   addons/ de Nova) se leen y escriben sin cambios byte a byte; regenerar todas las secciones
##   se relee igual.
## - Cambiar un valor solo cambia esa línea (también tile_map_data y textos de varias líneas).
## - Añadir, quitar, renombrar y mover nodos, ext_resource y sub_resource; deshacer exacto.
## - Guardado atómico, comprobación previa, cambios en disco, leer_raiz.
## - En un proyecto temporal (desde la plantilla), Godot carga las escenas de mapa reescritas.
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_tscn.tscn

var failures := 0
var _base := ""

const FIXTURE := """[gd_scene load_steps=4 format=3 uid="uid://b7prueba"]

[ext_resource type="Script" path="res://a.gd" id="1_a"]
[ext_resource type="Texture2D" uid="uid://bprueba" path="res://b.png" id="2_b"]

[sub_resource type="Resource" id="Resource_1"]
script = ExtResource("1_a")
texto = "primera
[node name=\\"Falso\\" type=\\"Node\\"]
última"

[node name="Raiz" type="Node2D"]
metadata/nova_borde = {
"a": 1,
"b": [1, 2]
}
datos = SubResource("Resource_1")

[node name="Objects" type="Node2D" parent="."]

[node name="Vecina" type="Sprite2D" parent="Objects"]
texture = ExtResource("2_b")

[node name="Boton" type="Button" parent="."]
text = "Pulsa"

[connection signal="pressed" from="Boton" to="Objects/Vecina" method="_on_pressed" flags=3 binds=[1, "a"]]

[editable path="Objects/Vecina"]
"""

const PROBE := """extends Node
const MAPAS := %s
func _ready() -> void:
	var ok := true
	for m in MAPAS:
		var ps: PackedScene = load(m["ruta"])
		if ps == null:
			print("PROBE no carga ", m["ruta"])
			ok = false
			continue
		var n: Node = ps.instantiate()
		var bien: bool = n.get_meta("nova_prueba", 0) == 7 and n.has_node("NovaPrueba")
		bien = bien and (n.get_node("NovaPrueba") as Node2D).position == Vector2(16, 32)
		var nombre := String(n.get("map_name"))
		if m.has("nombre") and nombre != m["nombre"]:
			print("PROBE map_name ", nombre)
			bien = false
		for capa in m["celdas"]:
			var l := n.get_node_or_null(NodePath(capa)) as TileMapLayer
			if l == null or l.get_used_cells().size() != m["celdas"][capa]:
				print("PROBE celdas ", capa, " ", -1 if l == null else l.get_used_cells().size(), " ", m["celdas"][capa])
				bien = false
		if not bien:
			print("PROBE mal ", m["ruta"])
			ok = false
		n.free()
	print("PROBE ", "OK" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)
"""


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_tscn_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	_valores()
	_ida_y_vuelta()
	_fixture()
	_cambios_de_una_linea()
	_estructura()
	_guardar()
	_godot_carga()
	_terminar()


func _terminar() -> void:
	_borrar_carpeta(_base)
	check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- TscnValor --------------------------------------------------------------------------------

func _valores() -> void:
	print("TscnValor")
	# [texto como lo escribe Godot, tipo (int de Variant.Type, o el nombre de la clase)]
	var casos: Array = [
		["1", TYPE_INT], ["-5", TYPE_INT], ["1.0", TYPE_FLOAT], ["0.5", TYPE_FLOAT], ["-21.5", TYPE_FLOAT],
		["1e-05", TYPE_FLOAT], ["1e+20", TYPE_FLOAT], ["inf", TYPE_FLOAT], ["inf_neg", TYPE_FLOAT],
		["true", TYPE_BOOL], ["false", TYPE_BOOL], ["null", TYPE_NIL],
		['"hola"', TYPE_STRING], ['""', TYPE_STRING], ['"a\\"b\\\\c"', TYPE_STRING],
		['"PUEBLO ESMERALDA\nHecho con los tiles\nconvertidos."', TYPE_STRING],
		['"[node name=\\"x\\"]\n[ext_resource]"', TYPE_STRING],
		['&"x"', TYPE_STRING_NAME], ['NodePath("a/b")', TYPE_NODE_PATH],
		["Vector2(80, 128)", TYPE_VECTOR2], ["Vector2(0.5, -1)", TYPE_VECTOR2], ["Vector2i(30, 26)", TYPE_VECTOR2I],
		["Vector3(1, 2, 3)", TYPE_VECTOR3], ["Vector3i(1, 2, 3)", TYPE_VECTOR3I], ["Vector4i(1, -1, 3, 4)", TYPE_VECTOR4I],
		["Rect2(0, 0, 16, 16)", TYPE_RECT2], ["Rect2i(1, 2, 3, 4)", TYPE_RECT2I], ["Color(1, 1, 1, 0.5)", TYPE_COLOR],
		["Transform2D(1, 0, 0, 1, 8, 16)", TYPE_TRANSFORM2D],
		["PackedInt32Array(1, 2, 3)", TYPE_PACKED_INT32_ARRAY], ["PackedInt32Array()", TYPE_PACKED_INT32_ARRAY],
		["PackedFloat32Array(0.5, 1)", TYPE_PACKED_FLOAT32_ARRAY], ['PackedStringArray("a", "b")', TYPE_PACKED_STRING_ARRAY],
		["PackedStringArray()", TYPE_PACKED_STRING_ARRAY], ["PackedVector2Array(0, 0, 16, 8)", TYPE_PACKED_VECTOR2_ARRAY],
		['PackedByteArray("AAAEAAMAAAAEAAAA")', TYPE_PACKED_BYTE_ARRAY], ["PackedByteArray()", TYPE_PACKED_BYTE_ARRAY],
		['[1, "x", Vector2(1, 2)]', TYPE_ARRAY], ["[]", TYPE_ARRAY],
		['{\n"a": 1,\n"b": [1, 2]\n}', TYPE_DICTIONARY], ["{}", TYPE_DICTIONARY],
		['{\n"x": {\n"y": 1\n}\n}', TYPE_DICTIONARY],
		['ExtResource("7_r")', "TscnRef"], ['SubResource("Resource_1")', "TscnRef"],
		['Array[ExtResource("1_r")]([SubResource("Resource_1")])', "TscnArrayTipado"],
		['Array[ExtResource("1_r")]([SubResource("Resource_1"), SubResource("Resource_2")])', "TscnArrayTipado"],
		["Array[int]([1, 2])", "TscnArrayTipado"], ['Array[StringName]([&"a"])', "TscnArrayTipado"],
		['[ExtResource("1"), SubResource("2")]', TYPE_ARRAY],
		['{\n"icono": ExtResource("2_r"),\n"n": 3\n}', TYPE_DICTIONARY],
	]
	var mal := PackedStringArray()
	for c in casos:
		var v: Variant = TscnValor.leer(c[0])
		var tipo_ok: bool
		if c[1] is String:
			tipo_ok = v is Object and v.get_script() != null and v.get_script().get_global_name() == c[1]
		else:
			tipo_ok = typeof(v) == c[1] and not (v is TscnCrudo)
		var vuelta := TscnValor.escribir(v)
		var otra: Variant = TscnValor.leer(vuelta)
		if not tipo_ok or vuelta != c[0] or not TscnValor.iguales(otra, v) or not TscnValor.es_editable(c[0]):
			mal.append("%s → %s" % [c[0].c_escape(), vuelta.c_escape()])
		# Lo que no es del archivo se escribe igual que var_to_str (el escritor de Godot).
		if not (c[1] is String) and typeof(v) != TYPE_ARRAY and typeof(v) != TYPE_DICTIONARY \
				and typeof(v) != TYPE_PACKED_BYTE_ARRAY and var_to_str(v) != vuelta:
			mal.append("var_to_str difiere: %s / %s" % [var_to_str(v).c_escape(), vuelta.c_escape()])
	check(mal.is_empty(), "%d textos de Godot: leer → escribir da el mismo texto y el tipo justo %s" % [casos.size(), mal])

	var r: Variant = TscnValor.leer('Array[ExtResource("4_kunct")]([SubResource("Resource_1")])')
	check(r is TscnArrayTipado and r.tipo == 'ExtResource("4_kunct")' and r.elementos.size() == 1 \
		and r.elementos[0] is TscnRef and r.elementos[0].clase == &"SubResource" and r.elementos[0].id == "Resource_1",
		"Array tipado: tipo crudo y elementos TscnRef")
	var e: Variant = TscnValor.leer('ExtResource("7_r")')
	check(e is TscnRef and e.es_ext() and e.id == "7_r", "ExtResource → TscnRef")
	check(TscnValor.escribir(TscnRef.sub("A_1")) == 'SubResource("A_1")', "TscnRef.sub se escribe")
	check(TscnValor.leer('"a\\nb"') == "a\nb", "\\n escapado se lee como salto")
	check(TscnValor.leer('"\\u00e9"') == "é", "\\u se lee")

	# Valores de Nova → texto → valor.
	var valores: Array = ["línea 1\nlínea \"2\"\n\\fin", &"nombre", NodePath("Objects/Vecina"), 3, -0.25,
		Vector2i(-1, 5), Vector4i(0, 1, 2, 0), Rect2i(0, 0, 4, 4), Color(0.2, 0.4, 0.6, 1),
		PackedByteArray([0, 0, 255, 1, 2, 3]), PackedInt32Array([7, -7]),
		{"a": [1, 2], "b": {"c": "d"}}, [TscnRef.ext("1_r"), 2, "tres"], TscnArrayTipado.de("int", [1, 2])]
	var mal_v := PackedStringArray()
	for v in valores:
		if not TscnValor.iguales(TscnValor.leer(TscnValor.escribir(v)), v):
			mal_v.append(str(v))
	check(mal_v.is_empty(), "%d valores: escribir → leer da el mismo valor %s" % [valores.size(), mal_v])

	var crudos := ["Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)", 'Object(Foo,"a":1)', '"sin cerrar',
		"Vector2(1)", 'Dictionary[String, int]({\n"a": 1\n})', 'PackedByteArray("no es base64!")', "[1, 2"]
	var mal_c := PackedStringArray()
	for t in crudos:
		var v: Variant = TscnValor.leer(t)
		if not (v is TscnCrudo) or TscnValor.escribir(v) != t or TscnValor.es_editable(t):
			mal_c.append(t)
	check(mal_c.is_empty(), "%d valores que no entiende: TscnCrudo y se escriben tal cual %s" % [crudos.size(), mal_c])

	var t := 'message = "uno\ndos\n[node]"\nnext = 1\n'
	check(TscnValor.largo_valor(t, 10) == '"uno\ndos\n[node]"'.length(), "largo_valor: cadena de varias líneas")
	var t2 := "a = {\n\"x\": [1,\n2]\n}\nb = 2"
	check(TscnValor.largo_valor(t2, 4) == "{\n\"x\": [1,\n2]\n}".length(), "largo_valor: llaves y corchetes anidados")


# --- Ida y vuelta byte a byte -----------------------------------------------------------------

func _ida_y_vuelta() -> void:
	print("Ida y vuelta byte a byte")
	var plantilla := ProjectSettings.globalize_path("res://_templates/project_base")
	# Las de la plantilla y las de la app (main/: tienen [connection]).
	for grupo in [[plantilla, "tscn"], [plantilla, "tres"], [ProjectSettings.globalize_path("res://main"), "tscn"],
			[ProjectSettings.globalize_path("res://themes"), "tres"]]:
		var archivos: Array[String] = []
		_listar(grupo[0], grupo[1], archivos)
		var mal := PackedStringArray()
		var regen_mal := PackedStringArray()
		var t0 := Time.get_ticks_msec()
		for ruta in archivos:
			var bytes := FileAccess.get_file_as_bytes(ruta)
			var doc := TscnDocumento.leer(ruta)
			if not doc.error.is_empty() or doc.texto().to_utf8_buffer() != bytes or doc.modificado():
				mal.append(ruta.get_file() + (" (" + doc.error + ")" if not doc.error.is_empty() else ""))
				continue
			if grupo[1] == "tscn":
				# Regenerar todas las secciones se relee igual (mismas propiedades y atributos).
				for s in doc.secciones:
					s.modificada = true
				if not doc._comprobar_texto(doc.texto()).is_empty():
					regen_mal.append(ruta.get_file() + ": " + doc._comprobar_texto(doc.texto()))
		check(not archivos.is_empty() and mal.is_empty(), "%d .%s de %s: leer + texto() = archivo, byte a byte (%d ms) %s"
			% [archivos.size(), grupo[1], grupo[0].get_file(), Time.get_ticks_msec() - t0, mal])
		if grupo[1] == "tscn":
			check(regen_mal.is_empty(), "  … y regenerar todas sus secciones se relee igual %s" % [regen_mal])

	var mapas := plantilla.path_join("scenes/maps")
	var n_mapas := 0
	for f in DirAccess.get_files_at(mapas):
		if f.ends_with(".tscn"):
			n_mapas += 1
	check(n_mapas >= 6, "las %d escenas de scenes/maps/ están entre las comprobadas" % n_mapas)


func _listar(ruta: String, ext: String, salida: Array[String]) -> void:
	var d := DirAccess.open(ruta)
	if d == null:
		return
	for sub in d.get_directories():
		if not sub.begins_with("."):
			_listar(ruta.path_join(sub), ext, salida)
	for f in d.get_files():
		if f.get_extension() == ext:
			salida.append(ruta.path_join(f))


# --- Escena con de todo -------------------------------------------------------------------------

func _fixture() -> void:
	print("Escena con cadenas de varias líneas, conexiones y editable")
	var doc := TscnDocumento.desde_texto(FIXTURE)
	check(doc.error.is_empty() and doc.texto() == FIXTURE, "se lee y se escribe igual")
	var cabeceras := PackedStringArray()
	for s in doc.secciones:
		cabeceras.append(s.cabecera)
	check(",".join(cabeceras) == "gd_scene,ext_resource,ext_resource,sub_resource,node,node,node,node,connection,editable",
		"secciones: %s" % ",".join(cabeceras))
	check(doc.es_escena() and doc.secciones[0].atributo("uid") == "uid://b7prueba" and doc.secciones[0].atributo("format") == "3",
		"atributos de gd_scene")
	check(doc.sub("Resource_1").valor("texto") == 'primera\n[node name="Falso" type="Node"]\núltima',
		"una línea «[node …» dentro de una cadena no abre sección")
	check(TscnValor.iguales(doc.raiz().valor("metadata/nova_borde"), {"a": 1, "b": [1, 2]}), "metadata de varias líneas")
	check(doc.raiz().nombre() == "Raiz" and doc.raiz().ruta() == "." and doc.raiz().tipo() == "Node2D", "raíz")
	check(doc.nodo("Objects/Vecina") != null and doc.nodo("Objects/Vecina").ruta() == "Objects/Vecina", "nodo por ruta")
	check(doc.hijos(".").size() == 2 and doc.hijos("Objects").size() == 1, "hijos directos")
	var con := doc.conexiones_de("Boton")
	check(con.size() == 1 and con[0].atributo("binds") == '[1, "a"]' and con[0].atributo("flags") == "3", "conexión con flags y binds")
	check(doc.conexiones_de("Objects/Vecina").size() == 1, "conexiones_de por el destino")
	check(doc.ext_por_ruta("res://b.png") == "2_b" and doc.ext("2_b").atributo("uid") == "uid://bprueba", "ext_por_ruta y uid")
	var raiz_info := TscnDocumento.leer_raiz("/no/existe.tscn")
	check(raiz_info.is_empty(), "leer_raiz de un archivo que no existe: {}")

	# Renombrar: hijos, conexiones y editable.
	check(doc.renombrar_nodo("Objects", "Objetos") == OK, "renombrar Objects")
	check(doc.nodo("Objetos/Vecina") != null and doc.nodo("Objects/Vecina") == null, "el hijo cuelga del nombre nuevo")
	check(doc.conexiones_de("Objetos/Vecina").size() == 1 and doc.texto().contains('[editable path="Objetos/Vecina"]'),
		"la conexión y el editable siguen al nodo")
	check(doc.renombrar_nodo("Objetos", "Boton") == ERR_ALREADY_EXISTS and not doc.error.is_empty(), "nombre repetido: ERR_ALREADY_EXISTS")
	check(doc.renombrar_nodo("Objetos", "Objects") == OK and doc.texto() == FIXTURE, "renombrar de vuelta deja el texto igual")

	# Quitar un nodo con conexión y editable; deshacer con el bloque.
	var bloque := doc.bloque_nodo("Objects")
	check(bloque.begins_with('[node name="Objects"') and bloque.contains("[connection") and bloque.contains("[editable"),
		"bloque_nodo: el nodo, su hijo, la conexión y el editable")
	doc.quitar_nodo("Objects")
	check(doc.nodo("Objects") == null and doc.nodo("Objects/Vecina") == null and doc.conexiones_de("Boton").is_empty() \
		and not doc.texto().contains("[editable"), "quitar_nodo se lleva hijos, conexión y editable")
	check(TscnDocumento.desde_texto(doc.texto()).secciones.size() == 6 and doc.modificado(), "queda bien formada")
	check(doc.insertar_bloque(bloque, ".", "Boton") == OK and doc.texto() == FIXTURE, "insertar_bloque deshace el borrado byte a byte")
	check(doc.insertar_bloque(bloque, ".") == ERR_ALREADY_EXISTS, "insertar_bloque con el nombre repetido: error")

	# load_steps al añadir recursos.
	var id := doc.anadir_ext("PackedScene", "res://c.tscn")
	check(id == "3_nova" and doc.secciones[0].atributo("load_steps") == "5", "anadir_ext «3_nova» y load_steps=5")
	var inst := doc.anadir_instancia("Casa", id, "Objects", [["position", Vector2(32, 0)]])
	check(inst != null and doc.texto().contains('[node name="Casa" parent="Objects" instance=ExtResource("3_nova")]\nposition = Vector2(32, 0)\n'),
		"anadir_instancia con instance=ExtResource")
	check(TscnDocumento.desde_texto(doc.texto()).nodo("Objects/Casa") != null, "la instancia se relee")
	doc.quitar_nodo("Objects/Casa")
	doc.limpiar_huerfanos()
	check(doc.texto() == FIXTURE, "quitar la instancia + limpiar_huerfanos vuelve al texto de partida")


# --- Cambiar un valor solo cambia esa línea ---------------------------------------------------------

func _cambios_de_una_linea() -> void:
	print("Cambiar un valor solo cambia esa línea")
	var ruta := ProjectSettings.globalize_path("res://_templates/project_base/scenes/maps/emerald_town.tscn")
	var original := FileAccess.get_file_as_string(ruta)
	var doc := TscnDocumento.leer(ruta)
	check(doc.error.is_empty(), "emerald_town.tscn leído")
	var vecina := doc.nodo("Objects/Vecina")
	vecina.poner("range_x", 2)
	check(not doc.modificado(), "poner el mismo valor no marca la sección")
	vecina.poner("range_x", 3)
	check(doc.modificado() and vecina.valor("range_x") == 3, "poner otro valor sí")
	_solo_cambia(original, doc.texto(), ["range_x = 3"], "range_x de Vecina")

	doc = TscnDocumento.leer(ruta)
	var bottom := doc.nodo("Bottom")
	var datos: PackedByteArray = bottom.valor("tile_map_data")
	check(datos.size() > 100, "tile_map_data de Bottom: %d bytes" % datos.size())
	bottom.poner("tile_map_data", datos)
	check(not doc.modificado(), "tile_map_data igual: sin cambios")
	datos[datos.size() - 1] = (datos[datos.size() - 1] + 1) % 256
	bottom.poner("tile_map_data", datos)
	_solo_cambia(original, doc.texto(), ["tile_map_data = " + TscnValor.escribir(datos)], "tile_map_data de Bottom")

	doc = TscnDocumento.leer(ruta)
	var cartel := doc.nodo("Objects/Cartel")
	var msg: String = cartel.valor("message")
	check(msg.count("\n") == 2, "message de Cartel: tres líneas")
	cartel.poner("message", msg.replace("Hecho con", "Hecho a mano con"))
	var esperado := TscnValor.escribir(msg.replace("Hecho con", "Hecho a mano con")).split("\n")[1]
	_solo_cambia(original, doc.texto(), [esperado], "texto de varias líneas de Cartel")

	doc = TscnDocumento.leer(ruta)
	doc.raiz().poner("metadata/nova_borde", {"x": 1})
	var dif := _lineas_distintas(original, doc.texto())
	check(dif.size() == 0 and doc.texto().length() > original.length() \
		and doc.texto().contains('encounter_table = ExtResource("4_r")\nmetadata/nova_borde = {\n"x": 1\n}\n\n[node name="Bottom"'),
		"propiedad nueva: va al final de su sección y lo demás no cambia")
	doc.raiz().quitar("metadata/nova_borde")
	check(doc.texto() == original, "quitarla deja el texto igual")


func _solo_cambia(antes: String, despues: String, lineas: Array, etiqueta: String) -> void:
	var a := antes.split("\n")
	var d := despues.split("\n")
	var distintas := PackedStringArray()
	if a.size() == d.size():
		for i in a.size():
			if a[i] != d[i]:
				distintas.append(d[i])
	check(a.size() == d.size() and distintas == PackedStringArray(lineas),
		"%s: solo cambia esa línea (%d distintas)" % [etiqueta, distintas.size()])


## Líneas de antes que faltan en después (para cambios que añaden líneas).
func _lineas_distintas(antes: String, despues: String) -> PackedStringArray:
	var r := PackedStringArray()
	var d := {}
	for l in despues.split("\n"):
		d[l] = true
	for l in antes.split("\n"):
		if not d.has(l):
			r.append(l)
	return r


# --- Estructura -------------------------------------------------------------------------------

func _estructura() -> void:
	print("Nodos y recursos en emerald_town.tscn")
	var ruta := ProjectSettings.globalize_path("res://_templates/project_base/scenes/maps/emerald_town.tscn")
	var original := FileAccess.get_file_as_string(ruta)
	var doc := TscnDocumento.leer(ruta)

	var id := doc.anadir_ext("Texture2D", "res://graphics/prueba.png")
	check(id == "22_nova" and doc.anadir_ext("Texture2D", "res://graphics/prueba.png") == id, "anadir_ext «22_nova» y reutiliza")
	check(doc.anadir_ext("Script", "res://addons/nova_rpg/rpg_warp.gd") == "14_r", "anadir_ext de una ruta que ya está: su id")
	check(doc.texto().contains('id="21_r"]\n[ext_resource type="Texture2D" path="res://graphics/prueba.png" id="22_nova"]\n\n[sub_resource'),
		"el ext nuevo va pegado a los demás, sin uid")
	var sid := doc.anadir_sub("Resource", [["direction", 1], ["map", "res://scenes/maps/route_1.tscn"], ["offset", 0]])
	check(sid == "Resource_nova1" and doc.sub(sid).valor("map") == "res://scenes/maps/route_1.tscn", "anadir_sub «Resource_nova1»")
	check(doc.secciones.find(doc.sub(sid)) == doc.secciones.find(doc.sub("Resource_1")) + 1, "tras los sub_resource que había")
	doc.limpiar_huerfanos()
	check(doc.ext(id) == null and doc.sub(sid) == null and doc.texto() == original, "limpiar_huerfanos los quita y el texto vuelve a ser el original")

	var n := doc.anadir_nodo("Nueva", "Node2D", "Objects", [["position", Vector2(16, 32)]])
	check(n != null and n.ruta() == "Objects/Nueva" and doc.hijos("Objects")[-1] == n, "anadir_nodo al final de los hijos")
	check(doc.secciones[-1] == n, "tras el último descendiente de Objects (aunque no vayan seguidos)")
	check(doc.anadir_nodo("Nueva", "Node2D", "Objects", []) == null and doc.error.contains("Ya hay"), "nombre repetido: null y error")
	check(doc.anadir_nodo("Mala/Nombre", "Node2D", "Objects", []) == null, "nombre no válido: null")
	check(doc.anadir_nodo("X", "Node2D", "NoExiste", []) == null, "padre que no existe: null")
	var p := doc.anadir_nodo("Primera", "Node2D", "Objects", [], "Objects/Player")
	check(p != null and doc.hijos("Objects")[0] == p, "antes_de: delante del hermano")
	var re := TscnDocumento.desde_texto(doc.texto())
	check(re.error.is_empty() and re.nodo("Objects/Nueva") != null and re.nodo("Objects/Primera") != null \
		and re.nodo("Objects/Nueva").valor("position") == Vector2(16, 32), "los nodos nuevos se releen")
	doc.quitar_nodo("Objects/Nueva")
	doc.quitar_nodo("Objects/Primera")
	check(doc.texto() == original, "quitarlos deja el texto original")

	check(doc.mover_nodo("Objects/Vecina", "Warps") == OK and doc.nodo("Warps/Vecina") != null and doc.nodo("Objects/Vecina") == null,
		"mover_nodo a otro padre")
	check(doc.mover_nodo("Warps/Vecina", "Objects", "Objects/Pescador") == OK and doc.texto() == original,
		"moverlo de vuelta delante de Pescador: texto original")
	check(doc.mover_nodo("Objects", "Objects/Vecina") == ERR_INVALID_PARAMETER, "no se mueve dentro de sí mismo")
	check(doc.mover_nodo("Objects/Vecina", "Objects", "Warps/Warp_pc_door") == ERR_DOES_NOT_EXIST, "antes_de que no es hermano: error")

	check(doc.renombrar_nodo("Warps", "Puertas") == OK and doc.nodo("Puertas/Warp_pc_door") != null, "renombrar Warps")
	check(doc.renombrar_nodo("Puertas", "Warps") == OK and doc.texto() == original, "renombrar de vuelta: texto original")

	var bloque := doc.bloque_nodo("Border")
	doc.quitar_nodo("Border")
	check(doc.nodo("Border/Middle") == null and doc.nodo("Middle") != null, "quitar Border no toca la Middle del mapa")
	check(doc.insertar_bloque(bloque, ".", "Objects") == OK and doc.texto() == original, "deshacer con insertar_bloque: byte a byte")
	check(doc.nodo("Border/Middle") != null and doc.nodo("Border/Middle") != doc.nodo("Middle"), "capas por ruta, no por nombre")

	# Nodo al final del archivo (la última sección no lleva línea en blanco detrás).
	var r2 := TscnDocumento.desde_texto('[gd_scene format=3]\n\n[node name="A" type="Node"]\n')
	r2.anadir_nodo("B", "Node", ".", [])
	check(r2.texto() == '[gd_scene format=3]\n\n[node name="A" type="Node"]\n\n[node name="B" type="Node" parent="."]\n', "nodo al final del archivo")
	r2.quitar_nodo("B")
	check(r2.texto() == '[gd_scene format=3]\n\n[node name="A" type="Node"]\n', "y quitarlo deja el texto igual")
	var r3 := TscnDocumento.desde_texto('[gd_scene format=4]\n\n[node name="A" type="Node" unique_id=5]\n')
	var b3 := r3.anadir_nodo("B", "Node", ".", [])
	check(b3.atributos.has("unique_id") and b3.atributo("unique_id").is_valid_int(), "con unique_id en las escenas que lo usan")
	var r4 := TscnDocumento.desde_texto('[gd_scene format=3]\n\n[node name="A" type="Node"]\n')
	check(r4.anadir_sub("Gradient", []) == "Gradient_nova1" and r4.texto().begins_with('[gd_scene format=3]\n\n[sub_resource type="Gradient" id="Gradient_nova1"]\n\n[node'),
		"anadir_sub sin otros sub: antes del primer nodo")
	check(r4.anadir_ext("Script", "res://s.gd") == "1_nova" and r4.texto().begins_with('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://s.gd" id="1_nova"]\n\n[sub_resource'),
		"anadir_ext sin otros ext: tras gd_scene")


# --- Guardar ----------------------------------------------------------------------------------

func _guardar() -> void:
	print("Guardar")
	var origen := ProjectSettings.globalize_path("res://_templates/project_base/scenes/maps/emerald_town.tscn")
	var ruta := _base.path_join("emerald_town.tscn")
	DirAccess.copy_absolute(origen, ruta)
	var bytes := FileAccess.get_file_as_bytes(ruta)
	var doc := TscnDocumento.leer(ruta)
	check(doc.ruta_abs == ruta and doc.fecha_mod > 0 and not doc.cambio_en_disco(), "leído: fecha y sin cambios en disco")
	check(doc.guardar() == OK and FileAccess.get_file_as_bytes(ruta) == bytes, "guardar sin cambios: mismo archivo")
	check(not FileAccess.file_exists(ruta + ".tmp"), "no queda el .tmp")
	doc.raiz().poner("map_name", "Pueblo Raíz")
	check(doc.guardar() == OK and not doc.modificado() and not doc.cambio_en_disco(), "guardar con cambios: ya no está modificado")
	check(TscnDocumento.leer(ruta).raiz().valor("map_name") == "Pueblo Raíz", "el cambio está en disco")
	check(doc.texto() == FileAccess.get_file_as_string(ruta), "texto() = archivo tras guardar")

	doc.raiz().poner_crudo("map_name", '"sin cerrar')
	var antes := FileAccess.get_file_as_bytes(ruta)
	check(doc.guardar() == ERR_INVALID_DATA and not doc.error.is_empty(), "texto que no se relee igual: ERR_INVALID_DATA")
	check(FileAccess.get_file_as_bytes(ruta) == antes and not FileAccess.file_exists(ruta + ".tmp"), "… y no escribe nada")
	doc.raiz().poner("map_name", "Pueblo Raíz")

	var f := FileAccess.open(ruta, FileAccess.READ_WRITE)
	f.seek_end()
	f.store_string("\n")
	f.close()
	check(doc.cambio_en_disco(), "cambio_en_disco tras cambiarlo por fuera")

	var otra := _base.path_join("copia.tscn")
	check(doc.guardar(otra) == OK and doc.ruta_abs == otra and not doc.cambio_en_disco(), "guardar en otra ruta")

	var no := TscnDocumento.leer(_base.path_join("no_existe.tscn"))
	check(no != null and not no.error.is_empty() and no.secciones.is_empty(), "leer un archivo que no existe: error, no null")
	var malo := TscnDocumento.desde_texto("hola\n")
	check(malo != null and not malo.error.is_empty(), "desde_texto de algo que no es escena: error")
	check(TscnDocumento.desde_texto("").guardar() == ERR_FILE_NOT_FOUND, "guardar sin ruta: ERR_FILE_NOT_FOUND")

	var info := TscnDocumento.leer_raiz(ruta)
	check(info == {"nombre": "EmeraldTown", "tipo": "Node2D", "script": "res://scripts/maps/map_test.gd", "instancia": ""},
		"leer_raiz: %s" % info)
	var tres := ProjectSettings.globalize_path("res://_templates/project_base/data/tilesets/permissions.tres")
	check(TscnDocumento.leer_raiz(tres).is_empty() and not TscnDocumento.leer(tres).es_escena(), "leer_raiz de un .tres: {}")


# --- Godot carga las escenas reescritas -----------------------------------------------------------

func _godot_carga() -> void:
	print("Godot carga las escenas reescritas")
	var manager := NovaProjectManager.new()
	check(manager.create_project(_base, "Escenas") == OK, "proyecto temporal creado desde la plantilla")
	var proj := manager.project_path
	var mapas_dir := proj.path_join("scenes/maps")
	var mapas: Array = []
	for f in DirAccess.get_files_at(mapas_dir):
		if not f.ends_with(".tscn"):
			continue
		var ruta := mapas_dir.path_join(f)
		var doc := TscnDocumento.leer(ruta)
		if not doc.error.is_empty() or doc.texto().to_utf8_buffer() != FileAccess.get_file_as_bytes(ruta):
			check(false, "%s se lee igual en el proyecto" % f)
			continue
		var m := {"ruta": "res://scenes/maps/" + f, "celdas": {}}
		var r := doc.raiz()
		r.poner("metadata/nova_prueba", 7)
		if r.tiene("map_name"):
			r.poner("map_name", "Probado " + f.get_basename())
			m["nombre"] = "Probado " + f.get_basename()
		doc.anadir_nodo("NovaPrueba", "Node2D", ".", [["position", Vector2(16, 32)]])
		for capa in ["Bottom", "Middle", "Border/Middle", "Permissions"]:
			var s := doc.nodo(capa)
			if s != null and s.tiene("tile_map_data"):
				var datos: PackedByteArray = s.valor("tile_map_data")
				s.poner("tile_map_data", datos)
				m["celdas"][capa] = _celdas_usadas(datos)
		var err := doc.guardar()
		check(err == OK, "%s reescrito (%s)" % [f, doc.error])
		mapas.append(m)
	check(mapas.size() >= 6, "%d mapas reescritos" % mapas.size())

	var f := FileAccess.open(proj.path_join("probe.gd"), FileAccess.WRITE)
	f.store_string(PROBE % var_to_str(mapas))
	f.close()
	f = FileAccess.open(proj.path_join("probe.tscn"), FileAccess.WRITE)
	f.store_string('[gd_scene format=3]\n\n[ext_resource type="Script" path="res://probe.gd" id="1"]\n\n[node name="Probe" type="Node"]\nscript = ExtResource("1")\n')
	f.close()
	var exe := OS.get_executable_path()
	var out: Array = []
	OS.execute("timeout", ["300", exe, "--headless", "--import", "--path", proj], out, true)
	out = []
	var code := OS.execute("timeout", ["120", exe, "--headless", "--path", proj, "res://probe.tscn"], out, true)
	var log_text := "".join(out)
	check(code == 0 and "PROBE OK" in log_text, "Godot carga los %d mapas reescritos: metadata, nodo nuevo, map_name y celdas (código %d)" % [mapas.size(), code])
	check(not "Parse Error" in log_text, "sin errores de análisis de escenas")
	if code != 0 or not "PROBE OK" in log_text:
		print(log_text.right(3000))


## Casillas distintas de un tile_map_data (2 bytes de formato y 12 por celda: x, y, fuente,
## atlas x, atlas y, alternativa; la última de una casilla manda y fuente 0xFFFF = vacía).
func _celdas_usadas(datos: PackedByteArray) -> int:
	var celdas := {}
	for o in range(2, datos.size() - 11, 12):
		var clave := Vector2i(datos.decode_s16(o), datos.decode_s16(o + 2))
		if datos.decode_u16(o + 4) == 0xFFFF:
			celdas.erase(clave)
		else:
			celdas[clave] = true
	return celdas.size()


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
