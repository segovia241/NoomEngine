extends Node
## Capturas de la interfaz de Nova (pantalla de inicio, cada pestaña y un muestrario de diálogos)
## para revisar el estilo a ojo (docs/ESTILO_NOVA.md). Necesita ventana (no --headless):
##   timeout 900 godot --path . res://tools/ui/capture_nova_ui.tscn -- --out=/ruta/carpeta
## Crea un proyecto temporal en el directorio temporal del sistema (nova_estilo_cap_*) para que las
## pestañas tengan algo que enseñar y lo borra al acabar. No toca la lista de proyectos recientes.

var out_dir := ""
var _base := ""


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	if out_dir.is_empty():
		out_dir = OS.get_temp_dir().path_join("nova_estilo_capturas")
	DirAccess.make_dir_recursive_absolute(out_dir)
	get_window().size = Vector2i(1600, 900)
	await _frames(4)

	# Pantalla de inicio.
	var title: Control = load("res://main/Title/Main.tscn").instantiate()
	add_child(title)
	await _shot("00_inicio")
	var slide := title.get_node_or_null("SlideNewProject") as Control
	if slide and slide.has_method("open"):
		slide.call("open")
		await _frames(60)
		await _shot("01_inicio_nuevo_proyecto")
	title.queue_free()
	await _frames(2)

	# Proyecto temporal (después de crear Tool, para no apuntarlo en los recientes).
	var tool: Control = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await _frames(2)
	_base = OS.get_temp_dir().path_join("nova_estilo_cap_%d" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(_base)
	var manager := NovaProjectManager.new()
	if manager.create_project(_base, "Estilo") == OK:
		NovaProject.path_project = manager.project_path
	for i in tool.tools.size():
		var data: ToolData = tool.tools[i]
		var tab: int = tool.tab_tool_indices.find(i)
		if tab >= 0:
			tool.tab_bar_manager_tool.current_tab = tab
		else:
			tool.open_tool(i)
		await _frames(20)
		await _shot("%02d_%s" % [10 + i, data.title.to_lower().replace(" ", "_")])
	# Un diálogo de verdad de una pestaña: «nuevo layout» (LineEdit y SpinBox dentro). Es una
	# ventana aparte (force_native): se captura su propia imagen.
	var layout_tool: Control = tool.tool_instances[1] if tool.tool_instances.size() > 1 else null
	var nuevo := layout_tool.find_child("ConfirmationDialog", true, false) as ConfirmationDialog if layout_tool else null
	if nuevo:
		tool.open_tool(1)
		nuevo.popup_centered()
		await _shot("20_dialogo_nuevo_layout", nuevo)
		nuevo.hide()
		await _frames(2)
	tool.queue_free()
	await _frames(2)

	# Diálogos y controles sueltos.
	var gallery := preload("res://main/components/muestrario.gd").new()
	add_child(gallery)
	await _shot("30_muestrario")
	var dlg := ConfirmationDialog.new()
	dlg.title = "Confirmar"
	dlg.dialog_text = "¿Seguro que quieres borrar el mapa «Ruta 1»?\nNo se puede deshacer."
	add_child(dlg)
	dlg.popup_centered()
	await _shot("31_dialogo_confirmar")
	dlg.hide()
	dlg.queue_free()
	await _frames(2)
	var fd := FileDialog.new()
	fd.use_native_dialog = false
	fd.access = FileDialog.ACCESS_FILESYSTEM
	fd.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	fd.current_dir = ProjectSettings.globalize_path("res://docs")
	fd.size = Vector2i(900, 560)
	add_child(fd)
	fd.popup_centered()
	await _shot("32_dialogo_archivo")
	fd.queue_free()
	var opt := gallery.find_child("OpcionMuestra", true, false) as OptionButton
	if opt:
		opt.show_popup()
		await _shot("33_menu_desplegable")
	gallery.queue_free()

	if not _base.is_empty():
		OS.execute("rm", ["-rf", _base])
	print("CAPTURAS en ", out_dir)
	get_tree().quit()


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


## Guarda lo que se ve en la ventana principal (o en `vista`, p. ej. un diálogo nativo aparte).
func _shot(name: String, vista: Viewport = null) -> void:
	await _frames(6)
	RenderingServer.force_draw(true, 0.0)
	var img := (vista if vista else get_viewport()).get_texture().get_image()
	img.save_png(out_dir.path_join(name + ".png"))
	print("  captura ", name)
