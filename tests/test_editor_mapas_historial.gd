## Prueba del historial del editor de mapas (paquete 0C; CONTRATOS.md, sección 5): `Comando`,
## `Historial`, `CmdPintar` y `CmdGrupo`.
##
## Comprueba hacer / deshacer / rehacer, la fusión de trazos (abrir_fusion / cerrar_fusion), el
## tope de entradas, la marca de guardado (y las llamadas a `mapa.marcar_sucio`), `ir_a`, la señal
## `cambiado` y la regla de oro: hacer + deshacer deja el mapa igual, y deshacer + hacer lo deja
## como el primer hacer. Casi todo corre contra un doble de `MapaDoc` (una subclase en memoria);
## si ya están `MapaDoc` y `ProyectoMapas` de verdad (0E y 0D), repite la regla de oro con
## `doc.texto()` tras `guardar` sobre un mapa de la plantilla (si no, «SALTADA»).
##
## Se lanza con:
##   timeout 900 godot --headless --path . res://tests/test_editor_mapas_historial.tscn
extends Node

const VACIA := Vector4i(-1, -1, -1, -1)

var failures: int = 0
var _base: String = ""


## Doble de MapaDoc: celdas en un diccionario, sin escena ni archivos.
class MapaDoble extends MapaDoc:
	var d_celdas: Dictionary = {}          # {capa: {Vector2i: Vector4i}}
	var d_sucio: bool = false
	var d_marcas: Array[bool] = []         # cada llamada a marcar_sucio
	var d_llamadas_poner: int = 0

	func celda(capa_ruta: String, c: Vector2i) -> Vector4i:
		var capa_d: Dictionary = d_celdas.get(capa_ruta, {})
		return capa_d.get(c, Vector4i(-1, -1, -1, -1))

	func poner_celdas(capa_ruta: String, celdas: Dictionary) -> void:
		d_llamadas_poner += 1
		var capa_d: Dictionary = d_celdas.get(capa_ruta, {})
		for c in celdas:
			if celdas[c] == Vector4i(-1, -1, -1, -1):
				capa_d.erase(c)
			else:
				capa_d[c] = celdas[c]
		if capa_d.is_empty():
			d_celdas.erase(capa_ruta)
		else:
			d_celdas[capa_ruta] = capa_d

	func sucio() -> bool:
		return d_sucio

	func marcar_sucio(s: bool) -> void:
		d_sucio = s
		d_marcas.append(s)

	## Texto estable del contenido (hace de `doc.texto()` tras guardar).
	func texto_doble() -> String:
		var lineas := PackedStringArray()
		var capas_ord: Array = d_celdas.keys()
		capas_ord.sort()
		for capa_ruta in capas_ord:
			var capa_d: Dictionary = d_celdas[capa_ruta]
			var claves: Array = capa_d.keys()
			claves.sort()
			for c in claves:
				lineas.append("%s %s %s" % [capa_ruta, c, capa_d[c]])
		return "\n".join(lineas)


## Comando de prueba que apunta en una lista el orden en que se hace y se deshace.
class CmdApunte extends Comando:
	var etiqueta: String
	var registro: Array[String]
	var otros: PackedStringArray = PackedStringArray()
	var es_vacio: bool = false

	func _init(e: String, r: Array[String]) -> void:
		etiqueta = e
		registro = r

	func hacer(_mapa: MapaDoc) -> void:
		registro.append("+" + etiqueta)

	func deshacer(_mapa: MapaDoc) -> void:
		registro.append("-" + etiqueta)

	func nombre() -> String:
		return etiqueta

	func otros_mapas() -> PackedStringArray:
		return otros

	func vacio() -> bool:
		return es_vacio


## Comando que se fusiona con cualquiera de su id (para probar que el historial respeta el id).
class CmdFusionable extends Comando:
	var veces: int = 1

	func _init(id_cmd: int) -> void:
		id = id_cmd

	func nombre() -> String:
		return "Fusionable x%d" % veces

	func fusionar(otro: Comando) -> bool:
		if otro is CmdFusionable:
			veces += (otro as CmdFusionable).veces
			return true
		return false


