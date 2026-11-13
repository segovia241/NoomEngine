extends Control
class_name ToolTabs

@onready var tab_bar: TabBar = %TabBarManagerTool

@export_category("Configuration")
@export var tool_container: Control

@export_category("Tools")
@export var tools: Array[ToolData] = []

var tool_instances: Array[Control] = []
var current_tool_index: int = -1
var is_setting_up_tabs: bool = false


func _ready() -> void:
	if tool_container == null:
		push_error("ToolTabs: tool_container no está asignado.")
		return

	tab_bar.tab_changed.connect(_on_tab_changed)

	_initialize_tool_instances()
	_setup_tabs()

	if tab_bar.tab_count > 0:
		open_tool(tab_bar.current_tab)


func _initialize_tool_instances() -> void:
	tool_instances.clear()
	tool_instances.resize(tools.size())


func _setup_tabs() -> void:
	is_setting_up_tabs = true

	tab_bar.clear_tabs()

	for i in range(tools.size()):
		var tool_data: ToolData = tools[i]

		if tool_data == null:
			continue

		tab_bar.add_tab(tool_data.title, tool_data.icon)
		tab_bar.set_tab_metadata(tab_bar.tab_count - 1, i)

	is_setting_up_tabs = false


func _on_tab_changed(index: int) -> void:
	if is_setting_up_tabs:
		return

	open_tool(index)


func open_tool(index: int) -> void:
	if index < 0 or index >= tab_bar.tab_count:
		return

	var tool_index: int = int(tab_bar.get_tab_metadata(index))

	var tool: Control = _get_or_create_tool(tool_index)

	if tool == null:
		return

	_hide_current_tool()
	tool.show()

	current_tool_index = tool_index


func _get_or_create_tool(index: int) -> Control:
	if index < 0 or index >= tool_instances.size():
		return null

	if is_instance_valid(tool_instances[index]):
		return tool_instances[index]

	var tool_data: ToolData = tools[index]

	if tool_data == null or tool_data.scene == null:
		return null

	var instance: Control = tool_data.scene.instantiate() as Control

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

	var tool: Control = tool_instances[current_tool_index]

	if is_instance_valid(tool):
		tool.hide()


func get_current_tool() -> Control:
	if current_tool_index < 0:
		return null

	if current_tool_index >= tool_instances.size():
		return null

	var tool: Control = tool_instances[current_tool_index]

	if is_instance_valid(tool):
		return tool

	return null
