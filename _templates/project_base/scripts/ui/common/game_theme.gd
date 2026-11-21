class_name GameTheme
extends RefCounted
## El tema del juego (res://themes/juego.tres): el de los menús de herramientas (el de depuración,
## F6) y los paneles internos hechos por código (tienda, guardar). Pixel art a 640×360: estilos sin
## suavizado y la letra de la DS. Ver docs/TEMA_JUEGO.md.
##
##   GameTheme.apply(mi_control)              # el control y sus hijos usan el tema
##   control.theme_type_variation = GameTheme.TITULO
##
## Cada fangame lo cambia en su proyecto: themes/juego.tres en el editor de temas de Godot (colores,
## estilos, tamaño de letra y variantes) y los iconos de graphics/ui/theme/. Para usar otro archivo,
## cambia PATH o asigna `GameTheme.override` antes de abrir los menús.

const PATH := "res://themes/juego.tres"

## Variantes (theme_type_variation) que trae el tema.
const PANEL_HERRAMIENTA := &"PanelHerramienta"   ## PanelContainer: ventana de herramienta (depuración)
const TITULO := &"TituloHerramienta"              ## Label: título de la herramienta
const TENUE := &"EtiquetaTenue"                   ## Label: explicaciones, texto secundario
const ESTADO := &"EtiquetaEstado"                 ## Label: línea de estado («Añadido...»)
const BOTON_PRINCIPAL := &"BotonPrincipal"        ## Button: la acción principal de una pestaña
const BOTON_ALTERNAR := &"BotonAlternar"          ## Button: interruptor de una rejilla (clima...)
const PANEL_MENSAJE := &"PanelMensaje"            ## PanelContainer: caja blanca de la DS
const ETIQUETA_MENSAJE := &"EtiquetaMensaje"      ## Label: texto oscuro de PanelMensaje
const VARIANTES: Array[StringName] = [PANEL_HERRAMIENTA, TITULO, TENUE, ESTADO, BOTON_PRINCIPAL,
	BOTON_ALTERNAR, PANEL_MENSAJE, ETIQUETA_MENSAJE]

## Otro tema para todo el juego (si no es null, se usa en vez de PATH).
static var override: Theme = null
static var _cache: Theme = null


## El tema listo para usar (cargado una vez). La letra se deja sin suavizado ni posicionamiento de
## subpíxel, para que se vea en píxeles al escalar la ventana. null si no existe el archivo.
static func get_theme() -> Theme:
	if override != null:
		return override
	if _cache != null:
		return _cache
	if not ResourceLoader.exists(PATH):
		return null
	var base := load(PATH) as Theme
	if base == null:
		return null
	# Copia (para no tocar el recurso del disco si se edita en el editor) con la letra en píxeles.
	_cache = base.duplicate() as Theme
	var f := _cache.default_font as FontFile
	if f != null:
		f = f.duplicate() as FontFile
		f.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		f.hinting = TextServer.HINTING_NONE
		f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		_cache.default_font = f
	return _cache


## Pone el tema del juego en `control` (y así en todos sus hijos, también los menús emergentes).
static func apply(control: Control) -> void:
	var t := get_theme()
	if t != null and control != null:
		control.theme = t
