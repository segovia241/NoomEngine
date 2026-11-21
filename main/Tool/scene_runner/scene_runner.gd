extends Control
class_name SceneRunnerTool

## Pestaña "Escenas": lista las escenas (.tscn) del proyecto abierto y las ejecuta solas en
## una ventana del juego, sin pasar por la pantalla de título. Arriba están las escenas de
## la plantilla (mochila, menú de depuración, combate, escenario...) y debajo todas las del
## proyecto por carpetas. Usa el runner de la barra superior (ProjectRunner.run_scene), que
## importa el proyecto antes de ejecutar.
##
## «Sandbox de la plantilla»: en vez del proyecto abierto, usa un proyecto de pruebas fijo
## (NovaSandbox, en .sandbox/) que se pone al día con lo último de Nova (addons, plantilla y Dex)
## justo antes de cada ejecución. Así se prueba lo que se integra sin crear un proyecto nuevo.
##
## «Editar la plantilla en Godot»: abre el sandbox en el editor de Godot para cambiar las escenas
## de la plantilla (mochila, Pokédex, combate...) como en cualquier proyecto. Lo que se guarde allí
## vuelve a _templates/project_base en la siguiente sincronización (NovaSandbox.sync), y de ahí a
## cada proyecto nuevo.

## Escenas de la plantilla de proyecto, con su nombre y para qué sirven al abrirlas solas.
const TEMPLATE_SCENES: Array[Dictionary] = [
	{"path": "res://scenes/system/title_screen.tscn", "title": "Pantalla de título",
		"info": "La escena principal del juego (la que abre Run)."},
	{"path": "res://scenes/maps/map_test.tscn", "title": "Mapa de prueba",
		"info": "Mapa con el jugador. Start abre el menú: Mochila, Simulación de batalla, Debug."},
	{"path": "res://scenes/ui/bag/bag_screen.tscn", "title": "Mochila",
		"info": "La mochila sola. Carga la partida guardada; si la mochila está vacía, pone objetos y un equipo de ejemplo. B en los bolsillos cierra."},
	{"path": "res://scenes/ui/debug/debug_menu.tscn", "title": "Menú DEBUG",
		"info": "Añadir objetos y Pokémon a la partida guardada (Guardar en la pestaña Partida)."},
	{"path": "res://scenes/battle/battle_scene.tscn", "title": "Combate",
		"info": "Simulación de batalla con el equipo de la partida (o uno aleatorio)."},
	{"path": "res://scenes/battle/battle_stage_preview.tscn", "title": "Escenario de combate",
		"info": "Vista previa de los escenarios (fondo, bases y cámara) sin combate."},
]
## Carpetas que no se listan.
const SKIP_DIRS: Array[String] = [".godot", "addons", ".git", ".import"]

var runner: ProjectRunner
var filter: LineEdit
var templates_box: GridContainer
var tree: Tree
var path_label: Label
var info_label: Label
var status_label: Label
var run_button: Button
var main_button: Button
var sandbox_check: CheckButton
var sandbox_label: Label

## Trabajar con el sandbox de la plantilla en vez del proyecto abierto.
var sandbox_mode := false
const SETTINGS_FILE := "user://nova_scene_runner.cfg"

var _scenes: Array[String] = []
var _selected: String = ""
var _main_scene: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	sandbox_mode = sandbox_enabled()
	_build_ui()
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			# El interruptor del sandbox lo comparte la pestaña «Jugar»: puede haber cambiado allí.
			sandbox_mode = sandbox_enabled()
			sandbox_check.set_pressed_no_signal(sandbox_mode)
			refresh()
	)
	refresh.call_deferred()


