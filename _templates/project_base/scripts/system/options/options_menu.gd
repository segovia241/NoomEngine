class_name OptionsMenu
extends Control
## Opciones (scenes/system/options/options_menu.tscn): la pantalla de opciones de Pokémon
## Black 2 / White 2 (pokebw2 src/ov140/config_panel.c), con sus gráficos
## (tools/rpg/build_start_menu_assets.py): barra del título, filas que se desplazan con el nombre
## y los valores, la explicación de la fila del cursor abajo y los botones CONFIRMAR y SALIR.
## Al salir con cambios pregunta si se guardan («Would you like to make these changes?»).
##
## Las filas son `entries` (OptionEntry): se añaden, quitan y ordenan en el inspector, y cada una
## es un ajuste de GameSettings. Vienen las de B2W2 (velocidad del texto, animaciones de combate,
## sonido estéreo/mono) y volúmenes (general, música, efectos, gritos), idioma y pantalla
## completa. Los cambios se ven y se oyen al momento; CONFIRMAR los guarda
## (user://settings.cfg) y SALIR sin guardar los deshace.
##
## Se abre desde el menú de inicio (StartMenuEntry.open_scene) o encima de cualquier escena:
##   OptionsMenu.open_overlay(self).closed.connect(func(saved): ...)
##
## ↑/↓: fila.  ←/→ (o A): cambiar el valor.  Start: confirmar.  B: salir.

signal closed(saved: bool)
signal setting_changed(setting: String, value: Variant)

const DEFAULT_SCENE := "res://scenes/system/options/options_menu.tscn"

@export var entries: Array[OptionEntry] = []
@export var row_scene: PackedScene
## Texto del título y de los botones.
@export var title_text := "OPTIONS_TITLE"
@export var confirm_text := "OPTIONS_CONFIRM"
@export var quit_text := "OPTIONS_QUIT"
## Explicación de los botones.
@export_multiline var confirm_description := "OPTIONS_CONFIRM_HELP"
@export_multiline var quit_description := "OPTIONS_QUIT_HELP"
## Píxeles entre filas y margen que el desplazamiento deja al cursor.
@export var row_spacing := 4.0
@export var scroll_time := 0.05
## Latido del cursor (B2W2 hace latir el color del borde): segundos por vuelta.
@export var pulse_period := 1.2
@export var dialog_scene := MenuDialog.DEFAULT_SCENE

@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_change: AudioStream
@export var sound_select: AudioStream
@export var sound_cancel: AudioStream

var rows: Array[OptionRow] = []
## Fila del cursor; rows.size() = la de los botones.
var cursor := 0
## Botón del cursor en la fila de los botones (0 confirmar, 1 salir).
var button := 0
var busy := false

var _initial := {}
var _t := 0.0
var _scroll_tween: Tween


## Abre las Opciones encima de `host` (en su propia capa) y devuelve la pantalla.
static func open_overlay(host: Node, scene_path: String = DEFAULT_SCENE) -> OptionsMenu:
	var layer := CanvasLayer.new()
	layer.layer = 30
	host.add_child(layer)
	var s: OptionsMenu = (load(scene_path) as PackedScene).instantiate()
	layer.add_child(s)
	s.closed.connect(func(_saved: bool) -> void: layer.queue_free())
	return s


func _ready() -> void:
	RpgInput.ensure_actions()
	GameSettings.ensure()
	_initial = GameSettings.snapshot()
	var y := 0.0
	for e in entries:
		if e == null or row_scene == null:
			continue
		var row := row_scene.instantiate() as OptionRow
		%Rows.add_child(row)
		row.position = Vector2(0, y)
		row.setup(e, _read(e))
		y += row.size.y + row_spacing
		rows.append(row)
	_refresh_texts()
	_move(0, false)


func _process(delta: float) -> void:
	_t += delta
	var k := 0.5 + 0.5 * sin(_t * TAU / maxf(pulse_period, 0.01))
	for i in rows.size():
		rows[i].get_node("%Frame").self_modulate = Color(1, 1, 1).lerp(Color(1.35, 1.35, 1.35), k) if i == cursor else Color(1, 1, 1)
	for b in 2:
		var node := (%Confirm if b == 0 else %Quit) as CanvasItem
		node.self_modulate = Color(1, 1, 1).lerp(Color(1.35, 1.35, 1.35), k) if cursor == rows.size() and button == b else Color(0.75, 0.75, 0.75)


## True si algo cambió desde que se abrió.
func has_changes() -> bool:
	var now := GameSettings.snapshot()
	for k in _initial:
		if now.get(k) != _initial[k]:
			return true
	return false


## Guarda y cierra.
func confirm() -> void:
	GameSettings.save()
	_play(sound_select)
	_close(true)


