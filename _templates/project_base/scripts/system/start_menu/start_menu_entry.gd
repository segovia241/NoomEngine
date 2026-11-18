@tool
class_name StartMenuEntry
extends Resource
## Una opción del menú de inicio (StartMenu.entries). Qué hace al elegirla, por orden:
##   1. La acción registrada con StartMenu.register_action(id, …), si hay.
##   2. Las de serie según el id: &"continue" (carga la partida y vuelve al sitio guardado) y
##      &"new_game" (avisa si ya hay partida, empieza una nueva y va a StartMenu.new_game_scene).
##   3. `open_scene`: la abre encima del menú y vuelve a él cuando la escena emite `closed`
##      (p. ej. las Opciones).
##   4. `go_to_scene`: cambia a esa escena.
## Siempre se emite antes StartMenu.item_chosen(id).

enum Show {
	ALWAYS,        ## Siempre.
	WITH_SAVE,     ## Solo si hay partida guardada (CONTINUAR).
	WITHOUT_SAVE,  ## Solo si no hay partida guardada.
	NEVER,         ## Oculta (para dejarla preparada; StartMenu.register_visibility manda).
}

## Identificador para las acciones y las señales (&"continue", &"new_game", &"options"...).
@export var id: StringName
## Texto (clave de res://translations/nova.csv o texto tal cual).
@export var text := ""
@export var show: Show = Show.ALWAYS
## Escena de la opción (un StartMenuItem). Vacío = StartMenu.default_item_scene.
@export var item_scene: PackedScene
## Escena que se abre encima del menú; tiene que emitir `closed` al terminar.
@export var open_scene: PackedScene
## Escena a la que se cambia.
@export_file("*.tscn") var go_to_scene := ""
## Marca de novedad (el «NEW» de B2W2 en las opciones nuevas).
@export var is_new := false


static func make(entry_id: StringName, entry_text: String, entry_show: Show = Show.ALWAYS) -> StartMenuEntry:
	var e := StartMenuEntry.new()
	e.id = entry_id
	e.text = entry_text
	e.show = entry_show
	return e
