class_name NovaTemp
## Carpeta de trabajo de las pruebas y herramientas (proyectos de usar y tirar, capturas...).
##
## No es /tmp: en este equipo /tmp es un tmpfs (vive en la RAM) y los proyectos que dejan las pruebas
## (40-50 MB cada uno) llegaban a llenar la memoria y el swap. Por defecto es
## `~/.cache/nova_pruebas` (OS.get_cache_dir(), en disco); otra con la variable de entorno
## NOVA_TEMP_DIR. Se puede borrar entera cuando no corra ninguna prueba.
## (Godot no hace caso de TMPDIR: OS.get_temp_dir() siempre da /tmp.)

const ENV := "NOVA_TEMP_DIR"


static func dir() -> String:
	var d := OS.get_environment(ENV)
	if d.is_empty():
		d = OS.get_cache_dir().path_join("nova_pruebas")
	DirAccess.make_dir_recursive_absolute(d)
	return d
