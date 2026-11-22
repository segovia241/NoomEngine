extends HBoxContainer
## Selector de sprite de overworld con vista previa (paquete 2B; petición del usuario en la fase 2
## de docs/EDITOR_MAPAS_DISENO.md): enseña el sprite elegido mirando a la dirección del evento y,
## al pulsar, una rejilla con TODOS los RpgObjectGraphics del proyecto
## (ProyectoMapas.graficos_personajes(): los de data/characters/ y los de B2W2 de
## data/characters/bw2/ — Nate, Rosa, joven, chica, montañero, enfermera, dependientes, científico,
## rival, Bel), cada uno con su icono y un buscador. Elegir emite `elegido` (el inspector lo
## convierte en un CmdPropiedad de «graphics»).

signal elegido(ruta_res: String)        # «» = sin sprite

const Graficos := preload("res://main/Tool/editor_mapas/ui/inspector/graficos_overworld.gd")
const TAM_VISTA := Vector2(48, 48)
const TAM_ICONO := Vector2i(56, 56)

var proyecto: ProyectoMapas
var ruta: String = ""
var direccion: int = Graficos.SUR

var vista: TextureRect
var boton: Button
var popup: PopupPanel
var buscador: LineEdit
var lista: ItemList


func _init() -> void:
	add_theme_constant_override("separation", 8)
	var marco := PanelContainer.new()
	marco.theme_type_variation = NovaEstilo.PANEL_HUNDIDO
	marco.custom_minimum_size = TAM_VISTA + Vector2(8, 8)
	add_child(marco)
	vista = TextureRect.new()
	vista.custom_minimum_size = TAM_VISTA
	vista.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vista.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	marco.add_child(vista)
	boton = Button.new()
	boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	boton.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	boton.alignment = HORIZONTAL_ALIGNMENT_LEFT
	boton.clip_text = true
	boton.tooltip_text = "Elegir el sprite de overworld"
	boton.pressed.connect(abrir)
	add_child(boton)

	popup = PopupPanel.new()
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 8)
	caja.custom_minimum_size = Vector2(560, 440)
	popup.add_child(caja)
	caja.add_child(NovaEstilo.etiqueta("Sprite de overworld", NovaEstilo.ENCABEZADO))
	buscador = LineEdit.new()
	buscador.placeholder_text = "Buscar sprite…"
	buscador.clear_button_enabled = true
	buscador.text_changed.connect(func(_t: String) -> void: _rellenar())
	caja.add_child(buscador)
	lista = ItemList.new()
	lista.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lista.max_columns = 0
	lista.same_column_width = true
	lista.fixed_column_width = 104
	lista.icon_mode = ItemList.ICON_MODE_TOP
	lista.fixed_icon_size = TAM_ICONO
	lista.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lista.item_activated.connect(func(i: int) -> void: _al_elegir(i))
	lista.item_clicked.connect(func(i: int, _p: Vector2, b: int) -> void:
		if b == MOUSE_BUTTON_LEFT:
			_al_elegir(i))
	caja.add_child(lista)
	add_child(popup)


func preparar(p: ProyectoMapas, ruta_res: String, dir: int) -> void:
	proyecto = p
	poner(ruta_res, dir)


## Cambia lo que se enseña sin emitir (al deshacer o al elegir otro evento).
func poner(ruta_res: String, dir: int) -> void:
	ruta = ruta_res
	direccion = dir
	var g := Graficos.leer(proyecto, ruta)
	vista.texture = Graficos.icono(g, direccion)
	vista.flip_h = g != null and bool(Graficos.fotograma(g, direccion)[1])
	boton.text = Graficos.nombre_corto(ruta) if not ruta.is_empty() else "(sin sprite)"
	boton.tooltip_text = ruta if not ruta.is_empty() else "Elegir el sprite de overworld"


## Los que se pueden elegir: «» (ninguno) y los de ProyectoMapas.graficos_personajes().
func opciones() -> PackedStringArray:
	var r := PackedStringArray([""])
	if proyecto != null:
		r.append_array(proyecto.graficos_personajes())
	return r


func abrir() -> void:
	buscador.text = ""
	_rellenar()
	# Bajo el botón, pero dentro de la ventana (la columna derecha está pegada al borde).
	var r := boton.get_global_rect()
	var tam := Vector2(560, 440)
	var vis := get_viewport().get_visible_rect().size if is_inside_tree() else tam
	var pos := Vector2(minf(r.position.x, vis.x - tam.x - 8), minf(r.end.y + 4, vis.y - tam.y - 8)).max(Vector2.ZERO)
	popup.popup(Rect2i(Vector2i(pos), Vector2i(tam)))
	buscador.grab_focus()


## Elegir por código (lo mismo que pulsar en la rejilla): emite `elegido` si cambia.
func elegir(ruta_res: String) -> void:
	popup.hide()
	if ruta_res == ruta:
		return
	poner(ruta_res, direccion)
	elegido.emit(ruta_res)


func _rellenar() -> void:
	lista.clear()
	var filtro := buscador.text.strip_edges().to_lower()
	for r in opciones():
		var nombre := Graficos.nombre_corto(r) if not r.is_empty() else "(sin sprite)"
		if not filtro.is_empty() and not nombre.to_lower().contains(filtro):
			continue
		var i := lista.add_item(nombre, Graficos.icono(Graficos.leer(proyecto, r), Graficos.SUR))
		lista.set_item_metadata(i, r)
		lista.set_item_tooltip(i, r if not r.is_empty() else "Sin sprite")
		if r == ruta:
			lista.select(i)


func _al_elegir(i: int) -> void:
	elegir(str(lista.get_item_metadata(i)))
