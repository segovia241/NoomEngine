class_name EntradaMapa
extends RefCounted
## Un mapa del proyecto en la lista del editor (lo crea ProyectoMapas.descubrir). Grupo y sección
## salen del índice (data/mapas/indice.json); el estado lo actualiza la sesión (iconos A9).

enum Estado { SIN_CARGAR, CARGADO, ABIERTO, SIN_GUARDAR, ERROR }

var ruta_res: String = ""
var nombre: String = ""               # nombre del nodo raíz
var archivo: String = ""              # «emerald_town»
var clase_raiz: StringName = &""      # &"RpgMap" o el class_name del script propio («» si es una ruta sin class_name)
var script_raiz: String = ""          # ruta_res
var grupo: String = ""                # «» = «Sin grupo»
var seccion: String = ""              # id de location («» = ninguna)
var estado: Estado = Estado.SIN_CARGAR
var error: String = ""
var fecha_mod: int = 0
