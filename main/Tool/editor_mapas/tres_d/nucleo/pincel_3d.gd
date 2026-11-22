class_name Pincel3D
extends RefCounted
## El pincel y la goma del editor de mapas 3D, sin interfaz (la vista de lo que se pinta está en
## ui/herr_pincel_3d.gd): pintar árboles, hierba o flores como se pintan tiles en el 2D.
##
## Se pinta por celdas de una rejilla (`celda` unidades; 16 = una casilla): el pincel cubre
## `tam` × `tam` celdas alrededor del cursor y pone una instancia del modelo en el centro de cada
## celda libre (las que ya tienen ese modelo se saltan), con el punto de apoyo en el terreno
## (Apoyo3D) y, si `giro_azar`, girada 0, 90, 180 o 270°. La goma quita los props cuyo origen cae
## bajo el pincel (con `solo_modelo`, solo los del modelo elegido). Un trazo entero (pulsar,
## arrastrar, soltar) es un solo ComandoPincel3D: un paso de deshacer.

## Celdas por lado del pincel (1, 3 o 5).
var tam := 1
## Lado de la celda; 0 = la del modelo (`celda` de su data.json, o según el tamaño de su caja).
var celda := 0.0
var giro_azar := false
var solo_modelo := true
var rng := RandomNumberGenerator.new()


## La celda con la que pinta `modelo` (res://) cuya caja local es `caja`.
func celda_para(doc: Mapa3DDoc, modelo: String, caja: AABB) -> float:
	if celda > 0.0:
		return celda
	return celda_del_modelo(doc, modelo, caja)


## La celda propia de un modelo: la de su data.json (los de Naturaleza: 16 la hierba y las flores, 32
## los árboles) o la de su caja redondeada a casillas (16 a 64).
static func celda_del_modelo(doc: Mapa3DDoc, modelo: String, caja: AABB) -> float:
	if doc != null and not modelo.is_empty():
		var datos := doc.a_abs(modelo).get_base_dir().path_join("data.json")
		if FileAccess.file_exists(datos):
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(datos))
			if j is Dictionary and float(j.get("celda", 0.0)) > 0.0:
				return float(j["celda"])
	var lado := maxf(caja.size.x, caja.size.z)
	return clampf(ceilf(lado / 16.0) * 16.0, 16.0, 64.0)


static func celda_de(p: Vector3, lado: float) -> Vector2i:
	return Vector2i(floori(p.x / lado), floori(p.z / lado))


static func centro(c: Vector2i, lado: float) -> Vector3:
	return Vector3((c.x + 0.5) * lado, 0.0, (c.y + 0.5) * lado)


## Las celdas bajo el pincel con el cursor en `p`.
func celdas_bajo(p: Vector3, lado: float) -> Array[Vector2i]:
	var c := celda_de(p, lado)
	var r := (maxi(1, tam) - 1) / 2
	var out: Array[Vector2i] = []
	for z in range(-r, r + 1):
		for x in range(-r, r + 1):
			out.append(c + Vector2i(x, z))
	return out


## Celdas que ya tienen un prop de `modelo`: {Vector2i: true}.
static func ocupadas(doc: Mapa3DDoc, modelo: String, lado: float) -> Dictionary:
	var out := {}
	for p in doc.props():
		if p["modelo"] == modelo:
			out[celda_de((p["transform"] as Transform3D).origin, lado)] = true
	return out


## La transformación de una instancia nueva en la celda `c`: en su centro, apoyada en el terreno.
func transform_en(doc: Mapa3DDoc, c: Vector2i, lado: float, caja: AABB) -> Transform3D:
	var b := Basis.IDENTITY
	if giro_azar:
		b = Basis(Vector3.UP, rng.randi_range(0, 3) * PI / 2.0)
	var t := Transform3D(b, centro(c, lado))
	if doc.terreno.dentro(t.origin):
		t.origin.y = doc.terreno.altura_en(t.origin)
	return Apoyo3D.al_suelo(doc.terreno, t, caja)


## Los props que borra la goma con las celdas `celdas` (de lado `lado`).
func a_borrar(doc: Mapa3DDoc, celdas: Array[Vector2i], lado: float, modelo: String) -> PackedStringArray:
	var dentro := {}
	for c in celdas:
		dentro[c] = true
	var out := PackedStringArray()
	for p in doc.props():
		if solo_modelo and not modelo.is_empty() and p["modelo"] != modelo:
			continue
		if dentro.has(celda_de((p["transform"] as Transform3D).origin, lado)):
			out.append(p["nombre"])
	return out
