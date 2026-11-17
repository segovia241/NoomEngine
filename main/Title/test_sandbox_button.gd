extends Button
## «Probar plantilla»: pone al día el sandbox de la plantilla (NovaSandbox, .sandbox/) con lo
## último de Nova y lo abre en las herramientas como proyecto actual, sin crear un proyecto nuevo.
## Allí, Run y la pestaña Escenas lo vuelven a sincronizar antes de cada ejecución.

signal sandbox_ready

func _ready() -> void:
	tooltip_text = "Abre un proyecto de pruebas (.sandbox/) con lo último de la plantilla de Nova: addons, escenas y datos.\nSe pone al día solo, sin crear un proyecto nuevo."
	pressed.connect(open_sandbox)


func open_sandbox() -> void:
	disabled = true
	var main := owner as Control
	if main != null and main.has_method("show_charging"):
		main.show_charging()
	# Un fotograma para que se vea «Loading…» mientras copia.
	await get_tree().process_frame
	await get_tree().process_frame
	var info := NovaSandbox.sync()
	print(NovaSandbox.describe(info))
	disabled = false
	if info.get("error", OK) != OK:
		if main != null and main.has_method("show_main"):
			main.show_main()
		return
	NovaProject.path_project = NovaSandbox.path()
	sandbox_ready.emit()