func _build_ui() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	# Cabecera
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	root.add_child(head)
	var title := Label.new()
	title.text = "Ejecutar escenas del proyecto"
	title.theme_type_variation = NovaEstilo.SUBTITULO
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	main_button = Button.new()
	main_button.text = "Ejecutar el juego (escena principal)"
	main_button.pressed.connect(func() -> void:
		var r := _runner()
		if r == null:
			return
		if sandbox_mode:
			if _sync_sandbox():
				r.run_in(NovaSandbox.path(), "")
		else:
			r.run_project()
	)
	head.add_child(main_button)
	var refresh_button := Button.new()
	refresh_button.text = "Actualizar"
	refresh_button.pressed.connect(refresh)
	head.add_child(refresh_button)

	# Sandbox de la plantilla
	var sb := HBoxContainer.new()
	sb.add_theme_constant_override("separation", 10)
	root.add_child(sb)
	sandbox_check = CheckButton.new()
	sandbox_check.text = "Sandbox de la plantilla"
	sandbox_check.tooltip_text = "Ejecutar en un proyecto de pruebas (.sandbox/) que se pone al día con lo último de Nova antes de cada ejecución, sin crear un proyecto nuevo."
	sandbox_check.button_pressed = sandbox_mode
	sandbox_check.toggled.connect(func(on: bool) -> void:
		sandbox_mode = on
		set_sandbox_enabled(on)
		if on and not NovaSandbox.exists():
			_sync_sandbox()
		refresh())
	sb.add_child(sandbox_check)
	var sync_button := Button.new()
	sync_button.text = "Sincronizar ahora"
	sync_button.tooltip_text = "Pone al día el sandbox y la plantilla: copia al sandbox lo que haya cambiado en Nova (addons, plantilla y Dex) y trae a la plantilla lo que se haya editado en el sandbox."
	sync_button.pressed.connect(func() -> void:
		_sync_sandbox()
		refresh())
	sb.add_child(sync_button)
	var edit_button := Button.new()
	edit_button.text = "Editar la plantilla en Godot"
	edit_button.tooltip_text = "Abre el sandbox en el editor de Godot: cambia allí las escenas de la plantilla (mochila, Pokédex, combate...) y guarda. Al sincronizar (este botón, «Sincronizar ahora» o Run) vuelven a la plantilla y a cada proyecto nuevo."
	edit_button.pressed.connect(func() -> void:
		status_label.text = "Abriendo el sandbox en el editor de Godot…"
		var info := NovaSandbox.open_editor()
		var text := NovaSandbox.describe(info)
		status_label.text = text + " Editor de Godot abierto: lo que guardes volverá a la plantilla al sincronizar."
		sandbox_label.text = text
		refresh())
	sb.add_child(edit_button)
	sandbox_label = Label.new()
	sandbox_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sandbox_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sandbox_label.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	sb.add_child(sandbox_label)

	# Escenas de la plantilla
	var tpl_title := Label.new()
	tpl_title.text = "Escenas de la plantilla"
	tpl_title.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	root.add_child(tpl_title)
	templates_box = GridContainer.new()
	templates_box.columns = 3
	templates_box.add_theme_constant_override("h_separation", 10)
	templates_box.add_theme_constant_override("v_separation", 10)
	root.add_child(templates_box)

	# Todas las escenas + detalles
	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(split)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 520
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(left)
	filter = LineEdit.new()
	filter.placeholder_text = "Buscar escena..."
	filter.clear_button_enabled = true
	filter.text_changed.connect(func(_t: String) -> void: _fill_tree())
	left.add_child(filter)
	tree = Tree.new()
	tree.hide_root = true
	tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tree.item_selected.connect(_on_tree_selected)
	tree.item_activated.connect(func() -> void: run_selected())
	left.add_child(tree)

	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 420
	right.add_theme_constant_override("separation", 10)
	split.add_child(right)
	path_label = Label.new()
	path_label.text = "Elige una escena"
	path_label.theme_type_variation = NovaEstilo.ENCABEZADO
	path_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right.add_child(path_label)
	info_label = Label.new()
	info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info_label.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	right.add_child(info_label)
	run_button = Button.new()
	run_button.text = "Ejecutar escena"
	run_button.custom_minimum_size = Vector2(0, 44)
	run_button.theme_type_variation = NovaEstilo.BOTON_PRIMARIO
	run_button.disabled = true
	run_button.pressed.connect(run_selected)
	right.add_child(run_button)
	status_label = Label.new()
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.theme_type_variation = NovaEstilo.TEXTO_ESTADO
	right.add_child(status_label)
	var hint := Label.new()
	hint.text = "Doble clic en una escena para ejecutarla. Antes de ejecutar se importa el proyecto (la primera vez tarda un poco). Run / Stop de la barra superior para pararla."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.theme_type_variation = NovaEstilo.TEXTO_PEQUENO
	right.add_child(hint)


