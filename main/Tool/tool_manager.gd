extends Control
class_name ToolManager


@onready var tab_bar_manager_tool: TabBar = %TabBarManagerTool
@onready var tool_container: Control = %ToolContainer


@export_category("Tools")
@export var tools: Array[ToolData] = []


var tool_instances: Array[Control] = []
## Índice en `tools` de cada pestaña visible (las herramientas con visible = false no tienen).
var tab_tool_indices: Array[int] = []
var current_tool_index: int = -1
var is_setting_up_tabs: bool = false


func _ready() -> void:
	_add_run_button()
	_initialize_tool_instances()
	_setup_tabs()

	if tab_bar_manager_tool.tab_count > 0:
		open_tool(
			_tool_index_for_tab(tab_bar_manager_tool.current_tab)
		)
	if(NovaProject.path_project != ''):
		save_project_path(NovaProject.path_project)



## Run / Stop al extremo derecho de la barra superior (siempre visible).
func _add_run_button() -> void:
	var top_bar: Control = tab_bar_manager_tool.get_parent()
	var runner := ProjectRunner.new()
	runner.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_bar.add_child(runner)


func _setup_tabs() -> void:
	is_setting_up_tabs = true

	tab_bar_manager_tool.clear_tabs()
	tab_tool_indices.clear()

	for i in tools.size():
		var tool_data := tools[i]
		if tool_data == null or not tool_data.visible:
			continue

		tab_tool_indices.append(i)
		tab_bar_manager_tool.add_tab(
			tool_data.title,
			tool_data.icon
		)

	is_setting_up_tabs = false


func _initialize_tool_instances() -> void:
	tool_instances.clear()

	for i in tools.size():
		tool_instances.append(null)


func _on_tab_bar_manager_tool_tab_changed(
	index: int
) -> void:
	if is_setting_up_tabs:
		return

	open_tool(_tool_index_for_tab(index))


func _tool_index_for_tab(tab: int) -> int:
	return tab_tool_indices[tab] if tab >= 0 and tab < tab_tool_indices.size() else -1


func open_tool(
	index: int
) -> void:
	if index < 0:
		return

	_hide_current_tool()

	current_tool_index = -1

	if index >= tools.size():
		return

	var tool_data := tools[index]

	if tool_data == null:
		return

	if tool_data.scene == null:
		return

	var tool := _get_or_create_tool(index)

	if tool == null:
		return

	tool.show()

	current_tool_index = index


func _get_or_create_tool(
	index: int
) -> Control:
	if index < 0:
		return null

	if index >= tool_instances.size():
		return null

	var existing_tool := tool_instances[index]

	if existing_tool != null:
		return existing_tool

	var tool_data := tools[index]

	if tool_data == null:
		return null

	if tool_data.scene == null:
		return null

	var instance := tool_data.scene.instantiate() as Control

	if instance == null:
		push_error(
			"Tool '%s' must inherit from Control."
			% tool_data.title
		)

		return null

	tool_container.add_child(instance)

	instance.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	instance.hide()

	tool_instances[index] = instance

	return instance


func _hide_current_tool() -> void:
	if current_tool_index < 0:
		return

	if current_tool_index >= tool_instances.size():
		return

	var tool := tool_instances[current_tool_index]

	if tool == null:
		return

	tool.hide()

func save_project_path(project_path: String) -> void:
	var path := project_path.strip_edges().replace("\\", "/").trim_suffix("/")

	if path.is_empty():
		return

	# Verificar que no esté guardado
	if FileAccess.file_exists(NovaProject.PROJECTS_SAVE_PATH):
		var read_file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ)

		if read_file == null:
			return

		while not read_file.eof_reached():
			if read_file.get_line().strip_edges() == path:
				read_file.close()
				return

		read_file.close()

	# Agregar sin sobrescribir
	var write_file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ_WRITE)

	if write_file == null:
		write_file = FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.WRITE)

	if write_file == null:
		push_error("Error al guardar proyecto.")
		return

	write_file.seek_end()
	write_file.store_line(path)
	write_file.close()
