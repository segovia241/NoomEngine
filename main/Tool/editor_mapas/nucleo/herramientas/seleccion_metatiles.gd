## Lo que se pinta (CONTRATOS.md, 6.2): un rectángulo de bloques (modo metatile), de celdas de una
## capa (modo capa) o un permiso (modo colisión).
##
## El patrón encaja en la rejilla de su tamaño a partir de un origen (como Porymap, B4): la casilla
## c lleva el elemento (c - origen) módulo tam.
class_name SeleccionMetatiles
extends RefCounted

enum Tipo { BLOQUES, CELDAS, PERMISOS }

var tipo: Tipo = Tipo.BLOQUES
var tam: Vector2i = Vector2i.ONE
var bloques: Array[Bloque] = []       # BLOQUES: tam.x * tam.y, fila a fila
var con_permisos: bool = false        # BLOQUES: pintar también colisión y elevación (las del bloque)
var capa: String = ""                 # CELDAS: ruta de la capa
var celdas: Array[Vector4i] = []      # CELDAS: tam.x * tam.y
var permiso: Vector2i = Vector2i(0, 3)   # PERMISOS: (colision, elevacion)


static func de_bloque(b: Bloque) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = Tipo.BLOQUES
	s.bloques = [b.copia()]
	return s


static func de_celda(ruta_capa: String, celda: Vector4i) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = Tipo.CELDAS
	s.capa = ruta_capa
	s.celdas = [celda]
	return s


static func de_permiso(colision: int, elevacion: int) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = Tipo.PERMISOS
	s.permiso = Vector2i(colision, elevacion)
	return s


## Rectángulo de bloques (fila a fila). Público nuevo (no en el contrato), para la paleta y el
## cuentagotas.
static func de_bloques(tam_sel: Vector2i, lista: Array[Bloque], permisos: bool) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = Tipo.BLOQUES
	s.tam = tam_sel
	for b in lista:
		s.bloques.append(b.copia())
	s.con_permisos = permisos
	return s


## Rectángulo de celdas de una capa (fila a fila). Público nuevo (no en el contrato).
static func de_celdas(ruta_capa: String, tam_sel: Vector2i, lista: Array[Vector4i]) -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = Tipo.CELDAS
	s.capa = ruta_capa
	s.tam = tam_sel
	s.celdas = lista.duplicate()
	return s


## Lo que va en la casilla c si el patrón empieza en origen (encaja en la rejilla de su tamaño, B4).
## Bloque, Vector4i o Vector2i según tipo (null si la selección está vacía).
func en(c: Vector2i, origen: Vector2i) -> Variant:
	var t := Vector2i(maxi(tam.x, 1), maxi(tam.y, 1))
	var i := posmod(c.x - origen.x, t.x) + posmod(c.y - origen.y, t.y) * t.x
	match tipo:
		Tipo.BLOQUES:
			return bloques[i] if i < bloques.size() else null
		Tipo.CELDAS:
			return celdas[i] if i < celdas.size() else null
		_:
			return permiso


## 3×3 de bloques (borde + centro): la usan los smart paths (fase 4).
func es_smart_path() -> bool:
	return tipo == Tipo.BLOQUES and tam == Vector2i(3, 3) and bloques.size() == 9


## Copia independiente. Público nuevo (no en el contrato).
func copia() -> SeleccionMetatiles:
	var s := SeleccionMetatiles.new()
	s.tipo = tipo
	s.tam = tam
	for b in bloques:
		s.bloques.append(b.copia())
	s.con_permisos = con_permisos
	s.capa = capa
	s.celdas = celdas.duplicate()
	s.permiso = permiso
	return s
