## Duplicar eventos (Ctrl+D): una copia de cada uno junto a su original (desplazada una casilla a
## la derecha, dentro del mapa), con nombre libre y local_id nuevo. Es pegar lo copiado en el mismo
## mapa. Paquete 2A (CONTRATOS.md, 8.1).
class_name CmdEventoDuplicar
extends CmdEventoPegar


## null si no hay nada que duplicar (el jugador no se duplica).
static func de_eventos(mapa: MapaDoc, eventos: Array[EventoDoc], delta: Vector2i = Vector2i(1, 0)) -> CmdEventoDuplicar:
	var datos := EventosMapa.copiar(mapa, eventos)
	if (datos["eventos"] as Array).is_empty():
		return null
	var cmd := CmdEventoDuplicar.new()
	cmd.portapapeles = datos
	cmd.desplazamiento = delta
	cmd.etiqueta = "Duplicar"
	return cmd
