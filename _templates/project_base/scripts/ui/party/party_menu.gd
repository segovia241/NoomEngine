class_name PartyMenu
extends Control
## El menú de la lista del equipo de B2W2 (plist_menu.c con app_taskmenu.c): una columna de botones
## anclada abajo a la derecha, el de abajo el último. El activo lleva el marco claro con su color que
## late (AppTaskMenu_PulseCursorColor); los demás, el oscuro. Escena plantilla:
## scenes/ui/party/party_menu.tscn (el aspecto de los botones, en `boton_scene`).
##
## Coordenadas en píxeles de la DS. `abrir(entradas)` con [{"texto", "id"}]; emite `elegido(id)` o
## `cancelado` (B). PartyScreen le pasa las teclas con `teclas()`.

signal elegido(id: StringName)
signal cancelado

## Ancho y alto de cada botón (PokeListMenu_Open: 13 × 3 piezas; el de Sí/No, 8 × 3).
@export var ancho := 104
@export var alto := 24
## Textura del botón inactivo y del activo en los dos extremos del latido (marcos de 3×3 piezas de 8).
@export var textura_inactivo: Texture2D = preload("res://graphics/ui/equipo/menu_boton.png")
@export var textura_activo_brillo: Texture2D = preload("res://graphics/ui/equipo/menu_boton_activo_brillo.png")
@export var textura_activo_apagado: Texture2D = preload("res://graphics/ui/equipo/menu_boton_activo_apagado.png")
## Dónde empieza el texto dentro del botón (TEXT_X, TEXT_Y).
@export var margen_texto := Vector2(10, 6)
@export var fuente: Font = preload("res://graphics/ui/mensajes/fuente_bw2.fnt")
@export var tam_fuente := 15
@export var material_texto: ShaderMaterial
## Fotogramas de una vuelta del latido (0x400 de 0x10000 por fotograma).
@export var fotogramas_latido := 64
@export var sonido_cursor: AudioStream
@export var sonido_elegir: AudioStream
@export var sonido_cancelar: AudioStream

var entradas: Array = []
var cursor := 0
var _botones: Array[Control] = []
var _angulo := 0


## Abre el menú con estas entradas ({"texto": String, "id": StringName}), el cursor en `inicial`.
func abrir(lista: Array, inicial := 0) -> void:
	entradas = lista
	cursor = clampi(inicial, 0, maxi(0, lista.size() - 1))
	_angulo = 0
	for b in _botones:
		b.queue_free()
	_botones.clear()
	for i in lista.size():
		_botones.append(_boton(String(lista[i].get("texto", ""))))
	_colocar()
	visible = true
	_pintar()


func cerrar() -> void:
	visible = false


func esta_abierto() -> bool:
	return visible


## Lee las teclas (máscaras de RpgInput nuevas en este fotograma).
func teclas(nuevas: int) -> void:
	if not visible or entradas.is_empty():
		return
	if nuevas & RpgInput.UP:
		cursor = (cursor - 1 + entradas.size()) % entradas.size()
		_sonar(sonido_cursor)
		_pintar()
	elif nuevas & RpgInput.DOWN:
		cursor = (cursor + 1) % entradas.size()
		_sonar(sonido_cursor)
		_pintar()
	elif nuevas & RpgInput.A:
		_sonar(sonido_elegir)
		elegido.emit(StringName(entradas[cursor].get("id", "")))
	elif nuevas & RpgInput.B:
		_sonar(sonido_cancelar)
		cancelado.emit()


func _boton(texto: String) -> Control:
	var b := NinePatchRect.new()
	b.patch_margin_left = 8
	b.patch_margin_top = 8
	b.patch_margin_right = 8
	b.patch_margin_bottom = 8
	b.size = Vector2(ancho, alto)
	b.texture = textura_inactivo
	b.mouse_filter = Control.MOUSE_FILTER_STOP
	var l := Label.new()
	l.text = texto
	l.position = margen_texto
	l.add_theme_font_override("font", fuente)
	l.add_theme_font_size_override("font_size", tam_fuente)
	l.material = material_texto
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	var i := _botones.size()
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			cursor = i
			_pintar()
			_sonar(sonido_elegir)
			elegido.emit(StringName(entradas[i].get("id", ""))))
	add_child(b)
	return b


## Los botones, de arriba abajo, con el último en la esquina de abajo a la derecha del menú
## (APP_TASKMENU_POS_BOTTOM_RIGHT).
func _colocar() -> void:
	var n := _botones.size()
	for i in n:
		_botones[i].position = Vector2(size.x - ancho, size.y - alto * (n - i))


func _pintar() -> void:
	for i in _botones.size():
		_botones[i].texture = textura_activo_apagado if i == cursor else textura_inactivo


func _physics_process(_d: float) -> void:
	if not visible or _botones.is_empty():
		return
	# El color del activo late con un coseno (AppTaskMenu_PulseCursorColor): mezcla de los dos extremos.
	_angulo = (_angulo + 1) % fotogramas_latido
	var t := (cos(TAU * _angulo / fotogramas_latido) + 1.0) / 2.0
	var b := _botones[cursor] as NinePatchRect
	if not b.has_node("Brillo"):
		var capa := NinePatchRect.new()
		capa.name = "Brillo"
		capa.patch_margin_left = 8
		capa.patch_margin_top = 8
		capa.patch_margin_right = 8
		capa.patch_margin_bottom = 8
		capa.size = b.size
		capa.mouse_filter = Control.MOUSE_FILTER_IGNORE
		capa.show_behind_parent = false
		b.add_child(capa)
		b.move_child(capa, 0)
	for o in _botones:
		var capa_o := o.get_node_or_null("Brillo") as NinePatchRect
		if capa_o != null:
			capa_o.visible = o == b
	var capa2 := b.get_node("Brillo") as NinePatchRect
	# Debajo el apagado y encima el brillante con la proporción del latido.
	b.texture = textura_activo_apagado
	capa2.texture = textura_activo_brillo
	capa2.modulate.a = t


func _sonar(s: AudioStream) -> void:
	if s == null:
		return
	var p := get_node_or_null("Sonido") as AudioStreamPlayer
	if p == null:
		p = AudioStreamPlayer.new()
		p.name = "Sonido"
		p.bus = &"SFX"
		add_child(p)
	p.stream = s
	p.play()
