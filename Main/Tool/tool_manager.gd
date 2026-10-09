extends Control
class_name ToolManager


@onready var tab_bar_manager_tool: TabBar = %TabBarManagerTool
@onready var tool_container: Control = %ToolContainer


@export_category("Tools")
@export var tools: Array[ToolData] = []


var tool_instances: Array[Control] = []
var current_tool_index: int = -1
var is_setting_up_tabs: bool = false


func _ready() -> void:
	_initialize_tool_instances()
	_setup_tabs()

	if tab_bar_manager_tool.tab_count > 0:
		open_tool(
			tab_bar_manager_tool.current_tab
		)
	if(NovaProject.path_project != ''):
		save_project_path(NovaProject.path_project)



func _setup_tabs() -> void:
	is_setting_up_tabs = true

	tab_bar_manager_tool.clear_tabs()

	for tool_data in tools:
		if tool_data == null:
			continue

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

	open_tool(index)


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
		var file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ)

		if file == null:
			return

		while not file.eof_reached():
			if file.get_line().strip_edges() == path:
				file.close()
				return

		file.close()

	# Agregar sin sobrescribir
	var file := FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.READ_WRITE)

	if file == null:
		file = FileAccess.open(NovaProject.PROJECTS_SAVE_PATH, FileAccess.WRITE)

	if file == null:
		push_error("Error al guardar proyecto.")
		return

	file.seek_end()
	file.store_line(path)
	file.close()