func _ready() -> void:
	print("== Historial del editor de mapas (0C)")
	_probar_comando_base()
	_probar_cmd_pintar()
	_probar_cmd_pintar_fusion()
	_probar_cmd_grupo()
	_probar_hacer_deshacer_rehacer()
	_probar_fusion_historial()
	_probar_tope()
	_probar_marca_guardado()
	_probar_ir_a()
	_probar_senales()
	_probar_limpiar()
	_probar_secuencia_aleatoria()
	_probar_mapa_real()
	_terminar()


func check(cond: bool, etiqueta: String) -> void:
	if cond:
		print("  OK   " + etiqueta)
	else:
		print("  FAIL " + etiqueta)
		failures += 1


func _pintar(mapa: MapaDoc, capa: String, celdas: Dictionary, etiqueta: String = "Pintar") -> CmdPintar:
	return CmdPintar.desde_mapa(mapa, capa, celdas, etiqueta)


func _celda(n: int) -> Vector4i:
	return Vector4i(0, n, 0, 0)


# --- Comando ---------------------------------------------------------------------------------

func _probar_comando_base() -> void:
	print("-- Comando base")
	var c := Comando.new()
	check(c.id == Comando.Id.NINGUNO and Comando.Id.NINGUNO == 0, "id por defecto NINGUNO (0)")
	check(not c.fusionar(Comando.new()), "fusionar por defecto: false")
	check(c.otros_mapas().is_empty(), "otros_mapas por defecto: ninguno")
	check(not c.vacio(), "vacio por defecto: false")
	check(not c.nombre().is_empty(), "nombre por defecto no vacío")
	check(Comando.Id.PINTAR != Comando.Id.BORDE and Comando.Id.size() == 6, "enum Id con los 6 valores")


# --- CmdPintar -------------------------------------------------------------------------------

func _probar_cmd_pintar() -> void:
	print("-- CmdPintar")
	var m := MapaDoble.new()
	m.poner_celdas("Middle", {Vector2i(0, 0): _celda(1), Vector2i(1, 0): _celda(2)})
	var antes := m.texto_doble()
	var cmd := _pintar(m, "Middle", {
		Vector2i(0, 0): _celda(1),       # no cambia: no se guarda
		Vector2i(1, 0): _celda(5),
		Vector2i(2, 0): _celda(6),
		Vector2i(-1, -1): _celda(7),     # borde: casillas negativas
	})
	check(cmd.id == Comando.Id.PINTAR, "id = PINTAR")
	check(cmd.casillas() == 3, "desde_mapa no guarda las casillas que no cambian (3)")
	check(cmd.nombre() == "Pintar 3 casillas", "nombre «Pintar 3 casillas» (%s)" % cmd.nombre())
	var cambios_middle: Dictionary = cmd.cambios["Middle"]
	check(cambios_middle[Vector2i(1, 0)] == [_celda(2), _celda(5)], "guarda [antes, después]")
	check(cambios_middle[Vector2i(2, 0)][0] == VACIA, "antes de una casilla vacía = VACIA")
	check(m.texto_doble() == antes, "desde_mapa no cambia el mapa")

	cmd.hacer(m)
	var hecho := m.texto_doble()
	check(m.celda("Middle", Vector2i(1, 0)) == _celda(5) and m.celda("Middle", Vector2i(-1, -1)) == _celda(7), "hacer pinta")
	cmd.deshacer(m)
	check(m.texto_doble() == antes, "regla de oro: hacer + deshacer deja el mapa igual")
	cmd.hacer(m)
	check(m.texto_doble() == hecho, "regla de oro: deshacer + hacer = primer hacer")

	var uno := _pintar(m, "Permissions", {Vector2i(3, 3): Vector4i(0, 1, 3, 0)}, "Colisión")
	check(uno.nombre() == "Colisión 1 casilla", "singular y etiqueta propia (%s)" % uno.nombre())
	var nada := _pintar(m, "Middle", {Vector2i(1, 0): _celda(5)})
	check(nada.vacio() and nada.casillas() == 0, "sin cambios: vacio()")
	check(CmdPintar.new().vacio(), "CmdPintar nuevo: vacío")

	# Varias capas (Permissions es una capa más): una llamada a poner_celdas por capa.
	var multi := CmdPintar.new()
	multi.anadir("Bottom", Vector2i(0, 0), m.celda("Bottom", Vector2i(0, 0)), _celda(8))
	multi.anadir("Permissions", Vector2i(0, 0), m.celda("Permissions", Vector2i(0, 0)), Vector4i(0, 1, 3, 0))
	multi.anadir("Border/Middle", Vector2i(0, 1), VACIA, _celda(9))
	var antes_multi := m.texto_doble()
	var llamadas := m.d_llamadas_poner
	multi.hacer(m)
	check(m.d_llamadas_poner - llamadas == 3, "una llamada a poner_celdas por capa")
	check(m.celda("Permissions", Vector2i(0, 0)) == Vector4i(0, 1, 3, 0), "pinta Permissions")
	multi.deshacer(m)
	check(m.texto_doble() == antes_multi, "regla de oro con varias capas")
	multi.anadir("Bottom", Vector2i(0, 0), _celda(8), VACIA)
	check(multi.casillas() == 2 and not multi.cambios.has("Bottom"), "anadir que vuelve al «antes» quita la casilla (y la capa vacía)")


