## Varios comandos como uno solo (CONTRATOS.md, 5.3): se hacen en orden y se deshacen en orden
## inverso. No se fusiona (id = NINGUNO). Lo usan, por ejemplo, pegar o `EditorMapasAPI.confirmar`.
class_name CmdGrupo
extends Comando

var comandos: Array[Comando] = []
var etiqueta: String = ""


## Agrupa una copia de la lista (los comandos no se copian). Los vacíos no se guardan.
static func de(lista: Array[Comando], etiqueta_grupo: String) -> CmdGrupo:
	var g := CmdGrupo.new()
	for c in lista:
		if c != null and not c.vacio():
			g.comandos.append(c)
	g.etiqueta = etiqueta_grupo
	return g


func hacer(mapa: MapaDoc) -> void:
	for c in comandos:
		c.hacer(mapa)


func deshacer(mapa: MapaDoc) -> void:
	for i in range(comandos.size() - 1, -1, -1):
		comandos[i].deshacer(mapa)


func nombre() -> String:
	if not etiqueta.is_empty():
		return etiqueta
	if comandos.size() == 1:
		return comandos[0].nombre()
	return "Grupo de %d cambios" % comandos.size()


func otros_mapas() -> PackedStringArray:
	var rutas := PackedStringArray()
	for c in comandos:
		for r in c.otros_mapas():
			if not rutas.has(r):
				rutas.append(r)
	return rutas


func vacio() -> bool:
	for c in comandos:
		if not c.vacio():
			return false
	return true
