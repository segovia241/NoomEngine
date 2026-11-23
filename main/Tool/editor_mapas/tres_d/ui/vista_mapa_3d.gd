class_name VistaMapa3D
extends SubViewportContainer
## La vista de un mapa 3D en el editor: los trozos y los props con el material de la DS (como en el
## juego), una cámara de editor y lo que hace falta para editar con el ratón.
##
## Cámara: rueda = acercar; botón derecho = girar alrededor del punto; botón central (o Mayús +
## derecho) = desplazar. `vista_bw2()` la pone como la del juego (53,2°, 237, 40°).
## Ratón: el cursor es la casilla del terreno bajo el ratón. Con «seleccionar», clic en un prop lo
## elige (Ctrl/Mayús: añade o quita) y arrastrarlo lo mueve por el suelo ajustado a `rejilla`;
## con «colocar», clic pone `modelo_colocar` en el cursor. La vista no cambia el mapa: pide los
## cambios con señales y el panel los convierte en comandos (con deshacer).

enum Herramienta { SELECCIONAR, COLOCAR, PINCEL, GOMA, TERRENO, EVENTOS, TILES, WARPS, DISPARADORES }

signal seleccion_cambiada(nombres: PackedStringArray)
signal cursor_cambiado(casilla: Vector2i, punto: Vector3, bloquea: bool)
signal pedir_colocar(modelo: String, t: Transform3D)
signal pedir_mover(cambios: Dictionary)
## Pincel de terreno (HerrTerreno3D): fase 0 = empieza el trazo, 1 = sigue por otra casilla, 2 = suelta.
signal trazo_terreno(fase: int, casilla: Vector2i)
## Personajes, warps y disparadores (HerrEventos3D, HerrWarps3D, HerrDisparadores3D; cada uno mira si
## su herramienta es la de la vista): fase 0 = clic en una casilla, 1 = arrastra a otra, 2 = suelta.
signal trazo_eventos(fase: int, casilla: Vector2i)
## Herramientas de tiles 3D (HerrTiles3D): fase 0 = empieza, 1 = sigue por otra casilla, 2 = suelta;
## `alt`: con Alt pulsado (cuentagotas).
signal trazo_tiles(fase: int, casilla: Vector2i, alt: bool)

const PITCH_BW2 := 53.2178
const DIST_BW2 := 237.0
const FOV_BW2 := 40.0

var doc: Mapa3DDoc
var herramienta: int = Herramienta.SELECCIONAR
## Paso al mover y colocar (unidades de la DS; 16 = una casilla, 8 = media). 0 = libre.
var rejilla := 8.0
## res:// del modelo que pone la herramienta «colocar».
var modelo_colocar: String = ""
var seleccion: PackedStringArray = PackedStringArray()
var cursor := Vector2i.ZERO
var punto_cursor := Vector3.ZERO
var hay_cursor := false

var vp: SubViewport
var camara: Camera3D
var mundo: Node3D
var nodo_trozos: Node3D
var nodo_props: Node3D
var nodos: Dictionary = {}   # {nombre del prop: Node3D}
var _marca_cursor: MeshInstance3D
var _cajas: MeshInstance3D
var _colisiones: MeshInstance3D
var _fantasma: Node3D
var _fantasma_modelo := ""
## Pincel y goma (ui/herr_pincel_3d.gd) y la ayuda de contacto con el suelo (ui/ayuda_suelo_3d.gd).
var pincel: HerrPincel3D
var _ayuda: AyudaSuelo3D

var pivote := Vector3.ZERO
var yaw := 0.0
var pitch := PITCH_BW2
var distancia := DIST_BW2

var _girando := false
var _desplazando := false
var _arrastre := false
var _arrastre_inicio := Vector3.ZERO
var _arrastre_orig: Dictionary = {}
var _arrastre_movido := false
var _trazo := false
var _trazo_eventos := false
var _trazo_tiles := false