func _probar_cmd_pintar_fusion() -> void:
	print("-- CmdPintar.fusionar")
	var m := MapaDoble.new()
	m.poner_celdas("Middle", {Vector2i(0, 0): _celda(1)})
	var antes := m.texto_doble()
	var a := _pintar(m, "Middle", {Vector2i(0, 0): _celda(2), Vector2i(1, 0): _celda(2)})
	a.hacer(m)
	var b := _pintar(m, "Middle", {Vector2i(0, 0): _celda(3), Vector2i(2, 0): _celda(3)})
	b.hacer(m)
	var c := _pintar(m, "Middle", {Vector2i(1, 0): VACIA})   # vuelve a su estado de antes del trazo
	c.hacer(m)
	var final := m.texto_doble()
	check(a.fusionar(b), "fusiona otro CmdPintar")
	check(a.fusionar(c), "fusiona otro más")
	check(a.cambios["Middle"][Vector2i(0, 0)] == [_celda(1), _celda(3)], "conserva el «antes» más viejo y el «después» más nuevo")
	check(not a.cambios["Middle"].has(Vector2i(1, 0)), "la casilla que volvió a su estado original se quita")
	check(a.casillas() == 2, "2 casillas tras fusionar")
	check(not a.fusionar(CmdFusionable.new(Comando.Id.PINTAR)), "no fusiona un comando de otra clase")
	a.deshacer(m)
	check(m.texto_doble() == antes, "deshacer el fusionado deja el mapa como antes del trazo")
	a.hacer(m)
	check(m.texto_doble() == final, "rehacer el fusionado = estado final del trazo")


# --- CmdGrupo --------------------------------------------------------------------------------

func _probar_cmd_grupo() -> void:
	print("-- CmdGrupo")
	var registro: Array[String] = []
	var x := CmdApunte.new("A", registro)
	var y := CmdApunte.new("B", registro)
	var z := CmdApunte.new("C", registro)
	x.otros = PackedStringArray(["res://m1.tscn"])
	y.otros = PackedStringArray(["res://m1.tscn", "res://m2.tscn"])
	var vacio := CmdApunte.new("V", registro)
	vacio.es_vacio = true
	var lista: Array[Comando] = [x, y, vacio, z]
	var g := CmdGrupo.de(lista, "Pegar")
	check(g.comandos.size() == 3, "de() descarta los vacíos")
	lista.clear()
	check(g.comandos.size() == 3, "de() copia la lista")
	check(g.id == Comando.Id.NINGUNO and not g.fusionar(CmdGrupo.new()), "no se fusiona")
	check(g.nombre() == "Pegar", "nombre = etiqueta")
	check(g.otros_mapas() == PackedStringArray(["res://m1.tscn", "res://m2.tscn"]), "otros_mapas une sin repetir")
	g.hacer(null)
	check(registro == ["+A", "+B", "+C"], "hacer en orden (%s)" % [registro])
	registro.clear()
	g.deshacer(null)
	check(registro == ["-C", "-B", "-A"], "deshacer en orden inverso (%s)" % [registro])
	check(not g.vacio(), "con comandos: no vacío")
	var vacios: Array[Comando] = [vacio]
	check(CmdGrupo.de(vacios, "x").vacio() and CmdGrupo.new().vacio(), "sin comandos: vacío")
	var solo: Array[Comando] = [x]
	check(CmdGrupo.de(solo, "").nombre() == "A", "sin etiqueta y con uno: su nombre")

	# Regla de oro con comandos de verdad que tocan las mismas casillas.
	var m := MapaDoble.new()
	m.poner_celdas("Middle", {Vector2i(0, 0): _celda(1)})
	var antes := m.texto_doble()
	var p1 := _pintar(m, "Middle", {Vector2i(0, 0): _celda(2)})
	p1.hacer(m)
	var p2 := _pintar(m, "Middle", {Vector2i(0, 0): _celda(3), Vector2i(1, 1): _celda(3)})
	p2.hacer(m)
	var hecho := m.texto_doble()
	p2.deshacer(m)
	p1.deshacer(m)
	var pintas: Array[Comando] = [p1, p2]
	var gp := CmdGrupo.de(pintas, "Plugin")
	gp.hacer(m)
	check(m.texto_doble() == hecho, "grupo hacer = sus comandos en orden")
	gp.deshacer(m)
	check(m.texto_doble() == antes, "regla de oro: grupo hacer + deshacer")
	gp.hacer(m)
	check(m.texto_doble() == hecho, "regla de oro: grupo deshacer + hacer")


