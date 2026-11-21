## Un cambio que se puede deshacer en un mapa (CONTRATOS.md, 5.1).
##
## Cada comando se valida antes de crearlo: `hacer` y `deshacer` no fallan ni devuelven nada.
## Regla de oro: `hacer` + `deshacer` deja el `MapaDoc` exactamente como estaba, y `deshacer` +
## `hacer` lo deja como tras el primer `hacer`. Las subclases cambian el mapa solo con las
## funciones «sin historial» de `MapaDoc` (`poner_celdas`, `poner_bloques`…).
class_name Comando
extends RefCounted

## Para fusionar (como los ID_* de Porymap). 0 = no se fusiona.
enum Id { NINGUNO, PINTAR, MOVER_EVENTOS, PROPIEDAD, CONEXION_MOVER, BORDE }

var id: int = Id.NINGUNO


## Aplica el cambio (sin historial, por las funciones de MapaDoc).
func hacer(_mapa: MapaDoc) -> void:
	pass


## Deja el MapaDoc exactamente como antes de hacer().
func deshacer(_mapa: MapaDoc) -> void:
	pass


## Texto para la ventana de historial («Pintar 12 casillas»).
func nombre() -> String:
	return "Cambio"


## El historial llama a ultimo.fusionar(nuevo) si los dos tienen el mismo id != 0 y la fusión está
## abierta. true = «me lo quedo» (ultimo ya incluye lo de nuevo; nuevo ya está hecho).
func fusionar(_otro: Comando) -> bool:
	return false


## Rutas de otros mapas que también cambia (espejo de conexiones). Por defecto, ninguno.
func otros_mapas() -> PackedStringArray:
	return PackedStringArray()


## No cambia nada (el historial no lo apila).
func vacio() -> bool:
	return false
