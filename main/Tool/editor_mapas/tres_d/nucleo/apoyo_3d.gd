class_name Apoyo3D
extends RefCounted
## Si un prop toca el suelo: compara su punto de apoyo con la altura del terreno bajo su origen.
##
## El punto de apoyo es el más bajo entre el origen del modelo y la base de su caja. En B2W2 el
## origen de los props está en el suelo (el generador los pone a la altura del terreno) y la malla
## empieza 2 o 3 unidades más arriba (casas, carteles, fuentes: caja.y = 2..3), así que lo que apoya
## es el origen; los modelos de Naturaleza (tools/rpg/build_bw2_naturaleza.py) también tienen el
## origen en el suelo. Un modelo importado con el origen en el centro (la caja baja del origen)
## apoya la base de la caja. «Al suelo» (G) pone ese punto a la altura del terreno.

## Diferencia por debajo de la cual se considera apoyado.
const TOLERANCIA := 0.5

enum Estado { APOYADO, FLOTANDO, ENTERRADO, FUERA }

const COLORES := {
	Estado.APOYADO: Color(0.25, 0.9, 0.35),
	Estado.FLOTANDO: Color(1.0, 0.6, 0.1),
	Estado.ENTERRADO: Color(0.95, 0.2, 0.2),
	Estado.FUERA: Color(0.6, 0.6, 0.6),
}


## Altura del punto de apoyo respecto al origen (≤ 0) de un modelo con esa caja local.
static func desfase(t: Transform3D, caja_local: AABB) -> float:
	return minf(0.0, (t * caja_local).position.y - t.origin.y)


## {suelo, apoyo, diferencia, estado} de un prop con la transformación `t` y la caja `caja_local`.
static func medir(terreno: Terreno3D, t: Transform3D, caja_local: AABB) -> Dictionary:
	var apoyo := t.origin.y + desfase(t, caja_local)
	if terreno == null or not terreno.dentro(t.origin):
		return {"suelo": 0.0, "apoyo": apoyo, "diferencia": 0.0, "estado": Estado.FUERA}
	var suelo := terreno.altura_en(t.origin)
	var d := apoyo - suelo
	var e := Estado.APOYADO
	if d >= TOLERANCIA:
		e = Estado.FLOTANDO
	elif d <= -TOLERANCIA:
		e = Estado.ENTERRADO
	return {"suelo": suelo, "apoyo": apoyo, "diferencia": d, "estado": e}


## La transformación con el punto de apoyo en el suelo (igual si está fuera del terreno).
static func al_suelo(terreno: Terreno3D, t: Transform3D, caja_local: AABB) -> Transform3D:
	if terreno == null or not terreno.dentro(t.origin):
		return t
	var o := t.origin
	o.y = terreno.altura_en(o) - desfase(t, caja_local)
	return Transform3D(t.basis, o)


## «apoyado», «flotando +3,5», «enterrado −2» (para el inspector).
static func texto(m: Dictionary) -> String:
	match int(m.get("estado", Estado.FUERA)):
		Estado.APOYADO:
			return "apoyado"
		Estado.FLOTANDO:
			return "flotando +%s" % _num(m["diferencia"])
		Estado.ENTERRADO:
			return "enterrado −%s" % _num(-float(m["diferencia"]))
	return "fuera del terreno"


static func _num(x: float) -> String:
	var r := snappedf(x, 0.1)
	return str(int(r)) if is_equal_approx(r, roundf(r)) else String.num(r, 1).replace(".", ",")