# --- Historial -------------------------------------------------------------------------------

func _probar_hacer_deshacer_rehacer() -> void:
	print("-- Historial: hacer, deshacer, rehacer")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	check(h.mapa == m and h.tope == 200, "mapa y tope 200 por defecto")
	check(not h.puede_deshacer() and not h.puede_rehacer() and h.indice() == 0, "vacío al empezar")
	check(not h.deshacer() and not h.rehacer(), "deshacer / rehacer sin nada: false")
	var s0 := m.texto_doble()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	var s1 := m.texto_doble()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(2), Vector2i(1, 0): _celda(2)}, "Rellenar"))
	var s2 := m.texto_doble()
	check(s1 != s0 and s2 != s1, "ejecutar aplica el comando")
	check(h.indice() == 2 and h.entradas() == PackedStringArray(["Pintar 1 casilla", "Rellenar 2 casillas"]), "entradas de la más vieja a la más nueva")
	check(h.puede_deshacer() and not h.puede_rehacer(), "puede deshacer, no rehacer")
	check(h.deshacer() and m.texto_doble() == s1 and h.indice() == 1, "deshacer vuelve al estado 1")
	check(h.deshacer() and m.texto_doble() == s0 and h.indice() == 0, "deshacer vuelve al estado 0")
	check(not h.deshacer(), "nada más que deshacer")
	check(h.puede_rehacer() and h.rehacer() and m.texto_doble() == s1, "rehacer al estado 1")
	check(h.rehacer() and m.texto_doble() == s2 and not h.rehacer(), "rehacer al estado 2 y nada más")
	check(h.entradas().size() == 2, "deshacer y rehacer no cambian las entradas")

	h.deshacer()
	h.ejecutar(_pintar(m, "Top", {Vector2i(5, 5): _celda(9)}))
	check(h.indice() == 2 and h.entradas().size() == 2 and not h.puede_rehacer(), "apilar descarta lo que se podía rehacer")
	check(h.entradas()[1] == "Pintar 1 casilla", "la entrada nueva sustituye a la descartada")

	var antes := m.texto_doble()
	h.ejecutar(_pintar(m, "Top", {Vector2i(5, 5): _celda(9)}))
	check(h.indice() == 2 and m.texto_doble() == antes, "un comando vacío no se apila")

	# apilar_hecho: no llama a hacer.
	var registro: Array[String] = []
	var ap := CmdApunte.new("Vivo", registro)
	h.apilar_hecho(ap)
	check(registro.is_empty() and h.indice() == 3, "apilar_hecho apila sin hacer")
	h.deshacer()
	check(registro == ["-Vivo"], "y se deshace como los demás")
	h.rehacer()
	check(registro == ["-Vivo", "+Vivo"], "y se rehace")
	var vacio := CmdApunte.new("V", registro)
	vacio.es_vacio = true
	h.apilar_hecho(vacio)
	h.ejecutar(vacio)
	check(h.indice() == 3 and registro.size() == 2, "apilar_hecho / ejecutar ignoran los vacíos (ni hacer)")


