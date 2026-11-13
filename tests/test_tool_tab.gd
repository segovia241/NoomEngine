extends Node
## Comprueba que Nova (Tool.tscn) incluye la pestaña "Battle Test" y que abre.
##   godot --headless --path . res://tests/test_tool_tab.tscn
func _ready() -> void:
	var tool: Control = load("res://main/Tool/Tool.tscn").instantiate()
	add_child(tool)
	await get_tree().process_frame
	var titles: Array = tool.tools.map(func(t: ToolData) -> String: return t.title)
	var idx: int = titles.find("Battle Test")
	var ok: bool = idx >= 0 and tool.tab_bar_manager_tool.get_tab_title(idx) == "Battle Test"
	if ok:
		tool.open_tool(idx)
		await get_tree().process_frame
		ok = tool.tool_instances[idx] is BattleTestTool
	print("  %s pestaña Battle Test en Nova (tabs: %s)" % ["OK  " if ok else "FAIL", titles])
	print("\nRESULTADO: %s" % ("PASA (0 fallos)" if ok else "FALLA"))
	get_tree().quit(0 if ok else 1)
