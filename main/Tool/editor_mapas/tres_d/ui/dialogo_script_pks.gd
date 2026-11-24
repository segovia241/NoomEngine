class_name DialogoScriptPks
extends AcceptDialog
## El texto de un .pks en Nova (lo abre «Editar script…» del editor de mapas 3D): se escribe, **Guardar**
## lo guarda y lo pasa por el compilador del juego (PksCompiler): si hay un error, lo dice abajo (se guarda
## igual, para no perder lo escrito). Lenguaje: docs/SCRIPTING.md.

signal guardado

var raiz_abs := ""
var ruta := ""
var texto: CodeEdit
var aviso: Label


func _init() -> void:
	title = "Script .pks"
	ok_button_text = "Guardar"
	dialog_hide_on_ok = false
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(640, 420)
	add_child(box)
	texto = CodeEdit.new()
	texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texto.gutters_draw_line_numbers = true
	box.add_child(texto)
	aviso = NovaEstilo.etiqueta("", NovaEstilo.TEXTO_SECUNDARIO)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(aviso)
	add_button("Cerrar", true, "cerrar")
	custom_action.connect(func(a: StringName) -> void:
		if a == &"cerrar":
			hide())
	confirmed.connect(guardar)


func abrir(raiz: String, ruta_res: String) -> void:
	raiz_abs = raiz
	ruta = ruta_res
	title = ruta_res.trim_prefix("res://")
	texto.text = ScriptsPks3D.leer(raiz, ruta_res)
	aviso.text = "Lenguaje de Poryscript (docs/SCRIPTING.md). Guardar comprueba que compila."
	aviso.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	popup_centered()


## Guarda y compila. Devuelve el error ("" si compila).
func guardar() -> String:
	var e := ScriptsPks3D.guardar(raiz_abs, ruta, texto.text)
	if e.is_empty():
		aviso.text = "Guardado: compila sin errores."
		aviso.theme_type_variation = NovaEstilo.TEXTO_EXITO
	else:
		aviso.text = "Guardado, pero no compila: " + e
		aviso.theme_type_variation = NovaEstilo.TEXTO_ERROR
	guardado.emit()
	return e
