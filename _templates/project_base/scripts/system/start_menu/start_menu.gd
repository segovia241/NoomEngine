class_name StartMenu
extends Control
## Menú de inicio, tras la pantalla de título (scenes/system/start_menu/start_menu.tscn): el de
## Pokémon Black 2 / White 2 (pokebw2 src/ov162/startmenu.c), con sus gráficos
## (tools/rpg/build_start_menu_assets.py): el fondo con la Poké Ball, las opciones en marcos que
## se desplazan para seguir al cursor, el panel grande de CONTINUAR con la partida guardada y los
## dos parpadeos de la opción elegida antes de entrar.
##
## Las opciones son `entries` (StartMenuEntry): se añaden, quitan y ordenan en el inspector. Cada
## una dice cuándo sale (siempre, con partida guardada...) y qué hace (StartMenuEntry). B2W2 tiene
## CONTINUAR, NUEVA PARTIDA, REGALO MISTERIOSO, UNOVA LINK, ajustes de conexión...; aquí vienen
## CONTINUAR, NUEVA PARTIDA y OPCIONES (que en B2W2 está en el menú de pausa), y REGALO
## MISTERIOSO preparada pero oculta.
##
## Desde código (p. ej. en un script que extienda este):
##   menu.register_action(&"mystery_gift", func(m: StartMenu) -> void: ...)   # sustituye lo que hace
##   menu.register_visibility(&"mystery_gift", func(m: StartMenu) -> bool: return tengo_regalos)
##   menu.item_chosen.connect(func(id): print(id))
##
## A / Start: elegir.  B: volver a la pantalla de título.  ↑/↓: mover el cursor.

signal item_focused(id: StringName)
signal item_chosen(id: StringName)
## Se va a empezar una partida nueva (PlayerData ya está a cero).
signal new_game_started
## Se ha cargado la partida guardada (PlayerData.current) y se va a su sitio.
signal game_continued
signal back_requested
## Se va a cambiar a una escena (antes del fundido).
signal scene_requested(path: String)

@export_group("Opciones")
@export var entries: Array[StartMenuEntry] = []
## Escena de las opciones que no dicen la suya.
@export var default_item_scene: PackedScene

@export_group("Escenas")
## Adónde lleva NUEVA PARTIDA.
@export_file("*.tscn") var new_game_scene := "res://scenes/system/new_game_intro.tscn"
## Adónde lleva CONTINUAR si la partida no tiene sitio guardado.
@export_file("*.tscn") var continue_fallback_scene := "res://scenes/maps/map_test.tscn"
## Adónde vuelve B (vacío = no se puede volver).
@export_file("*.tscn") var title_scene := "res://scenes/system/title_screen.tscn"
## Aviso al empezar una partida nueva si ya hay una guardada (vacío = sin aviso).
@export_file("*.tscn") var confirm_dialog_scene := MenuDialog.DEFAULT_SCENE
## Archivo de la partida guardada.
@export var save_path := PlayerData.SAVE_PATH
## Si es false, el menú no cambia de escena: solo emite scene_requested (para hacer la
## transición por tu cuenta).
@export var change_scene := true

@export_group("Aspecto")
## Dónde empieza la lista (píxeles desde arriba de %Viewport).
@export var list_top := 24.0
## Píxeles entre una opción y la siguiente.
@export var spacing := 8.0
## Margen arriba y abajo que el desplazamiento deja al cursor.
@export var scroll_margin := 24.0
## Segundos del desplazamiento de la lista (B2W2: 3 fotogramas por opción).
@export var scroll_time := 0.05
## Parpadeos de la opción elegida y segundos de cada medio parpadeo (B2W2: dos).
@export var blink_count := 2
@export var blink_time := 0.06
@export var fade_time := 0.3

@export_group("Sonidos")
@export var sound_cursor: AudioStream
@export var sound_select: AudioStream
@export var sound_cancel: AudioStream
@export var music: AudioStream

## La partida guardada (sin cargar; null si no hay). La enseña CONTINUAR.
var save_data: PlayerData
## Las opciones que se ven ahora y sus escenas.
var visible_entries: Array[StartMenuEntry] = []
var items: Array[StartMenuItem] = []
var cursor := 0
var busy := false

var _actions := {}
var _visibility := {}
var _scroll_tween: Tween


func _ready() -> void:
	RpgInput.ensure_actions()
	GameSettings.ensure()
	NovaLanguage.ensure()
	if music != null:
		%Music.stream = music
		%Music.play()
	refresh()
	%Fade.color.a = 1.0
	await _fade_to(0.0)


## Registra lo que hace una opción (sustituye a lo de serie): func(menu: StartMenu). Puede
## esperar (await); el menú sigue cuando termina.
func register_action(id: StringName, action: Callable) -> void:
	_actions[id] = action


## Registra cuándo se ve una opción: func(menu: StartMenu) -> bool. Manda sobre su `show`.
func register_visibility(id: StringName, rule: Callable) -> void:
	_visibility[id] = rule
	if is_inside_tree():
		refresh()


func has_save() -> bool:
	return save_data != null