func _probar_fusion_historial() -> void:
	print("-- Historial: fusión")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	# Sin abrir_fusion no se funde nada.
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	h.ejecutar(_pintar(m, "Middle", {Vector2i(1, 0): _celda(1)}))
	check(h.indice() == 2, "sin fusión abierta, una entrada por comando")
	var antes_trazo := m.texto_doble()

	# Un trazo: los toques se funden en una entrada, pero no con la de antes de pulsar.
	h.abrir_fusion()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(2)}))
	h.ejecutar(_pintar(m, "Middle", {Vector2i(2, 0): _celda(2)}))
	h.apilar_hecho(_hecho(m, _pintar(m, "Middle", {Vector2i(3, 0): _celda(2), Vector2i(0, 0): _celda(4)})))
	h.cerrar_fusion()
	var tras_trazo := m.texto_doble()
	check(h.indice() == 3 and h.entradas().size() == 3, "el trazo es una sola entrada (no se funde con la anterior)")
	check(h.entradas()[2] == "Pintar 3 casillas", "la entrada fundida cuenta sus casillas (%s)" % h.entradas()[2])
	h.deshacer()
	check(m.texto_doble() == antes_trazo, "deshacer el trazo entero de una vez")
	h.rehacer()
	check(m.texto_doble() == tras_trazo, "rehacer el trazo entero")

	# Tras cerrar, lo siguiente es otra entrada.
	h.ejecutar(_pintar(m, "Middle", {Vector2i(9, 9): _celda(1)}))
	check(h.indice() == 4, "tras cerrar_fusion, entrada nueva")

	# Ids distintos o NINGUNO no se funden.
	h.abrir_fusion()
	h.ejecutar(CmdFusionable.new(Comando.Id.BORDE))
	h.ejecutar(CmdFusionable.new(Comando.Id.BORDE))
	check(h.indice() == 5 and h.entradas()[4] == "Fusionable x2", "mismo id != 0: se funden")
	h.ejecutar(CmdFusionable.new(Comando.Id.PROPIEDAD))
	check(h.indice() == 6, "id distinto: entrada nueva")
	h.ejecutar(CmdFusionable.new(Comando.Id.PROPIEDAD))
	check(h.indice() == 6 and h.entradas()[5] == "Fusionable x2", "y se funde con el último de su id")
	h.ejecutar(CmdFusionable.new(Comando.Id.NINGUNO))
	h.ejecutar(CmdFusionable.new(Comando.Id.NINGUNO))
	check(h.indice() == 8, "id NINGUNO: nunca se funde")
	h.cerrar_fusion()

	# Deshacer en medio de un trazo corta la fusión.
	h.abrir_fusion()
	h.ejecutar(CmdFusionable.new(Comando.Id.BORDE))
	h.deshacer()
	h.ejecutar(CmdFusionable.new(Comando.Id.BORDE))
	h.ejecutar(CmdFusionable.new(Comando.Id.BORDE))
	check(h.indice() == 9 and h.entradas().size() == 9 and h.entradas()[8] == "Fusionable x2", "deshacer corta la fusión; lo de después se funde aparte")
	h.cerrar_fusion()

	# Un comando que rechaza fusionar (fusionar = false) va en su propia entrada.
	h.abrir_fusion()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(7, 7): _celda(1)}))
	h.ejecutar(CmdFusionable.new(Comando.Id.PINTAR))
	check(h.indice() == 11, "si fusionar devuelve false, entrada nueva")
	h.cerrar_fusion()


func _hecho(m: MapaDoc, c: Comando) -> Comando:
	c.hacer(m)
	return c


func _probar_tope() -> void:
	print("-- Historial: tope")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	h.tope = 3
	var estados: Array[String] = [m.texto_doble()]
	for i in 5:
		h.ejecutar(_pintar(m, "Middle", {Vector2i(i, 0): _celda(i + 1)}))
		estados.append(m.texto_doble())
	check(h.entradas().size() == 3 and h.indice() == 3, "solo quedan 3 entradas")
	check(h.sucio(), "el guardado (estado inicial) se descartó: sucio")
	while h.deshacer():
		pass
	check(m.texto_doble() == estados[2], "deshacer todo llega al estado más viejo que queda")
	check(h.sucio(), "y sigue sucio (el guardado ya no se alcanza)")
	h.ir_a(3)
	check(m.texto_doble() == estados[5], "ir_a(3) = estado final")
	h.marcar_guardado()
	check(not h.sucio(), "marcar_guardado lo arregla")
	h.tope = 1
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 5): _celda(1)}))
	check(h.entradas().size() == 1 and h.sucio(), "bajar el tope recorta al apilar")


