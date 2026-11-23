class_name ComandoTiles3D
extends Comando3D
## Un trazo de las herramientas de tiles 3D (pincel, goma, relleno, rectángulo, altura, rampa,
## colisión): pone en la escena los tiles como quedaron al soltar el ratón. Un trazo = un paso de
## deshacer (Historial3D guarda el texto de la escena antes y después).

var rejilla: RejillaTiles3D
var texto: String


func _init(r: RejillaTiles3D, nombre_texto: String = "Tiles") -> void:
	rejilla = r
	texto = nombre_texto


func aplicar(doc: Mapa3DDoc) -> void:
	Tiles3DDoc.escribir(doc, rejilla)
	doc.terreno.poner_tiles(Tiles3DDoc.leer(doc))
	doc.cambiado.emit()


func nombre() -> String:
	return texto
