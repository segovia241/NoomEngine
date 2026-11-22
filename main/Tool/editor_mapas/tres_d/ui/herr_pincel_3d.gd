class_name HerrPincel3D
extends Node3D
## Las herramientas Pincel y Goma en la VistaMapa3D (la lógica está en Pincel3D): dibuja el pincel
## sobre el terreno (las celdas que cubre; azul el pincel, rojo la goma), enseña lo que se va
## pintando durante el trazo (instancias de vista previa; la goma esconde lo que va a quitar) y al
## soltar pide el trazo entero como un ComandoPincel3D (señal `trazo`). No cambia el mapa.

signal trazo(c: ComandoPincel3D)

const COLOR_PINCEL := Color(0.3, 0.7, 1.0)
const COLOR_GOMA := Color(1.0, 0.3, 0.3)

var vista: VistaMapa3D
var logica := Pincel3D.new()
var activo := false   # la herramienta elegida es pincel o goma
var goma := false
var modelo := ""
var pintando := false

var _contorno: MeshInstance3D
var _previas: Node3D
var _plantilla: Node3D   # el modelo sin colocar (su caja)
var _plantilla_modelo := ""
var _ocupadas: Dictionary = {}
var _nuevos: Array = []
var _borrar: PackedStringArray = PackedStringArray()


func _ready() -> void:
	name = "Pincel"
	_contorno = MeshInstance3D.new()
	_contorno.mesh = ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 10
	_contorno.material_override = mat
	add_child(_contorno)
	_previas = Node3D.new()
	_previas.name = "Previas"
	add_child(_previas)


func _exit_tree() -> void:
	if _plantilla != null:
		_plantilla.free()
		_plantilla = null


## Pone o quita la herramienta (es_goma: la goma) y el modelo con el que pinta.
func poner(si: bool, es_goma: bool, ruta_modelo: String) -> void:
	if pintando:
		cancelar()
	activo = si
	goma = es_goma
	if not ruta_modelo.is_empty():
		modelo = ruta_modelo
	if not activo:
		(_contorno.mesh as ImmediateMesh).clear_surfaces()


## Lado de la celda con la que se pinta ahora.
func lado() -> float:
	if logica.celda < 0.0:   # «la rejilla de la barra»
		return vista.rejilla if vista.rejilla > 0.0 else 16.0
	return logica.celda_para(vista.doc, modelo, caja_modelo())


func caja_modelo() -> AABB:
	if modelo.is_empty() or vista.doc == null:
		return AABB(Vector3(-8, 0, -8), Vector3(16, 16, 16))
	if _plantilla == null or _plantilla_modelo != modelo:
		if _plantilla != null:
			_plantilla.free()
		_plantilla = ModeloGlb.instanciar(vista.doc.a_abs(modelo))
		_plantilla_modelo = modelo
	return ModeloGlb.caja(_plantilla) if _plantilla != null else AABB(Vector3(-8, 0, -8), Vector3(16, 16, 16))


## El cursor se movió: redibuja el pincel y, si se está pintando, pinta o borra bajo él.
func mover(hay: bool, p: Vector3) -> void:
	if not activo or vista.doc == null:
		return
	if not hay:
		(_contorno.mesh as ImmediateMesh).clear_surfaces()
		return
	var l := lado()
	var celdas := logica.celdas_bajo(p, l)
	_dibujar_contorno(celdas, l)
	if pintando:
		_aplicar(celdas, l)


## Empieza un trazo (botón izquierdo pulsado). false si no se puede (sin modelo para pintar).
func empezar(hay: bool, p: Vector3) -> bool:
	if not activo or vista.doc == null or not hay:
		return false
	if not goma and modelo.is_empty():
		return false
	pintando = true
	_nuevos.clear()
	_borrar = PackedStringArray()
	_ocupadas = Pincel3D.ocupadas(vista.doc, modelo, lado()) if not goma else {}
	mover(hay, p)
	return true


## Termina el trazo (botón soltado) y lo pide como un comando. Devuelve el comando (o null).
func terminar() -> ComandoPincel3D:
	if not pintando:
		return null
	pintando = false
	var c := ComandoPincel3D.new()
	c.nuevos = _nuevos.duplicate()
	c.borrar = _borrar
	_limpiar_vista_previa()
	if c.nuevos.is_empty() and c.borrar.is_empty():
		return null
	trazo.emit(c)
	return c


func cancelar() -> void:
	pintando = false
	_limpiar_vista_previa()


func _aplicar(celdas: Array[Vector2i], l: float) -> void:
	if goma:
		for n in logica.a_borrar(vista.doc, celdas, l, modelo):
			if not _borrar.has(n):
				_borrar.append(n)
				var nodo: Node3D = vista.nodos.get(n)
				if nodo != null:
					nodo.visible = false
		return
	var caja := caja_modelo()
	for c in celdas:
		if _ocupadas.has(c):
			continue
		_ocupadas[c] = true
		var t := logica.transform_en(vista.doc, c, l, caja)
		_nuevos.append([modelo, t])
		if _plantilla != null:
			var previa := _plantilla.duplicate() as Node3D
			previa.transform = t
			_previas.add_child(previa)


func _limpiar_vista_previa() -> void:
	for n in _previas.get_children():
		n.free()
	for s in _borrar:
		var nodo: Node3D = vista.nodos.get(s)
		if nodo != null:
			nodo.visible = true
	_nuevos = []
	_borrar = PackedStringArray()


func _dibujar_contorno(celdas: Array[Vector2i], l: float) -> void:
	var m := _contorno.mesh as ImmediateMesh
	m.clear_surfaces()
	var col := COLOR_GOMA if goma else COLOR_PINCEL
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var ter := vista.doc.terreno
	for c in celdas:
		var x0 := c.x * l + 1.0
		var z0 := c.y * l + 1.0
		var x1 := (c.x + 1) * l - 1.0
		var z1 := (c.y + 1) * l - 1.0
		var esquinas := [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1)]
		for i in 4:
			var a: Vector3 = esquinas[i]
			var b: Vector3 = esquinas[(i + 1) % 4]
			var n := maxi(1, ceili(a.distance_to(b) / 4.0))
			for k in n:
				AyudaSuelo3D._cinta(m, _sobre(ter, a.lerp(b, float(k) / n)), _sobre(ter, a.lerp(b, float(k + 1) / n)), col)
	m.surface_end()


static func _sobre(ter: Terreno3D, p: Vector3) -> Vector3:
	return Vector3(p.x, (ter.altura_en(p) if ter.dentro(p) else 0.0) + 0.5, p.z)