func _probar_marca_guardado() -> void:
	print("-- Historial: marca de guardado")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	check(not h.sucio(), "recién abierto: limpio")
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	check(h.sucio() and m.d_sucio and m.d_marcas == [true], "tras ejecutar: sucio (marcar_sucio(true))")
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(2)}))
	check(m.d_marcas == [true], "marcar_sucio solo cuando cambia")
	h.deshacer()
	h.deshacer()
	check(not h.sucio() and not m.d_sucio and m.d_marcas == [true, false], "deshacer hasta el guardado: limpio")
	h.rehacer()
	h.marcar_guardado()
	check(not h.sucio() and m.d_marcas == [true, false, true, false], "marcar_guardado en el 1")
	h.deshacer()
	check(h.sucio(), "deshacer desde el guardado: sucio")
	h.rehacer()
	check(not h.sucio(), "volver al guardado: limpio")
	h.rehacer()
	check(h.sucio() and h.indice() == 2, "rehacer más allá: sucio")
	h.deshacer()
	check(not h.sucio(), "y de vuelta: limpio")

	# El guardado está por delante y se descarta al apilar otro: ya no se alcanza.
	h.deshacer()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(4, 4): _celda(4)}))
	check(h.sucio(), "nuevo comando tras deshacer el guardado: sucio")
	h.deshacer()
	check(h.sucio() and h.indice() == 0, "el guardado (descartado) ya no se alcanza: sucio en 0")
	h.rehacer()
	check(h.sucio(), "ni en 1")

	# Guardar en medio de un trazo: lo de después va en otra entrada (el guardado no se pierde).
	var m2 := MapaDoble.new()
	var h2 := Historial.new(m2)
	h2.abrir_fusion()
	h2.ejecutar(_pintar(m2, "Middle", {Vector2i(0, 0): _celda(1)}))
	h2.marcar_guardado()
	h2.ejecutar(_pintar(m2, "Middle", {Vector2i(1, 0): _celda(1)}))
	h2.cerrar_fusion()
	check(h2.indice() == 2 and h2.sucio(), "marcar_guardado corta la fusión")
	h2.deshacer()
	check(not h2.sucio(), "y el punto guardado sigue alcanzable")


func _probar_ir_a() -> void:
	print("-- Historial: ir_a")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	var estados: Array[String] = [m.texto_doble()]
	for i in 6:
		h.ejecutar(_pintar(m, "Middle", {Vector2i(i % 3, 0): _celda(i + 1)}))
		estados.append(m.texto_doble())
	var veces := [0]
	h.cambiado.connect(func() -> void: veces[0] += 1)
	h.ir_a(0)
	check(m.texto_doble() == estados[0] and h.indice() == 0, "ir_a(0) = estado inicial")
	check(veces[0] == 1, "una sola señal cambiado por ir_a")
	check(not h.sucio(), "en 0, limpio")
	h.ir_a(4)
	check(m.texto_doble() == estados[4] and h.indice() == 4, "ir_a(4) rehace hasta el 4")
	h.ir_a(2)
	check(m.texto_doble() == estados[2] and h.indice() == 2, "ir_a(2) deshace hasta el 2")
	h.ir_a(6)
	check(m.texto_doble() == estados[6] and not h.puede_rehacer(), "ir_a(6) = final")
	h.ir_a(6)
	check(m.texto_doble() == estados[6] and veces[0] == 5, "ir_a al mismo índice no cambia nada (pero avisa)")
	check(h.entradas().size() == 6, "ir_a no cambia las entradas")