## Sale: si hay cambios, pregunta si se guardan; si no, los deshace.
func quit() -> void:
	if has_changes() and not dialog_scene.is_empty():
		busy = true
		var ok: bool = await MenuDialog.ask(self, "OPTIONS_TITLE", "OPTIONS_SAVE_CHANGES", "DIALOG_YES", "DIALOG_NO", dialog_scene)
		busy = false
		if ok:
			confirm()
			return
	GameSettings.restore(_initial)
	_play(sound_cancel)
	_close(false)


## Cambia el valor de una fila (dir = -1 o 1).
func change(row_index: int, dir: int) -> void:
	var row := rows[row_index]
	var v: Variant = row.entry.stepped(row.current, dir)
	if v == row.current:
		return
	GameSettings.set_value(row.entry.setting, v)
	row.set_value(v)
	_play(sound_change)
	setting_changed.emit(row.entry.setting, v)
	if row.entry.setting == "language":
		_refresh_texts()


func _read(e: OptionEntry) -> Variant:
	var v: Variant = GameSettings.value(e.setting)
	if e.setting == "language" and String(v) == "":
		v = NovaLanguage.current()
	return v


func _refresh_texts() -> void:
	(%Title as Label).text = tr(title_text)
	(%ConfirmLabel as Label).text = tr(confirm_text)
	(%QuitLabel as Label).text = tr(quit_text)
	for r in rows:
		r.refresh()
	_show_description()


func _show_description() -> void:
	var text := ""
	if cursor < rows.size():
		text = rows[cursor].entry.description
	else:
		text = confirm_description if button == 0 else quit_description
	(%Description as Label).text = tr(text)


func _unhandled_input(event: InputEvent) -> void:
	if busy or not visible:
		return
	var on_buttons := cursor == rows.size()
	if event.is_action_pressed(&"nova_up", true):
		_go(cursor - 1)
	elif event.is_action_pressed(&"nova_down", true):
		_go(cursor + 1)
	elif event.is_action_pressed(&"nova_left", true) or event.is_action_pressed(&"nova_right", true):
		var dir := -1 if event.is_action_pressed(&"nova_left", true) else 1
		get_viewport().set_input_as_handled()
		if on_buttons:
			if button != clampi(button + dir, 0, 1):
				button = clampi(button + dir, 0, 1)
				_play(sound_cursor)
				_show_description()
		else:
			change(cursor, dir)
	elif event.is_action_pressed(&"nova_a"):
		get_viewport().set_input_as_handled()
		if on_buttons:
			if button == 0:
				confirm()
			else:
				quit()
		else:
			var row := rows[cursor]
			# A recorre los valores (vuelve al primero tras el último).
			if row.entry.kind == OptionEntry.Kind.CHOICE and row.entry.index_of(row.current) == row.entry.choice_count() - 1:
				change(cursor, -(row.entry.choice_count() - 1))
			else:
				change(cursor, 1)
	elif event.is_action_pressed(&"nova_start"):
		get_viewport().set_input_as_handled()
		confirm()
	elif event.is_action_pressed(&"nova_b"):
		get_viewport().set_input_as_handled()
		quit()


func _go(index: int) -> void:
	get_viewport().set_input_as_handled()
	var next := clampi(index, 0, rows.size())
	if next != cursor:
		_play(sound_cursor)
		_move(next, true)


func _move(index: int, animate: bool) -> void:
	cursor = clampi(index, 0, rows.size())
	for i in rows.size():
		rows[i].set_selected(i == cursor)
	_show_description()
	if cursor < rows.size():
		_scroll_to(rows[cursor], animate)


func _scroll_to(row: Control, animate: bool) -> void:
	var view_h: float = (%Viewport as Control).size.y
	var list := %Rows as Control
	var top := row.position.y + list.position.y
	var bottom := top + row.size.y
	var target := list.position.y
	if top < 0.0:
		target -= top
	elif bottom > view_h:
		target -= bottom - view_h
	target = minf(target, 0.0)
	if _scroll_tween != null:
		_scroll_tween.kill()
	if animate and scroll_time > 0.0:
		_scroll_tween = create_tween()
		_scroll_tween.tween_property(list, "position:y", target, scroll_time)
	else:
		list.position.y = target


func _play(stream: AudioStream) -> void:
	if stream != null:
		%Sfx.stream = stream
		%Sfx.play()


func _close(saved: bool) -> void:
	busy = true
	var sfx := %Sfx as AudioStreamPlayer
	if sfx.playing:
		# El sonido sigue aunque la pantalla se cierre.
		sfx.reparent(get_tree().root)
		sfx.finished.connect(sfx.queue_free)
	hide()
	queue_free()
	closed.emit(saved)
