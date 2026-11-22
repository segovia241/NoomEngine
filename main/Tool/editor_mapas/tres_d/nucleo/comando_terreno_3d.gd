class_name ComandoTerreno3D
extends Comando3D
## Un trazo del pincel de terreno (Subir, Bajar, Aplanar, Pintar, Rampa, Escalera, Quitar): pone en la
## escena la capa de terreno editable como quedó al soltar el ratón. Un trazo = un paso de deshacer
## (Historial3D guarda el texto de la escena antes y después).

var capa: CapaTerreno3D
var texto: String


func _init(capa_nueva: CapaTerreno3D, nombre_texto: String = "Terreno") -> void:
	capa = capa_nueva
	texto = nombre_texto


func aplicar(doc: Mapa3DDoc) -> void:
	capa.escribir(doc)
	doc.terreno.poner_capa(CapaTerreno3D.leer(doc))
	doc.cambiado.emit()


func nombre() -> String:
	return texto