func _ready() -> void:
	stretch = true
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	vp = SubViewport.new()
	vp.name = "Mundo3D"
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.handle_input_locally = false
	add_child(vp)
	mundo = Node3D.new()
	mundo.name = "Mapa"
	vp.add_child(mundo)
	nodo_trozos = Node3D.new()
	nodo_trozos.name = "Trozos"
	mundo.add_child(nodo_trozos)
	nodo_props = Node3D.new()
	nodo_props.name = "Props"
	mundo.add_child(nodo_props)
	camara = Camera3D.new()
	camara.name = "Camara"
	camara.fov = FOV_BW2
	camara.near = 1.0
	camara.far = 4000.0
	var entorno := Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	entorno.background_color = Color(0.52, 0.77, 0.97)
	camara.environment = entorno
	vp.add_child(camara)
	_marca_cursor = _malla_marca()
	vp.add_child(_marca_cursor)
	_cajas = MeshInstance3D.new()
	_cajas.mesh = ImmediateMesh.new()
	_cajas.material_override = _material_lineas(Color(1, 0.85, 0.2))
	vp.add_child(_cajas)
	_colisiones = MeshInstance3D.new()
	_colisiones.visible = false
	vp.add_child(_colisiones)
	_ayuda = AyudaSuelo3D.new()
	vp.add_child(_ayuda)
	pincel = HerrPincel3D.new()
	pincel.vista = self
	vp.add_child(pincel)
	aplicar_camara()


## Carga el mapa (trozos y props) y pone la vista de B2W2 sobre la llegada.
func cargar(d: Mapa3DDoc) -> void:
	doc = d
	for n in nodo_trozos.get_children():
		n.free()
	for t in doc.trozos():
		var inst := ModeloGlb.instanciar(doc.a_abs(t["modelo"]))
		if inst == null:
			continue
		inst.name = t["nombre"]
		inst.position = t["centro"]
		nodo_trozos.add_child(inst)
	aplicar_recortes()
	var f: Array = doc.info.get("fondo", [0.52, 0.77, 0.97])
	camara.environment.background_color = Color(f[0], f[1], f[2])
	seleccion = PackedStringArray()
	refrescar_props()
	_construir_colisiones()
	var llegada: Array = doc.info.get("llegada", [0, 0])
	var c := Vector2i(int(llegada[0]), int(llegada[1]))
	var p := Terreno3D.centro_casilla(c)
	p.y = doc.terreno.altura_en(p)
	pivote = p
	vista_bw2()


## Quita de las mallas de los trozos lo que sobresale del suelo en las casillas recortadas de la capa
## (como Mapa3DBW2 en el juego, RecorteTrozos3D); guarda la malla original para volver a recortar.
func aplicar_recortes() -> void:
	if doc == null:
		return
	var recortes: Dictionary = doc.terreno.capa.recortes
	var base := Callable(doc.terreno, "_altura_base")
	for mi: MeshInstance3D in nodo_trozos.find_children("*", "MeshInstance3D", true, false):
		if not mi.has_meta("malla_original"):
			if recortes.is_empty():
				continue
			mi.set_meta("malla_original", mi.mesh)
		var orig: Mesh = mi.get_meta("malla_original")
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != nodo_trozos:
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var nueva := RecorteTrozos3D.recortar(orig, xf, recortes, base)
		mi.mesh = nueva if nueva != null else orig


## Vuelve a poner los props como están en el documento (tras cada cambio, deshacer o rehacer).
func refrescar_props() -> void:
	if doc == null:
		return
	var vistos := {}
	for p in doc.props():
		var nombre: String = p["nombre"]
		vistos[nombre] = true
		var n: Node3D = nodos.get(nombre)
		if n != null and n.get_meta("modelo", "") != p["modelo"]:
			n.free()
			n = null
		if n == null:
			n = ModeloGlb.instanciar(doc.a_abs(p["modelo"]))
			if n == null:
				n = Node3D.new()
			n.name = nombre
			n.set_meta("modelo", p["modelo"])
			nodo_props.add_child(n)
			nodos[nombre] = n
		n.transform = p["transform"]
	for nombre: String in nodos.keys():
		if not vistos.has(nombre):
			(nodos[nombre] as Node).free()
			nodos.erase(nombre)
	var quedan := PackedStringArray()
	for s in seleccion:
		if nodos.has(s):
			quedan.append(s)
	if quedan != seleccion:
		seleccion = quedan
		seleccion_cambiada.emit(seleccion)
	_dibujar_cajas()


