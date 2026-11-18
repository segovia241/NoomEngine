class_name RpgTask
extends RefCounted
## Tarea del GBA (task.c): se ejecuta una vez por fotograma en RpgMap.step() hasta `done`.

var done: bool = false
## Mientras dure, cerrar un mensaje no devuelve los controles al jugador (la tarea los devuelve).
var keeps_controls := false


func run() -> void:
	done = true
