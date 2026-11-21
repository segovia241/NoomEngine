## Pila de deshacer de un mapa abierto (CONTRATOS.md, 5.2), como el QUndoStack de Porymap.
##
## - `ejecutar` hace el comando y lo apila; `apilar_hecho` apila uno que ya se aplicó (vista en
##   vivo). Un comando vacío no se apila. Apilar descarta lo que se podía rehacer.
## - Fusión: entre `abrir_fusion` (al pulsar) y `cerrar_fusion` (al soltar), los comandos del mismo
##   id != 0 se funden en la entrada que abrió el trazo. Deshacer, rehacer, ir_a, marcar_guardado y
##   limpiar cortan la fusión (lo siguiente empieza otra entrada). Nunca se funde con una entrada
##   anterior a `abrir_fusion`.
## - Marca de guardado: el índice que coincide con el archivo. Si se pierde (se descarta por el
##   tope o se sobrescribe lo que se podía rehacer) el mapa queda sucio hasta el próximo guardado.
##   Cuando cambia `sucio()`, se llama a `mapa.marcar_sucio`.
class_name Historial
extends RefCounted

## Tras ejecutar, deshacer, rehacer, ir_a, marcar_guardado o limpiar.
signal cambiado

## Índice guardado que ya no se puede alcanzar.
const _INALCANZABLE := -1

var mapa: MapaDoc
## Entradas máximas; las viejas se descartan (y el guardado deja de alcanzarse).
var tope: int = 200

var _pila: Array[Comando] = []
var _indice: int = 0
var _guardado: int = 0
var _fusion_abierta: bool = false
## La última entrada se abrió en la fusión actual y puede absorber los siguientes.
var _fusionable: bool = false
var _sucio: bool = false


func _init(mapa_doc: MapaDoc) -> void:
	mapa = mapa_doc


## c.hacer(mapa) y apila (o fusiona con el último).
func ejecutar(c: Comando) -> void:
	if c == null or c.vacio():
		return
	c.hacer(mapa)
	_apilar(c)


## Apila uno ya aplicado (vista en vivo); mismas reglas de fusión.
func apilar_hecho(c: Comando) -> void:
	if c == null or c.vacio():
		return
	_apilar(c)


## Al pulsar: los siguientes del mismo id se funden en uno.
func abrir_fusion() -> void:
	_fusion_abierta = true
	_fusionable = false


## Al soltar.
func cerrar_fusion() -> void:
	_fusion_abierta = false
	_fusionable = false


## false si no había nada.
func deshacer() -> bool:
	if not _deshacer_uno():
		return false
	_tras_cambio()
	return true


func rehacer() -> bool:
	if not _rehacer_uno():
		return false
	_tras_cambio()
	return true


func puede_deshacer() -> bool:
	return _indice > 0


func puede_rehacer() -> bool:
	return _indice < _pila.size()


## El punto actual es el del archivo.
func marcar_guardado() -> void:
	_guardado = _indice
	_fusionable = false
	_tras_cambio()


## El punto actual no es el guardado.
func sucio() -> bool:
	return _indice != _guardado


## Nombres, de la más vieja a la más nueva.
func entradas() -> PackedStringArray:
	var nombres := PackedStringArray()
	for c in _pila:
		nombres.append(c.nombre())
	return nombres


## Entradas hechas (0 = nada).
func indice() -> int:
	return _indice


## Deshace o rehace hasta dejar `destino` entradas hechas (ventana de historial, K3).
func ir_a(destino: int) -> void:
	if destino < 0 or destino > _pila.size():
		push_error("Historial.ir_a: índice %d fuera de 0..%d" % [destino, _pila.size()])
		return
	while _indice > destino:
		_deshacer_uno()
	while _indice < destino:
		_rehacer_uno()
	_fusionable = false
	_tras_cambio()


## Vacía la pila. El estado actual pasa a ser el inicial (guardado si no estaba sucio).
func limpiar() -> void:
	var estaba_sucio := sucio()
	_pila.clear()
	_indice = 0
	_guardado = _INALCANZABLE if estaba_sucio else 0
	_fusionable = false
	_tras_cambio()


func _apilar(c: Comando) -> void:
	# Lo que se podía rehacer se pierde (y con ello, el guardado si estaba ahí).
	if _indice < _pila.size():
		_pila.resize(_indice)
		if _guardado > _indice:
			_guardado = _INALCANZABLE
		_fusionable = false
	if _fusion_abierta and _fusionable and _indice > 0:
		var ultimo := _pila[_indice - 1]
		if ultimo.id != Comando.Id.NINGUNO and ultimo.id == c.id and ultimo.fusionar(c):
			if _guardado == _indice:
				_guardado = _INALCANZABLE
			_tras_cambio()
			return
	_pila.append(c)
	_indice += 1
	_fusionable = _fusion_abierta
	var maximo := maxi(tope, 1)
	while _pila.size() > maximo:
		_pila.remove_at(0)
		_indice -= 1
		_guardado = _INALCANZABLE if _guardado <= 0 else _guardado - 1
	_tras_cambio()


func _deshacer_uno() -> bool:
	if _indice == 0:
		return false
	_indice -= 1
	_pila[_indice].deshacer(mapa)
	_fusionable = false
	return true


func _rehacer_uno() -> bool:
	if _indice >= _pila.size():
		return false
	_pila[_indice].hacer(mapa)
	_indice += 1
	_fusionable = false
	return true


func _tras_cambio() -> void:
	var s := sucio()
	if s != _sucio:
		_sucio = s
		if mapa != null:
			mapa.marcar_sucio(s)
	cambiado.emit()
