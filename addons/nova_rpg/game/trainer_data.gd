@tool
class_name TrainerData
extends Resource
## Un entrenador del juego (como gTrainers de pokeemerald): su nombre, su equipo y su premio.
## Va en res://data/trainers/<id>.tres; en los scripts .pks se nombra TRAINER_<ID>
## (data/trainers/joven_teo.tres = TRAINER_JOVEN_TEO):
##   trainerbattle_single(TRAINER_JOVEN_TEO, "¡Luchemos!", "¡Vaya! ¡Qué fuerte eres!")
## Se crea en el FileSystem: clic derecho > Create New > Resource > TrainerData.

## Clase del entrenador («Joven», «Dominguera»...). Va delante del nombre: «Joven Teo».
@export var trainer_class := ""
@export var trainer_name := ""
## Equipo en el formato de exportación de Showdown (el mismo que wild_team de la escena de combate).
@export_multiline var team := ""
## Dinero que da al perderlo.
@export var prize_money := 0
## Lo que dice al perder (si el script no pone otro texto de derrota).
@export_multiline var lose_text := ""
## Formato del simulador ("" = el de la escena de combate; p. ej. "gen9randomdoublesbattle").
@export var battle_format := ""


func display_name() -> String:
	if trainer_class.is_empty():
		return trainer_name
	return "%s %s" % [trainer_class, trainer_name]