## ¿Está activado el «Sandbox de la plantilla»? Se recuerda entre sesiones y lo comparten esta
## pestaña y la de «Jugar».
static func sandbox_enabled() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_FILE) != OK:
		return false
	return bool(cfg.get_value("scene_runner", "sandbox", false))


static func set_sandbox_enabled(on: bool) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_FILE)
	cfg.set_value("scene_runner", "sandbox", on)
	cfg.save(SETTINGS_FILE)


func _runner() -> ProjectRunner:
	if runner == null or not is_instance_valid(runner):
		runner = ProjectRunner.find(get_tree())
		if runner != null and not runner.state_changed.is_connected(_on_runner_state):
			runner.state_changed.connect(_on_runner_state)
	return runner


## Proyecto con el que se trabaja: el sandbox o el abierto en Nova.
func _project_root() -> String:
	return NovaSandbox.path() if sandbox_mode else NovaProject.path_project


## Pone el sandbox al día. Devuelve false si falló.
func _sync_sandbox() -> bool:
	status_label.text = "Sincronizando el sandbox…"
	var info := NovaSandbox.sync()
	var text := NovaSandbox.describe(info)
	status_label.text = text
	sandbox_label.text = text
	return info.get("error", OK) == OK


## Vuelve a leer las escenas del proyecto (el abierto o el sandbox).
func refresh() -> void:
	_scenes.clear()
	_main_scene = ""
	var project := _project_root()
	if sandbox_mode and not NovaSandbox.exists():
		project = ""
	sandbox_label.text = ("Proyecto de pruebas: %s" % NovaSandbox.path()) if sandbox_mode else "Proyecto abierto en Nova."
	if not project.is_empty():
		_scan(project, "")
		_scenes.sort()
		_main_scene = main_scene_of(project)
	_fill_templates()
	_fill_tree()
	main_button.disabled = project.is_empty()
	if project.is_empty():
		path_label.text = "El sandbox aún no existe: pulsa «Sincronizar ahora»." if sandbox_mode else "No hay un proyecto abierto."
		info_label.text = ""
	_runner()


func _scan(base: String, rel: String) -> void:
	_scenes.append_array(list_scenes(base, rel))


## Escenas (.tscn) de un proyecto, como rutas res://, sin ordenar (lo usa también la pestaña «Jugar»).
static func list_scenes(base: String, rel := "") -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(base.path_join(rel))
	if dir == null:
		return out
	for d in dir.get_directories():
		if d.begins_with(".") or (rel.is_empty() and d in SKIP_DIRS):
			continue
		out.append_array(list_scenes(base, rel.path_join(d) if not rel.is_empty() else d))
	for f in dir.get_files():
		if f.get_extension() == "tscn":
			out.append("res://" + (rel.path_join(f) if not rel.is_empty() else f))
	return out


## Escena principal (run/main_scene) del proyecto, o "".
static func main_scene_of(project: String) -> String:
	var text := FileAccess.get_file_as_string(project.path_join("project.godot"))
	var m := RegEx.create_from_string('run/main_scene="([^"]+)"').search(text)
	return m.get_string(1) if m != null else ""