func _probar_senales() -> void:
	print("-- Historial: señal cambiado")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	var veces := [0]
	h.cambiado.connect(func() -> void: veces[0] += 1)
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	check(veces[0] == 1, "ejecutar emite")
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	check(veces[0] == 1, "un comando vacío no emite")
	h.abrir_fusion()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(1, 0): _celda(1)}))
	h.ejecutar(_pintar(m, "Middle", {Vector2i(2, 0): _celda(1)}))
	h.cerrar_fusion()
	check(veces[0] == 3, "fusionar también emite (una por comando)")
	h.apilar_hecho(_hecho(m, _pintar(m, "Middle", {Vector2i(3, 0): _celda(1)})))
	check(veces[0] == 4, "apilar_hecho emite")
	h.deshacer()
	check(veces[0] == 5, "deshacer emite")
	h.rehacer()
	check(veces[0] == 6, "rehacer emite")
	h.rehacer()
	h.deshacer()
	h.deshacer()
	h.deshacer()
	h.deshacer()
	check(veces[0] == 9, "deshacer / rehacer sin nada no emiten")
	h.marcar_guardado()
	check(veces[0] == 10, "marcar_guardado emite")
	h.ir_a(1)
	check(veces[0] == 11, "ir_a emite")
	h.limpiar()
	check(veces[0] == 12, "limpiar emite")
	var estado := [false]
	var mirar := func() -> void: estado[0] = h.indice() == 1 and h.puede_deshacer()
	h.cambiado.connect(mirar)
	h.ejecutar(_pintar(m, "Middle", {Vector2i(8, 8): _celda(1)}))
	check(estado[0], "la señal llega con el estado ya cambiado")
	h.cambiado.disconnect(mirar)   # la lambda guarda h: sin esto, h no se libera


func _probar_limpiar() -> void:
	print("-- Historial: limpiar")
	var m := MapaDoble.new()
	var h := Historial.new(m)
	h.ejecutar(_pintar(m, "Middle", {Vector2i(0, 0): _celda(1)}))
	h.marcar_guardado()
	h.ejecutar(_pintar(m, "Middle", {Vector2i(1, 0): _celda(1)}))
	h.deshacer()
	var estado := m.texto_doble()
	h.limpiar()
	check(h.indice() == 0 and h.entradas().is_empty() and not h.puede_deshacer() and not h.puede_rehacer(), "limpiar vacía la pila")
	check(m.texto_doble() == estado, "limpiar no toca el mapa")
	check(not h.sucio(), "estaba en el guardado: sigue limpio")
	h.ejecutar(_pintar(m, "Middle", {Vector2i(2, 0): _celda(1)}))
	h.limpiar()
	check(h.sucio() and m.d_sucio, "estaba sucio: sigue sucio tras limpiar")
	h.ejecutar(_pintar(m, "Middle", {Vector2i(3, 0): _celda(1)}))
	h.deshacer()
	check(h.sucio(), "el guardado no se alcanza tras limpiar sucio")
	h.marcar_guardado()
	check(not h.sucio() and not m.d_sucio, "hasta el próximo guardado")


## Muchas operaciones al azar (semilla fija): deshacer todo vuelve al inicio y rehacer todo, al final.
func _probar_secuencia_aleatoria() -> void:
	print("-- Historial: secuencia al azar")
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var m := MapaDoble.new()
	var h := Historial.new(m)
	h.tope = 1000
	var inicial := m.texto_doble()
	var capas := ["Bottom", "Middle", "Top", "Permissions"]
	var bien := true
	for paso in 400:
		var op := rng.randi_range(0, 9)
		if op < 5:
			var celdas := {}
			for k in rng.randi_range(1, 6):
				var c := Vector2i(rng.randi_range(-2, 6), rng.randi_range(-2, 6))
				celdas[c] = VACIA if rng.randf() < 0.2 else _celda(rng.randi_range(0, 4))
			var cmd := _pintar(m, capas[rng.randi_range(0, 3)], celdas)
			if rng.randf() < 0.3:
				h.apilar_hecho(_hecho(m, cmd))
			else:
				h.ejecutar(cmd)
		elif op == 5:
			h.abrir_fusion()
		elif op == 6:
			h.cerrar_fusion()
		elif op == 7:
			# Hacer + deshacer de un comando suelto deja el mapa igual.
			var antes := m.texto_doble()
			var cmd2 := _pintar(m, capas[rng.randi_range(0, 3)], {Vector2i(rng.randi_range(0, 4), 0): _celda(rng.randi_range(0, 4))})
			cmd2.hacer(m)
			cmd2.deshacer(m)
			bien = bien and m.texto_doble() == antes
		elif op == 8:
			h.deshacer()
		else:
			h.rehacer()
	check(bien, "regla de oro en cada comando suelto de la secuencia")
	var final_hecho := m.texto_doble()
	var n := h.indice()
	h.ir_a(0)
	var vuelta_inicio := m.texto_doble() == inicial
	h.ir_a(h.entradas().size())
	var tope_final := m.texto_doble()
	h.ir_a(n)
	check(vuelta_inicio, "deshacer todo (%d entradas) deja el mapa como al principio" % h.entradas().size())
	check(m.texto_doble() == final_hecho, "volver al índice de antes deja el mismo estado")
	h.ir_a(0)
	h.ir_a(h.entradas().size())
	check(m.texto_doble() == tope_final, "deshacer todo + rehacer todo deja el mismo final")


