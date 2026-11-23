class_name Historial3D
extends RefCounted
## Deshacer y rehacer de un Mapa3DDoc. Cada comando se apila con el texto de la escena (y el del JSON
## del mapa: warps, cabecera) antes y después de aplicarse; deshacer y rehacer los vuelven a poner
## (Mapa3DDoc.poner_texto y poner_info).

signal cambiado

var doc: Mapa3DDoc
var tope := 200
var _pila: Array[Comando3D] = []
var _indice := 0
var _guardado := 0


func _init(d: Mapa3DDoc) -> void:
	doc = d


## Aplica el comando y lo apila (si no cambió nada, no se apila). Devuelve si cambió algo.
func ejecutar(c: Comando3D) -> bool:
	c.antes = doc.texto()
	c.antes_info = doc.texto_info()
	c.aplicar(doc)
	c.despues = doc.texto()
	c.despues_info = doc.texto_info()
	if c.despues == c.antes and c.despues_info == c.antes_info:
		return false
	_pila.resize(_indice)
	if _guardado > _indice:
		_guardado = -1
	_pila.append(c)
	_indice += 1
	if _pila.size() > tope:
		_pila.pop_front()
		_indice -= 1
		_guardado -= 1
	cambiado.emit()
	return true


func deshacer() -> bool:
	if _indice == 0:
		return false
	_indice -= 1
	doc.poner_info(_pila[_indice].antes_info)
	doc.poner_texto(_pila[_indice].antes)
	cambiado.emit()
	return true


func rehacer() -> bool:
	if _indice >= _pila.size():
		return false
	doc.poner_info(_pila[_indice].despues_info)
	doc.poner_texto(_pila[_indice].despues)
	_indice += 1
	cambiado.emit()
	return true


func puede_deshacer() -> bool:
	return _indice > 0


func puede_rehacer() -> bool:
	return _indice < _pila.size()


func marcar_guardado() -> void:
	_guardado = _indice
	cambiado.emit()


func sucio() -> bool:
	return _indice != _guardado


func entradas() -> PackedStringArray:
	var out := PackedStringArray()
	for c in _pila:
		out.append(c.nombre())
	return out
