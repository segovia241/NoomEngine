class_name SummaryPage
extends Control
## Una página de la ficha del Pokémon (SummaryScreen). Cada página es su escena
## (scenes/ui/summary/summary_page_*.tscn) con sus componentes colocados; su script la rellena en
## `_mostrar`. Para una página propia: una escena con un script que extienda este y añadirla a
## SummaryScreen.paginas.
##
## La ficha tiene dos estados:
##   - vista general: L / R cambian de página, arriba / abajo de Pokémon, B cierra; A entra en la
##     página si `puede_interactuar()`; el resto de botones van a `entrada_general` (p. ej. Select).
##   - dentro de la página: los botones van a `entrada`; B (o que `entrada` devuelva false) vuelve a la
##     vista general (`terminar_interaccion`).
##
## Callbacks: cada acción de una página pasa por `hacer(id, datos)`, que emite `accion` y, si la
## pantalla tiene un Callable en `acciones[id]`, lo llama en vez de lo de por defecto (que devuelva
## true para no hacer lo de por defecto). Los datos que el Pokémon no tiene se piden con `dato(clave,
## defecto)`, que pregunta a SummaryScreen.proveedor_datos.

signal accion(id: StringName, datos: Variant)

## Nombre de la página (para quien lo quiera enseñar: la ficha de Nova solo pone un cuadrito por página).
@export var titulo := "PÁGINA"
@export var icono: Texture2D
## Ayudas de los botones propios en la vista general ([botón, texto]); la pantalla añade L / R, A
## (si se puede entrar) y B.
@export var botones: Array = []
## Texto de A en la vista general cuando la página tiene algo con lo que interactuar.
@export var texto_entrar := "Elegir"
## Ayudas de los botones dentro de la página (la pantalla añade B).
@export var botones_interaccion: Array = []

## La pantalla (SummaryScreen) y el Pokémon que se ve.
var pantalla: Node
var pokemon: PartyPokemon
## Dentro de la página (lo pone la pantalla).
var interactuando := false


func mostrar(p: PartyPokemon) -> void:
	pokemon = p
	if p != null and is_inside_tree():
		_mostrar(p)


## Rellena la página (cada página lo cambia).
func _mostrar(_p: PartyPokemon) -> void:
	pass


## ¿Tiene la página algo con lo que interactuar (A entra en ella)?
func puede_interactuar() -> bool:
	return false


func empezar_interaccion() -> void:
	interactuando = true


func terminar_interaccion() -> void:
	interactuando = false


## Botones pulsados dentro de la página (máscaras de RpgInput). Devuelve false para volver a la vista
## general.
func entrada(_nuevas: int) -> bool:
	return true


## Botones de la vista general que no son L, R, arriba, abajo, A ni B. Devuelve true si los ha usado.
func entrada_general(_nuevas: int) -> bool:
	return false


## Al entrar y salir de la página.
func al_entrar() -> void:
	pass


func al_salir() -> void:
	if interactuando:
		terminar_interaccion()


func perfil() -> SummaryProfile:
	var p: Variant = pantalla.get("perfil") if pantalla != null else null
	return p if p is SummaryProfile else SummaryProfile.new()


## Un dato para la ficha que no está en PartyPokemon (o para cambiar el que hay): lo da
## SummaryScreen.proveedor_datos(pokemon, clave) si devuelve algo que no sea null.
func dato(clave: StringName, defecto: Variant) -> Variant:
	if pantalla != null and pantalla.has_method("dato"):
		return pantalla.dato(pokemon, clave, defecto)
	return defecto


## Una acción de la página: emite `accion` y llama al callback de la pantalla si lo hay. Devuelve true
## si el callback la ha resuelto (no hay que hacer lo de por defecto).
func hacer(id: StringName, datos: Variant = null) -> bool:
	accion.emit(id, datos)
	if pantalla != null and pantalla.has_method("llamar_accion"):
		return pantalla.llamar_accion(self, id, datos)
	return false


## Vuelve a pintar las ayudas de los botones (si la página las ha cambiado).
func actualizar_botones() -> void:
	if pantalla != null and pantalla.has_method("actualizar_botones"):
		pantalla.actualizar_botones()


func sonido(nombre: StringName) -> void:
	if pantalla != null and pantalla.has_method("sonido"):
		pantalla.sonido(nombre)
