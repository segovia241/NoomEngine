class_name BattleDexEntry
extends Resource
## Base de toda entrada del Dex guardada como resource en res://data/dex/<tabla>/<id>.tres.
##
## `id` es el identificador de Showdown (toID del nombre). Si un resource creado a
## mano lo deja vacío, BattleDex usa el nombre del archivo.

## Identificador (minúsculas, solo [a-z0-9]). Debe coincidir con el nombre del archivo.
@export var id: StringName = &""
@export var name: String = ""
## Número de Pokédex / índice de Showdown (0 = sin número).
@export var num: int = 0
## Generación en la que aparece (0 = desconocida).
@export var gen: int = 0
## "" = estándar; si no, el motivo de Showdown ("Past", "Future", "Unobtainable", "LGPE"...).
@export var is_nonstandard: String = ""
## Campos de Showdown que aún no tienen propiedad propia. Así no se pierde ningún dato.
@export var extra: Dictionary = {}


func get_id() -> StringName:
	if id.is_empty() and not resource_path.is_empty():
		return StringName(resource_path.get_file().get_basename())
	return id


func is_standard() -> bool:
	return is_nonstandard.is_empty()
