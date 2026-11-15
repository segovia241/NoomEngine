class_name RpgTask
extends RefCounted
## Tarea del GBA (task.c): se ejecuta una vez por fotograma en RpgMap.step() hasta `done`.

var done: bool = false


func run() -> void:
	done = true