## Vuelve a leer la partida guardada y a montar la lista.
func refresh() -> void:
	save_data = PlayerData.read_save(save_path)
	var keep: StringName = visible_entries[cursor].id if cursor < visible_entries.size() else &""
	for it in items:
		it.queue_free()
	items.clear()
	visible_entries.clear()
	var y := list_top
	for e in entries:
		if e == null or not _is_visible(e):
			continue
		var scene := e.item_scene if e.item_scene != null else default_item_scene
		if scene == null:
			continue
		var item := scene.instantiate() as StartMenuItem
		%List.add_child(item)
		item.position = Vector2(0, y)
		item.setup(e, self)
		y += item.size.y + spacing
		items.append(item)
		visible_entries.append(e)
	cursor = 0
	for i in visible_entries.size():
		if visible_entries[i].id == keep:
			cursor = i
	_move_cursor(cursor, false)


func current_id() -> StringName:
	return visible_entries[cursor].id if cursor < visible_entries.size() else &""


## Pone el cursor en una opción por su id.
func select(id: StringName) -> void:
	for i in visible_entries.size():
		if visible_entries[i].id == id:
			_move_cursor(i, false)


## Elige la opción del cursor (como pulsar A).
func choose() -> void:
	if busy or items.is_empty():
		return
	busy = true
	_play(sound_select)
	var item := items[cursor]
	for i in blink_count:
		item.set_blink(true)
		await get_tree().create_timer(blink_time).timeout
		item.set_blink(false)
		await get_tree().create_timer(blink_time).timeout
	var entry := visible_entries[cursor]
	item_chosen.emit(entry.id)
	await _run(entry)
	busy = false


## Cambia de escena con un fundido a negro.
func go_to(scene_path: String) -> void:
	scene_requested.emit(scene_path)
	if not change_scene:
		return
	busy = true
	await _fade_to(1.0)
	get_tree().change_scene_to_file(scene_path)


## Abre una escena encima del menú y espera a que emita `closed`. Devuelve la escena.
func open_over(scene: PackedScene) -> Node:
	var node := scene.instantiate()
	add_child(node)
	if node.has_signal("closed"):
		await node.closed
	refresh()
	return node


## CONTINUAR de serie: carga la partida y va a su sitio.
func continue_game() -> void:
	if PlayerData.load_game(save_path) == null:
		return
	game_continued.emit()
	var scene := GameState.resume_location()
	await go_to(scene if not scene.is_empty() else continue_fallback_scene)


## NUEVA PARTIDA de serie: si ya hay partida, avisa (B2W2: no se podrá guardar encima; aquí, el
## guardado nuevo la sustituirá); después, partida a cero y a `new_game_scene`.
func start_new_game() -> void:
	if has_save() and not confirm_dialog_scene.is_empty():
		var ok: bool = await MenuDialog.ask(self, "START_MENU_WARNING", "START_MENU_OVERWRITE",
			"START_MENU_BEGIN", "START_MENU_BACK", confirm_dialog_scene)
		if not ok:
			_play(sound_cancel)
			return
	PlayerData.new_game()
	GameState.return_scene = ""
	new_game_started.emit()
	await go_to(new_game_scene)


func _run(entry: StartMenuEntry) -> void:
	if _actions.has(entry.id):
		await (_actions[entry.id] as Callable).call(self)
	elif entry.id == &"continue":
		await continue_game()
	elif entry.id == &"new_game":
		await start_new_game()
	elif entry.open_scene != null:
		await open_over(entry.open_scene)
	elif not entry.go_to_scene.is_empty():
		await go_to(entry.go_to_scene)


func _is_visible(e: StartMenuEntry) -> bool:
	if _visibility.has(e.id):
		return bool((_visibility[e.id] as Callable).call(self))
	match e.show:
		StartMenuEntry.Show.WITH_SAVE:
			return has_save()
		StartMenuEntry.Show.WITHOUT_SAVE:
			return not has_save()
		StartMenuEntry.Show.NEVER:
			return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if busy or items.is_empty():
		return
	if event.is_action_pressed(&"nova_up", true):
		_step(-1)
	elif event.is_action_pressed(&"nova_down", true):
		_step(1)
	elif event.is_action_pressed(&"nova_a") or event.is_action_pressed(&"nova_start"):
		get_viewport().set_input_as_handled()
		choose()
	elif event.is_action_pressed(&"nova_b") and not title_scene.is_empty():
		get_viewport().set_input_as_handled()
		_play(sound_cancel)
		back_requested.emit()
		go_to(title_scene)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for it in items:
			it.refresh()


func _step(dir: int) -> void:
	get_viewport().set_input_as_handled()
	var next := clampi(cursor + dir, 0, items.size() - 1)
	if next != cursor:
		_play(sound_cursor)
		_move_cursor(next, true)


func _move_cursor(index: int, animate: bool) -> void:
	if items.is_empty():
		return
	cursor = clampi(index, 0, items.size() - 1)
	for i in items.size():
		items[i].set_selected(i == cursor)
	item_focused.emit(visible_entries[cursor].id)
	_scroll_to(items[cursor], animate)


## Desplaza la lista para que la opción quepa entera en %Viewport (con scroll_margin).
func _scroll_to(item: StartMenuItem, animate: bool) -> void:
	var view_h: float = (%Viewport as Control).size.y
	var list := %List as Control
	var top := item.position.y + list.position.y
	var bottom := top + item.size.y
	var target := list.position.y
	if top < scroll_margin:
		target += scroll_margin - top
	elif bottom > view_h - scroll_margin:
		target -= bottom - (view_h - scroll_margin)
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


func _fade_to(alpha: float) -> void:
	var tween := create_tween()
	tween.tween_property(%Fade, "color:a", alpha, fade_time)
	await tween.finished
