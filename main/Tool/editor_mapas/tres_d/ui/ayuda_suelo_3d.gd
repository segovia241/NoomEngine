class_name AyudaSuelo3D
extends MeshInstance3D
## Lo que enseña en la vista si un prop toca el suelo (para el elegido, el de «Colocar» y al
## arrastrar o subir y bajar): la huella de su caja dibujada sobre el terreno (siguiendo su altura)
## y una línea vertical desde su punto de apoyo hasta el suelo. Verde = apoyado, naranja = flotando,
## rojo = enterrado (Apoyo3D). Se dibuja por encima de todo para que no lo tape el modelo.

## Cada cuánto se toma la altura del terreno a lo largo de la huella.
const PASO := 4.0
## Encima del terreno, para que no parpadee con él.
const ENCIMA := 0.4


## Ancho de las líneas (las de la GPU miden un píxel y no se veían).
const ANCHO := 1.2
## Transparencia del relleno de la huella.
const RELLENO := 0.22


func _init() -> void:
	mesh = ImmediateMesh.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.no_depth_test = true
	mat.render_priority = 10
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Dibuja la ayuda de cada prop de `items` ([[Transform3D, AABB local]]). Vacío: no enseña nada.
func dibujar(terreno: Terreno3D, items: Array) -> void:
	var m := mesh as ImmediateMesh
	m.clear_surfaces()
	if terreno == null or items.is_empty():
		return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for it: Array in items:
		_uno(m, terreno, it[0], it[1])
	m.surface_end()


func _uno(m: ImmediateMesh, terreno: Terreno3D, t: Transform3D, caja: AABB) -> void:
	var med := Apoyo3D.medir(terreno, t, caja)
	var c: Color = Apoyo3D.COLORES[int(med["estado"])]
	# Huella: el rectángulo de abajo de la caja (girada con el prop) sobre el terreno, rellena y con
	# borde.
	var base := t * caja.position
	var eu := t.basis * Vector3(caja.size.x, 0, 0)
	var ev := t.basis * Vector3(0, 0, caja.size.z)
	var nu := clampi(ceili(eu.length() / PASO), 1, 48)
	var nv := clampi(ceili(ev.length() / PASO), 1, 48)
	var relleno := Color(c, RELLENO)
	for j in nv:
		for i in nu:
			var a := _sobre(terreno, base + eu * (float(i) / nu) + ev * (float(j) / nv))
			var b := _sobre(terreno, base + eu * (float(i + 1) / nu) + ev * (float(j) / nv))
			var d := _sobre(terreno, base + eu * (float(i) / nu) + ev * (float(j + 1) / nv))
			var e := _sobre(terreno, base + eu * (float(i + 1) / nu) + ev * (float(j + 1) / nv))
			_quad(m, a, b, e, d, relleno)
	var esquinas: Array[Vector3] = [base, base + eu, base + eu + ev, base + ev]
	for i in 4:
		var a := esquinas[i]
		var b := esquinas[(i + 1) % 4]
		var n := maxi(1, ceili(Vector2(b.x - a.x, b.z - a.z).length() / PASO))
		var antes := _sobre(terreno, a)
		for k in range(1, n + 1):
			var p := _sobre(terreno, a.lerp(b, float(k) / n))
			_cinta(m, antes, p, c)
			antes = p
	# Línea del apoyo al suelo (y una cruz en el suelo bajo el origen).
	var o := t.origin
	var fuera := int(med["estado"]) == Apoyo3D.Estado.FUERA
	var suelo := Vector3(o.x, float(med["apoyo"]) if fuera else float(med["suelo"]) + ENCIMA, o.z)
	var apoyo := Vector3(o.x, float(med["apoyo"]), o.z)
	if apoyo.distance_to(suelo) > 0.05:
		_quad(m, apoyo + Vector3(-ANCHO / 2, 0, 0), apoyo + Vector3(ANCHO / 2, 0, 0), suelo + Vector3(ANCHO / 2, 0, 0), suelo + Vector3(-ANCHO / 2, 0, 0), c)
		_quad(m, apoyo + Vector3(0, 0, -ANCHO / 2), apoyo + Vector3(0, 0, ANCHO / 2), suelo + Vector3(0, 0, ANCHO / 2), suelo + Vector3(0, 0, -ANCHO / 2), c)
	var r := clampf(minf(caja.size.x, caja.size.z) * 0.15, 2.0, 6.0)
	_cinta(m, suelo + Vector3(-r, 0, 0), suelo + Vector3(r, 0, 0), c)
	_cinta(m, suelo + Vector3(0, 0, -r), suelo + Vector3(0, 0, r), c)
	if int(med["estado"]) != Apoyo3D.Estado.APOYADO:
		# Marca a la altura del apoyo, para ver de dónde sale la línea.
		_cinta(m, apoyo + Vector3(-r, 0, 0), apoyo + Vector3(r, 0, 0), c)
		_cinta(m, apoyo + Vector3(0, 0, -r), apoyo + Vector3(0, 0, r), c)


static func _sobre(terreno: Terreno3D, p: Vector3) -> Vector3:
	return Vector3(p.x, (terreno.altura_en(p) if terreno.dentro(p) else p.y) + ENCIMA, p.z)


## Un segmento casi horizontal como una cinta de ANCHO unidades.
static func _cinta(m: ImmediateMesh, a: Vector3, b: Vector3, c: Color) -> void:
	var d := Vector3(b.x - a.x, 0, b.z - a.z)
	if d.length() < 0.001:
		return
	var lado := d.normalized().cross(Vector3.UP) * (ANCHO / 2.0)
	_quad(m, a - lado, b - lado, b + lado, a + lado, c)


static func _quad(m: ImmediateMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color) -> void:
	for v in [a, b, c, a, c, d]:
		m.surface_set_color(col)
		m.surface_add_vertex(v)