# --- MapaDoc de verdad (0E + 0D) ---------------------------------------------------------------

func _clase_global(nombre: String) -> String:
	for c in ProjectSettings.get_global_class_list():
		if c["class"] == nombre:
			return c["path"]
	return ""


## Regla de oro con `doc.texto()` tras `guardar` sobre el route_1 de la plantilla.
func _probar_mapa_real() -> void:
	print("-- Regla de oro con MapaDoc y ProyectoMapas de verdad")
	var ruta_mapa := _clase_global("MapaDoc")
	var ruta_proyecto := _clase_global("ProyectoMapas")
	if not ruta_mapa.begins_with("res://main/Tool/editor_mapas/nucleo/mapa/") or ruta_proyecto.is_empty():
		print("  SALTADA faltan MapaDoc (0E) o ProyectoMapas (0D) de verdad")
		return
	_base = OS.get_temp_dir().path_join("nova_editor_mapas_historial_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var gestor := NovaProjectManager.new()
	var err := gestor.create_project(_base, "Historial")
	check(err == OK, "proyecto temporal creado")
	if err != OK:
		return
	var proyecto: Variant = load(ruta_proyecto).abrir(gestor.project_path)
	if not String(proyecto.error).is_empty():
		check(false, "ProyectoMapas.abrir: " + String(proyecto.error))
		return
	# Variant: así compila también contra un MapaDoc a medias (sin `doc`).
	var mapa: Variant = load(ruta_mapa).abrir("res://scenes/maps/route_1.tscn", proyecto)
	if not String(mapa.error).is_empty():
		check(false, "MapaDoc.abrir: " + String(mapa.error))
		return
	check(mapa.guardar(true) == OK, "guardar sin cambios")
	var texto0: String = mapa.doc.texto()
	# Una celda de verdad (la primera de Bottom) pintada en Middle donde no haya ya esa misma.
	var usadas: Array = mapa.capa("Bottom").usadas()
	check(not usadas.is_empty(), "route_1 tiene celdas en Bottom")
	if usadas.is_empty():
		return
	var nueva: Vector4i = mapa.celda("Bottom", usadas[0])
	var pinta := {}
	for c in [Vector2i(1, 1), Vector2i(2, 1)]:
		pinta[c] = nueva if mapa.celda("Middle", c) != nueva else VACIA
	var cmd := CmdPintar.desde_mapa(mapa, "Middle", pinta)
	var permiso: Vector4i = mapa.celda("Permissions", Vector2i(1, 1))
	cmd.anadir("Permissions", Vector2i(1, 1), permiso, VACIA if permiso != VACIA else Vector4i(0, 1, 3, 0))
	check(cmd.casillas() > 0, "el comando cambia algo")
	var h := Historial.new(mapa)
	h.ejecutar(cmd)
	check(mapa.guardar(true) == OK, "guardar con cambios")
	h.marcar_guardado()
	var texto1: String = mapa.doc.texto()
	check(texto1 != texto0, "pintar cambia el texto")
	h.deshacer()
	mapa.guardar(true)
	check(mapa.doc.texto() == texto0, "regla de oro (texto): hacer + deshacer = texto original")
	h.rehacer()
	mapa.guardar(true)
	check(mapa.doc.texto() == texto1, "regla de oro (texto): deshacer + hacer = primer hacer")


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


func _terminar() -> void:
	if not _base.is_empty():
		_borrar_carpeta(_base)
		check(not DirAccess.dir_exists_absolute(_base), "carpeta temporal borrada")
	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)
