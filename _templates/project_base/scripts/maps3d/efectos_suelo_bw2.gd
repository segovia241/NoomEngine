@tool
class_name EfectosSueloBW2
extends Resource
## La lista de efectos de suelo de un mapa 3D (EfectoSueloBW2): el primero que encaja con el tipo
## de casilla es el que se usa. La de la plantilla, data/efectos_suelo/bw2.tres, tiene los 8 tipos
## de hierba de B2W2 (tools/rpg/build_bw2_efectos_suelo.py); para añadir uno, se añade su .tres
## aquí (los de arriba tienen preferencia).

@export var efectos: Array[EfectoSueloBW2] = []


func buscar(tipo: int) -> EfectoSueloBW2:
	for e in efectos:
		if e != null and e.encaja(tipo):
			return e
	return null
