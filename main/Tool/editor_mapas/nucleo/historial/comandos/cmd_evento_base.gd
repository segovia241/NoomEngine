## Base de los comandos que cambian qué eventos hay (crear, borrar, duplicar, pegar): la primera
## vez que se hace, aplica el cambio (`_aplicar`) entre dos fotos de la estructura del documento
## (EventosInstantanea); deshacer vuelve a la de antes y rehacer a la de después. Así el texto
## queda byte a byte como estaba (y los nodos recuperados son los mismos objetos: el mismo
## EventoDoc para el inspector y la selección). Paquete 2A.
class_name CmdEventoBase
extends Comando

var _antes: EventosInstantanea
var _despues: EventosInstantanea
var _hecho: bool = false
## Secciones [node] de los eventos que deja el comando (los creados, pegados o duplicados).
var _secciones_nuevas: Array[TscnSeccion] = []


func hacer(mapa: MapaDoc) -> void:
	if not _hecho:
		_antes = EventosInstantanea.de(mapa.doc)
		_aplicar(mapa)
		_despues = EventosInstantanea.de(mapa.doc)
		_hecho = true
	else:
		_despues.restaurar(mapa.doc)
	EventosMapa.sincronizar(mapa)
	mapa.eventos_cambiados.emit()


func deshacer(mapa: MapaDoc) -> void:
	if not _hecho:
		return
	_antes.restaurar(mapa.doc)
	EventosMapa.sincronizar(mapa)
	mapa.eventos_cambiados.emit()


## Tras hacer(): los eventos nuevos (para elegirlos en la sesión). Vacío en borrar.
func creados(mapa: MapaDoc) -> Array[EventoDoc]:
	var r: Array[EventoDoc] = []
	for s in _secciones_nuevas:
		if s in mapa.doc.secciones:
			r.append(EventosMapa.evento_de(mapa, s))
	return r


func vacio() -> bool:
	return false


## La subclase cambia el documento (con EventosMapa / TscnDocumento).
func _aplicar(_mapa: MapaDoc) -> void:
	pass
