class_name ComandoPincel3D
extends Comando3D
## Un trazo del pincel o de la goma (Pincel3D): las instancias que pone y los props que quita, todo
## de una vez, así que deshacer quita el trazo entero.

## [[modelo (res://), Transform3D], ...]
var nuevos: Array = []
var borrar: PackedStringArray = PackedStringArray()
## Nombres de los props creados (tras aplicar).
var creados: PackedStringArray = PackedStringArray()


func aplicar(doc: Mapa3DDoc) -> void:
	creados.clear()
	for n in borrar:
		doc.quitar(n)
	var siguiente := {}   # base -> primer número que puede estar libre
	for par: Array in nuevos:
		var modelo: String = par[0]
		var base := modelo.get_base_dir().get_file().validate_node_name().replace(" ", "_")
		var i: int = siguiente.get(base, 0)
		while doc.tiene("%s_%02d" % [base, i]):
			i += 1
		siguiente[base] = i + 1
		var hecho := doc.anadir("%s_%02d" % [base, i], modelo, par[1])
		if not hecho.is_empty():
			creados.append(hecho)


func nombre() -> String:
	if not nuevos.is_empty():
		var m: String = nuevos[0][0]
		return "Pintar %d × %s" % [nuevos.size(), m.get_base_dir().get_file()]
	return "Borrar %d props" % borrar.size()
