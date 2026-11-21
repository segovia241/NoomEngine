class_name CampoEvento
extends RefCounted
## Un campo de un evento para el inspector (CONTRATOS.md, 8.1). EventoDoc.campos() devuelve una
## lista de estos; las subclases de EventoDoc (fase 2) los rellenan con las propiedades del motor.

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
