class_name Comando3D
extends RefCounted
## Un cambio de un mapa 3D que se puede deshacer. Solo hace falta `aplicar` (con las funciones de
## Mapa3DDoc) y `nombre`: Historial3D guarda el texto de la escena antes y después, y deshacer o
## rehacer vuelven a ese texto (byte a byte). Para una operación nueva, una subclase más.
##
## Las de serie están aquí abajo: Crear, Borrar, Transformar (mover / girar / subir) y Duplicar.

## Texto de la escena antes y después (los pone el historial).
var antes: String = ""
var despues: String = ""
## Y el JSON del mapa (warps, cabecera), en texto (lo pone el historial).
var antes_info: String = ""
var despues_info: String = ""


func aplicar(_doc: Mapa3DDoc) -> void:
	pass


func nombre() -> String:
	return "Cambio"


## Añade un prop de `modelo` (res://) con la transformación `t`.
class Crear extends Comando3D:
	var modelo: String
	var transform: Transform3D
	var base: String
	## Nombre del prop creado (tras aplicar).
	var creado: String = ""

	func _init(modelo_res: String, t: Transform3D, nombre_base: String = "") -> void:
		modelo = modelo_res
		transform = t
		base = nombre_base if not nombre_base.is_empty() else modelo_res.get_base_dir().get_file()

	func aplicar(doc: Mapa3DDoc) -> void:
		creado = doc.anadir(doc.nombre_libre(base), modelo, transform)

	func nombre() -> String:
		return "Añadir %s" % base


## Quita los props `nombres`.
class Borrar extends Comando3D:
	var nombres: PackedStringArray

	func _init(lista: PackedStringArray) -> void:
		nombres = lista

	func aplicar(doc: Mapa3DDoc) -> void:
		for n in nombres:
			doc.quitar(n)

	func nombre() -> String:
		return "Borrar %s" % (nombres[0] if nombres.size() == 1 else "%d props" % nombres.size())


## Pone a cada prop su transformación nueva: {nombre: Transform3D}. Mover, girar o subir.
class Transformar extends Comando3D:
	var nuevas: Dictionary
	var texto: String

	func _init(cambios: Dictionary, nombre_texto: String = "Mover") -> void:
		nuevas = cambios
		texto = nombre_texto

	func aplicar(doc: Mapa3DDoc) -> void:
		for n: String in nuevas:
			doc.poner_transform(n, nuevas[n])

	func nombre() -> String:
		return texto


## Copia los props `nombres` desplazados `desplazamiento`. `creados`: los nombres nuevos.
class Duplicar extends Comando3D:
	var nombres: PackedStringArray
	var desplazamiento: Vector3
	var creados: PackedStringArray = PackedStringArray()

	func _init(lista: PackedStringArray, d: Vector3) -> void:
		nombres = lista
		desplazamiento = d

	func aplicar(doc: Mapa3DDoc) -> void:
		creados.clear()
		for n in nombres:
			var p := doc.prop(n)
			if p.is_empty():
				continue
			var t: Transform3D = p["transform"]
			t.origin += desplazamiento
			var base := n.rstrip("0123456789").trim_suffix("_")
			creados.append(doc.anadir(doc.nombre_libre(base), p["modelo"], t))

	func nombre() -> String:
		return "Duplicar %s" % (nombres[0] if nombres.size() == 1 else "%d props" % nombres.size())
