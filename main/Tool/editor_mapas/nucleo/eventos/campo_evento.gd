class_name CampoEvento
extends RefCounted
## Un campo de un evento para el inspector (CONTRATOS.md, 8.1). EventoDoc.campos() devuelve una
## lista de estos; las subclases de EventoDoc (ObjetoDoc, WarpDoc, DisparadorDoc, JugadorDoc) los
## rellenan con las propiedades exactas del motor (addons/nova_rpg/).
##
## Valores (los de EventoDoc.valor / poner):
##   ENTERO, ENUM → int · REAL → float · BOOL → bool · TEXTO, TEXTO_LARGO, ETIQUETA_PKS, FLAG, VAR,
##   MAPA → String · NOMBRE → StringName (RpgWarp.id) · WARP_DESTINO → StringName (target_warp) ·
##   CASILLA → Vector2 en píxeles (position; el inspector usa EventoDoc.casilla() y CmdEventoMover)
##   o Vector2i (door_offset) · TAMANO → Vector2i · RECURSO → ruta_res (String, "" = ninguno).

enum Tipo { ENTERO, REAL, BOOL, TEXTO, TEXTO_LARGO, NOMBRE, CASILLA, TAMANO, ENUM, RECURSO, ETIQUETA_PKS, MAPA, WARP_DESTINO, FLAG, VAR }

var prop: StringName                  # propiedad exacta del nodo
var etiqueta: String                  # «Movimiento»
var tipo: Tipo
var defecto: Variant
var ayuda: String = ""
var opciones: PackedStringArray = []  # ENUM: nombres (índice = valor) o «Nombre:valor»
var tipo_recurso: String = ""         # RECURSO: «RpgObjectGraphics», «Texture2D», «AudioStream»
var minimo: int = 0
var maximo: int = 0
## Grupo del inspector («Puerta», «Entrenador»…); "" = el principal. Público nuevo de 2A.
var grupo: String = ""


## Público nuevo de 2A: un campo en una línea.
static func crear(p: StringName, etq: String, t: Tipo, def: Variant, ayu: String = "") -> CampoEvento:
	var c := CampoEvento.new()
	c.prop = p
	c.etiqueta = etq
	c.tipo = t
	c.defecto = def
	c.ayuda = ayu
	return c


## Público nuevo de 2A: con rango (ENTERO).
func con_rango(mini_: int, maxi_: int) -> CampoEvento:
	minimo = mini_
	maximo = maxi_
	return self


## Público nuevo de 2A: con opciones (ENUM).
func con_opciones(o: PackedStringArray) -> CampoEvento:
	opciones = o
	return self


## Público nuevo de 2A: en un grupo del inspector.
func en_grupo(g: String) -> CampoEvento:
	grupo = g
	return self


## Público nuevo de 2A: valor de una opción ENUM (la «Nombre:valor» o su índice); -1 si no está.
func valor_opcion(i: int) -> int:
	if i < 0 or i >= opciones.size():
		return -1
	var o := opciones[i]
	var dos := o.rfind(":")
	return int(o.substr(dos + 1)) if dos >= 0 and o.substr(dos + 1).is_valid_int() else i