func elegir(nombres: PackedStringArray) -> void:
	seleccion = nombres
	_dibujar_cajas()
	seleccion_cambiada.emit(seleccion)


func ver_colisiones(si: bool) -> void:
	_colisiones.visible = si


func poner_herramienta(h: int, modelo: String = "") -> void:
	herramienta = h
	if h == Herramienta.COLOCAR and not modelo.is_empty():
		modelo_colocar = modelo
	pincel.poner(h == Herramienta.PINCEL or h == Herramienta.GOMA, h == Herramienta.GOMA, modelo)
	_actualizar_fantasma()
	if doc != null:
		_dibujar_ayuda()


# --- Cámara ---------------------------------------------------------------------------------------

func aplicar_camara() -> void:
	if camara == null:
		return
	var p := deg_to_rad(clampf(pitch, 5.0, 89.0))
	var y := deg_to_rad(yaw)
	var dir := Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))
	camara.position = pivote + dir * distancia
	camara.look_at(pivote, Vector3.UP)


## La cámara del juego (field_camera de B2W2) mirando al pivote (el jugador + 4 en Y).
func vista_bw2() -> void:
	pitch = PITCH_BW2
	yaw = 0.0
	distancia = DIST_BW2
	camara.fov = FOV_BW2
	aplicar_camara()


## Centra la cámara en la selección (o en el cursor).
func centrar() -> void:
	if not seleccion.is_empty() and nodos.has(seleccion[0]):
		pivote = (nodos[seleccion[0]] as Node3D).position
	elif hay_cursor:
		pivote = punto_cursor
	aplicar_camara()


# --- Ratón ------------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if doc == null:
		return
	if event is InputEventMouseButton:
		var b := event as InputEventMouseButton
		match b.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				if b.pressed:
					distancia = maxf(30.0, distancia * 0.9)
					aplicar_camara()
				accept_event()
			MOUSE_BUTTON_WHEEL_DOWN:
				if b.pressed:
					distancia = minf(2000.0, distancia / 0.9)
					aplicar_camara()
				accept_event()
			MOUSE_BUTTON_RIGHT:
				_girando = b.pressed and not b.shift_pressed
				_desplazando = b.pressed and b.shift_pressed
				accept_event()
			MOUSE_BUTTON_MIDDLE:
				_desplazando = b.pressed
				accept_event()
			MOUSE_BUTTON_LEFT:
				grab_focus()
				if b.pressed and herramienta == Herramienta.TILES:
					_mover_cursor(b.position)
					if hay_cursor:
						_trazo_tiles = true
						trazo_tiles.emit(0, cursor, b.alt_pressed)
				elif b.pressed:
					_clic(b.position, b.ctrl_pressed or b.shift_pressed)
				else:
					_soltar()
				accept_event()
	elif event is InputEventMouseMotion:
		var m := event as InputEventMouseMotion
		if _girando:
			yaw -= m.relative.x * 0.4
			pitch = clampf(pitch + m.relative.y * 0.4, 5.0, 89.0)
			aplicar_camara()
		elif _desplazando:
			var derecha := camara.global_basis.x
			var adelante := Vector3(-camara.global_basis.z.x, 0, -camara.global_basis.z.z).normalized()
			var escala := distancia * 0.0025
			pivote += (-derecha * m.relative.x + adelante * m.relative.y) * escala
			aplicar_camara()
		_mover_cursor(m.position)
		if _trazo and hay_cursor:
			trazo_terreno.emit(1, cursor)
		if _trazo_eventos and hay_cursor:
			trazo_eventos.emit(1, cursor)
		if _trazo_tiles and hay_cursor:
			trazo_tiles.emit(1, cursor, false)
		if _arrastre:
			_arrastrar()


## Punto del terreno bajo una posición de la vista (null si no hay).
func punto_en(pos: Vector2) -> Variant:
	var escala := Vector2(vp.size) / size if size.x > 0 and size.y > 0 else Vector2.ONE
	var p := pos * escala
	return doc.terreno.rayo(camara.project_ray_origin(p), camara.project_ray_normal(p))