func _fill_templates() -> void:
	for c in templates_box.get_children():
		c.queue_free()
	for entry in TEMPLATE_SCENES:
		var b := Button.new()
		var exists: bool = entry["path"] in _scenes
		b.text = entry["title"]
		b.tooltip_text = "%s\n%s" % [entry["path"], entry["info"]]
		b.custom_minimum_size = Vector2(260, 40)
		b.disabled = not exists
		b.pressed.connect(func() -> void:
			_select(entry["path"])
			run_selected()
		)
		templates_box.add_child(b)


func _fill_tree() -> void:
	tree.clear()
	var root := tree.create_item()
	var folders := {}
	var q := filter.text.strip_edges().to_lower()
	for path in _scenes:
		if not q.is_empty() and not path.to_lower().contains(q):
			continue
		var folder := path.trim_prefix("res://").get_base_dir()
		if not folders.has(folder):
			var f := tree.create_item(root)
			f.set_text(0, (folder if not folder.is_empty() else "(raíz)") + "/")
			f.set_selectable(0, false)
			f.set_custom_color(0, Color(1, 1, 1, 0.55))
			folders[folder] = f
		var item := tree.create_item(folders[folder])
		var label := path.get_file()
		if path == _main_scene:
			label += "   ★ principal"
		for entry in TEMPLATE_SCENES:
			if entry["path"] == path:
				label += "   · " + entry["title"]
		item.set_text(0, label)
		item.set_metadata(0, path)
		if path == _selected:
			item.select(0)


func _on_tree_selected() -> void:
	var item := tree.get_selected()
	if item != null and item.get_metadata(0) != null:
		_select(item.get_metadata(0))


func _select(path: String) -> void:
	_selected = path
	path_label.text = path
	var info := ""
	for entry in TEMPLATE_SCENES:
		if entry["path"] == path:
			info = entry["info"]
	if info.is_empty():
		info = _scene_doc(path)
	if path == _main_scene:
		info = "Escena principal del proyecto.\n" + info
	info_label.text = info
	run_button.disabled = false


## Primeras líneas de documentación (##) del script del nodo raíz de la escena.
func _scene_doc(path: String) -> String:
	var text := FileAccess.get_file_as_string(_project_root().path_join(path.trim_prefix("res://")))
	var scripts := {}
	for m in RegEx.create_from_string('\\[ext_resource type="Script"[^\\]]*path="([^"]+)" id="([^"]+)"').search_all(text):
		scripts[m.get_string(2)] = m.get_string(1)
	var root_at := text.find("[node ")
	if root_at < 0:
		return ""
	var next_node := text.find("[node ", root_at + 1)
	var root_block := text.substr(root_at, (next_node - root_at) if next_node > 0 else -1)
	var sm := RegEx.create_from_string('script = ExtResource\\("([^"]+)"\\)').search(root_block)
	if sm == null or not scripts.has(sm.get_string(1)):
		return ""
	var src := FileAccess.get_file_as_string(_project_root().path_join(String(scripts[sm.get_string(1)]).trim_prefix("res://")))
	var lines: Array[String] = []
	for line in src.split("\n"):
		if line.begins_with("##"):
			lines.append(line.trim_prefix("##").strip_edges())
			if lines.size() >= 4:
				break
		elif not lines.is_empty():
			break
	return " ".join(lines)


func run_selected() -> void:
	if _selected.is_empty():
		return
	var r := _runner()
	if r == null:
		status_label.text = "No se encontró el botón Run de Nova."
		return
	if sandbox_mode:
		if _sync_sandbox():
			r.run_in(NovaSandbox.path(), _selected)
		return
	r.run_scene(_selected)


func _on_runner_state(running: bool) -> void:
	if not running:
		status_label.text = ""
		return
	var r := _runner()
	var what := r.running_scene if not r.running_scene.is_empty() else "escena principal"
	status_label.text = ("Importando el proyecto… luego se abre %s" if r.button.text != "Stop" else "En marcha: %s") % what