## El prop bajo una posición de la vista ("" si ninguno): el más cercano cuya caja corta el rayo.
func prop_en(pos: Vector2) -> String:
	var escala := Vector2(vp.size) / size if size.x > 0 and size.y > 0 else Vector2.ONE
	var p := pos * escala
	var o := camara.project_ray_origin(p)
	var d := camara.project_ray_normal(p)
	var mejor := ""
	var dist := INF
	for nombre: String in nodos:
		var n: Node3D = nodos[nombre]
		var caja := n.global_transform * ModeloGlb.caja(n)
		var hit: Variant = caja.intersects_ray(o, d)
		if hit != null:
			var t := o.distance_to(hit)
			if t < dist:
				dist = t
				mejor = nombre
	return mejor


func ajustar(v: Vector3) -> Vector3:
	if rejilla <= 0.0:
		return v
	return Vector3(roundf(v.x / rejilla) * rejilla, v.y, roundf(v.z / rejilla) * rejilla)


func _mover_cursor(pos: Vector2) -> void:
	var hit: Variant = punto_en(pos)
	hay_cursor = hit != null
	_marca_cursor.visible = hay_cursor
	if not hay_cursor:
		if _fantasma != null:
			_fantasma.visible = false
		_dibujar_ayuda()
		pincel.mover(false, Vector3.ZERO)
		return
	punto_cursor = hit
	cursor = Terreno3D.casilla_de(punto_cursor)
	var c := Terreno3D.centro_casilla(cursor)
	_marca_cursor.position = Vector3(c.x, doc.terreno.altura_en(c) + 0.6, c.z)
	if _fantasma != null:
		var a := ajustar(punto_cursor)
		a.y = doc.terreno.altura_en(a)
		_fantasma.position = a
		_fantasma.position.y -= Apoyo3D.desfase(_fantasma.transform, ModeloGlb.caja(_fantasma))
		_fantasma.visible = true
	_dibujar_ayuda()
	pincel.mover(hay_cursor, punto_cursor)
	cursor_cambiado.emit(cursor, punto_cursor, doc.terreno.bloquea(cursor))


func _clic(pos: Vector2, sumar: bool) -> void:
	_mover_cursor(pos)
	if herramienta == Herramienta.COLOCAR:
		if hay_cursor and not modelo_colocar.is_empty():
			var a := ajustar(punto_cursor)
			a.y = doc.terreno.altura_en(a)
			if _fantasma != null:
				a.y = _fantasma.position.y   # con el punto de apoyo en el suelo (Apoyo3D)
			pedir_colocar.emit(modelo_colocar, Transform3D(Basis.IDENTITY, a))
		return
	if herramienta == Herramienta.PINCEL or herramienta == Herramienta.GOMA:
		pincel.empezar(hay_cursor, punto_cursor)
		return
	if herramienta == Herramienta.TERRENO:
		if hay_cursor:
			_trazo = true
			trazo_terreno.emit(0, cursor)
		return
	if herramienta in [Herramienta.EVENTOS, Herramienta.WARPS, Herramienta.DISPARADORES]:
		if hay_cursor:
			_trazo_eventos = true
			trazo_eventos.emit(0, cursor)
		return
	var p := prop_en(pos)
	if p.is_empty():
		if not sumar:
			elegir(PackedStringArray())
		return
	if sumar:
		var s := PackedStringArray(seleccion)
		if s.has(p):
			s.remove_at(s.find(p))
		else:
			s.append(p)
		elegir(s)
		return
	if not seleccion.has(p):
		elegir(PackedStringArray([p]))
	# Empieza a arrastrar la selección.
	if hay_cursor:
		_arrastre = true
		_arrastre_movido = false
		_arrastre_inicio = punto_cursor
		_arrastre_orig.clear()
		for s in seleccion:
			_arrastre_orig[s] = (nodos[s] as Node3D).transform


func _arrastrar() -> void:
	if not hay_cursor:
		return
	var d := punto_cursor - _arrastre_inicio
	d.y = 0.0
	d = ajustar(d)
	if d.length() > 0.01:
		_arrastre_movido = true
	for s: String in _arrastre_orig:
		var t: Transform3D = _arrastre_orig[s]
		t.origin += d
		# Sobre el suelo nuevo, con la misma altura sobre el terreno que tenía.
		var sobre := t.origin.y - doc.terreno.altura_en(_arrastre_orig[s].origin) if doc.terreno.dentro(_arrastre_orig[s].origin) else 0.0
		if doc.terreno.dentro(t.origin):
			t.origin.y = doc.terreno.altura_en(t.origin) + sobre
		(nodos[s] as Node3D).transform = t
	_dibujar_cajas()


func _soltar() -> void:
	pincel.terminar()
	if _trazo_tiles:
		_trazo_tiles = false
		trazo_tiles.emit(2, cursor, false)
		return
	if _trazo:
		_trazo = false
		trazo_terreno.emit(2, cursor)
		return
	if _trazo_eventos:
		_trazo_eventos = false
		trazo_eventos.emit(2, cursor)
		return
	if not _arrastre:
		return
	_arrastre = false
	if not _arrastre_movido:
		return
	var cambios := {}
	for s: String in _arrastre_orig:
		cambios[s] = (nodos[s] as Node3D).transform
	pedir_mover.emit(cambios)


# --- Dibujo auxiliar -------------------------------------------------------------------------------

func _dibujar_cajas() -> void:
	var m := _cajas.mesh as ImmediateMesh
	m.clear_surfaces()
	if seleccion.is_empty():
		_dibujar_ayuda()
		return
	m.surface_begin(Mesh.PRIMITIVE_LINES)
	for s in seleccion:
		var n: Node3D = nodos.get(s)
		if n == null:
			continue
		var c := n.transform * ModeloGlb.caja(n)
		for e in _aristas(c):
			m.surface_add_vertex(e)
	m.surface_end()
	_dibujar_ayuda()


## La ayuda de contacto con el suelo de la selección y del modelo de «Colocar».
func _dibujar_ayuda() -> void:
	var items := []
	for s in seleccion:
		var n: Node3D = nodos.get(s)
		if n != null:
			items.append([n.transform, ModeloGlb.caja(n)])
	if _fantasma != null and _fantasma.visible:
		items.append([_fantasma.transform, ModeloGlb.caja(_fantasma)])
	_ayuda.dibujar(doc.terreno if doc != null else null, items)


static func _aristas(c: AABB) -> PackedVector3Array:
	var p := PackedVector3Array()
	var v: Array[Vector3] = []
	for i in 8:
		v.append(c.get_endpoint(i))
	for par in [[0, 1], [0, 2], [0, 4], [1, 3], [1, 5], [2, 3], [2, 6], [3, 7], [4, 5], [4, 6], [5, 7], [6, 7]]:
		p.append(v[par[0]])
		p.append(v[par[1]])
	return p


func _construir_colisiones() -> void:
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var hay := false
	for c in doc.terreno.casillas():
		if not doc.terreno.bloquea(c):
			continue
		var x0 := c.x * 16.0 + 1.0
		var z0 := c.y * 16.0 + 1.0
		var x1 := x0 + 14.0
		var z1 := z0 + 14.0
		var y := doc.terreno.altura_en(Terreno3D.centro_casilla(c)) + 0.8
		for v in [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]:
			im.surface_add_vertex(v)
		hay = true
	if hay:
		im.surface_end()
	else:
		im = ImmediateMesh.new()
	_colisiones.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.95, 0.2, 0.2, 0.35)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = false
	_colisiones.material_override = mat


func _actualizar_fantasma() -> void:
	var quiere := herramienta == Herramienta.COLOCAR and not modelo_colocar.is_empty() and doc != null
	if _fantasma != null and (not quiere or _fantasma_modelo != modelo_colocar):
		_fantasma.free()
		_fantasma = null
	if quiere and _fantasma == null:
		_fantasma = ModeloGlb.instanciar(doc.a_abs(modelo_colocar))
		if _fantasma != null:
			_fantasma_modelo = modelo_colocar
			_fantasma.visible = false
			vp.add_child(_fantasma)


func _malla_marca() -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(16, 16)
	mi.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(1, 1, 1, 0.35)
	mi.material_override = mat
	mi.visible = false
	return mi


static func _material_lineas(c: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = c
	mat.no_depth_test = true
	return mat
