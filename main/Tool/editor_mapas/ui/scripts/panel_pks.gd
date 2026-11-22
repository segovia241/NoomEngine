class_name PanelPks
extends VBoxContainer
## Editor de texto de un .pks dentro de Nova (lo abre «Abrir» del selector de scripts): CodeEdit
## con colores de Poryscript, compila al vuelo con el compilador de addons/nova_script (el error,
## con su línea marcada, abajo), guardar y recargar. «Abrir fuera» lo abre con el programa que
## tenga el sistema para .pks (VS Code con la extensión de tools/vscode/pks-language, por ejemplo).
##
##   var panel := PanelPks.abrir_ventana(self, proyecto, "res://scripts/maps/map_test.pks", "MapTest_EventScript_Guia")
##   panel.guardado.connect(func(ruta): ...)

signal guardado(ruta: String)

const PALABRAS: PackedStringArray = ["script", "mapscripts", "text", "movement", "mart", "raw", "const",
	"if", "elif", "else", "while", "do", "switch", "case", "default", "break", "continue", "goto",
	"end", "return", "local", "global", "var", "flag", "defeated", "format", "poryswitch", "moves",
	"TRUE", "FALSE"]
const ESPERA_COMPILAR := 0.4

var proyecto: ProyectoMapas
var ruta_res: String = ""
var editor: CodeEdit
var barra: NovaBarraHerramientas
var titulo: Label
var estado: Label
var boton_guardar: Button
var ultimo: PksEtiquetas            # lo último compilado (del texto del editor)

var _texto_guardado: String = ""
var _linea_error: int = -1
var _temporizador: Timer
var _confirmar: ConfirmationDialog

static var _ventanas: Dictionary = {}  # ruta_abs → WeakRef(Window)


func _init() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	barra = NovaBarraHerramientas.new()
	boton_guardar = barra.boton("Guardar", "Guarda el .pks (Ctrl+S)", guardar, NovaEstilo.BOTON_PRIMARIO)
	barra.boton("Recargar", "Vuelve a leer el archivo del disco (pierde lo no guardado)", recargar)
	barra.boton("Abrir fuera", "Abre el .pks con el programa del sistema (VS Code, etc.)", abrir_fuera)
	barra.separador()
	titulo = Label.new()
	titulo.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	barra.fila.add_child(titulo)
	add_child(barra)

	editor = CodeEdit.new()
	editor.theme_type_variation = NovaEstilo.CONSOLA
	editor.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor.custom_minimum_size = Vector2(480, 240)
	editor.gutters_draw_line_numbers = true
	editor.highlight_current_line = true
	editor.indent_use_spaces = true
	editor.indent_size = 4
	editor.auto_brace_completion_enabled = true
	editor.syntax_highlighter = resaltado()
	editor.text_changed.connect(_al_cambiar)
	add_child(editor)

	estado = Label.new()
	estado.theme_type_variation = NovaEstilo.TEXTO_ESTADO
	estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(estado)

	_temporizador = Timer.new()
	_temporizador.one_shot = true
	_temporizador.wait_time = ESPERA_COMPILAR
	_temporizador.timeout.connect(compilar)
	add_child(_temporizador)


## Colores de Poryscript (los de la paleta de Nova).
static func resaltado() -> CodeHighlighter:
	var h := CodeHighlighter.new()
	h.number_color = NovaEstilo.AVISO
	h.symbol_color = NovaEstilo.TEXTO_2
	h.function_color = NovaEstilo.INFO
	h.member_variable_color = NovaEstilo.TEXTO
	for p in PALABRAS:
		h.add_keyword_color(p, NovaEstilo.ACENTO_CLARO)
	h.add_color_region("\"", "\"", NovaEstilo.EXITO)
	h.add_color_region("//", "", NovaEstilo.TEXTO_3, true)
	h.add_color_region("#", "", NovaEstilo.TEXTO_3, true)
	h.add_color_region("`", "`", NovaEstilo.TEXTO_2)
	return h


## Abre (o trae delante) la ventana del .pks y va a la etiqueta. Devuelve su panel.
static func abrir_ventana(desde: Node, proy: ProyectoMapas, ruta: String, etiqueta: String = "") -> PanelPks:
	var abs := proy.a_abs(ruta)
	var w: Window = null
	var ref: WeakRef = _ventanas.get(abs, null)
	if ref != null:
		w = ref.get_ref() as Window
	if w == null or not is_instance_valid(w):
		w = Window.new()
		w.title = "Script: " + ruta.get_file()
		w.size = Vector2i(900, 640)
		w.min_size = Vector2i(480, 320)
		w.wrap_controls = true
		var fondo := PanelContainer.new()
		fondo.theme_type_variation = NovaEstilo.PANEL_TARJETA
		fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		w.add_child(fondo)
		var panel := PanelPks.new()
		fondo.add_child(panel)
		w.close_requested.connect(panel.cerrar)
		desde.get_tree().root.add_child(w)
		_ventanas[abs] = weakref(w)
		panel.abrir(proy, ruta, etiqueta)
		w.popup_centered()
		return panel
	var p := w.get_child(0).get_child(0) as PanelPks
	w.show()
	w.grab_focus()
	if not etiqueta.is_empty():
		p.ir_a(etiqueta)
	return p


## Carga el .pks (si no existe, el editor queda vacío y «Guardar» lo crea).
func abrir(proy: ProyectoMapas, ruta: String, etiqueta: String = "") -> Error:
	proyecto = proy
	ruta_res = ruta
	titulo.text = ruta
	var err := recargar()
	if not etiqueta.is_empty():
		ir_a(etiqueta)
	return err


func recargar() -> Error:
	var abs := proyecto.a_abs(ruta_res)
	var existe := FileAccess.file_exists(abs)
	_texto_guardado = FileAccess.get_file_as_string(abs) if existe else ""
	editor.text = _texto_guardado
	editor.clear_undo_history()
	compilar()
	if not existe:
		_poner_estado("El archivo no existe todavía: «Guardar» lo crea.", NovaEstilo.TEXTO_AVISO)
		return ERR_FILE_NOT_FOUND
	return OK


## Va a la línea de la etiqueta (la de lo compilado; si no compila, la del archivo guardado).
func ir_a(etiqueta: String) -> bool:
	var pk := ultimo if ultimo != null and ultimo.error.is_empty() else PksEtiquetas.de_archivo(proyecto, ruta_res)
	var l := pk.linea_de(etiqueta)
	if l < 1:
		return false
	editor.set_caret_line(l - 1)
	editor.set_caret_column(0)
	editor.center_viewport_to_caret()
	editor.grab_focus()
	return true


func tiene_cambios() -> bool:
	return editor.text != _texto_guardado


## Guarda (también si no compila, avisando: así no se pierde lo escrito).
func guardar() -> Error:
	var err := PksEtiquetas.escribir(proyecto.a_abs(ruta_res), editor.text)
	if err != OK:
		_poner_estado("No se pudo guardar %s." % ruta_res, NovaEstilo.TEXTO_ERROR)
		return err
	_texto_guardado = editor.text
	compilar()
	if ultimo.error.is_empty():
		_poner_estado("Guardado. Compila bien (%d scripts)." % ultimo.etiquetas().size(), NovaEstilo.TEXTO_EXITO)
	else:
		_poner_estado("Guardado, pero no compila: " + ultimo.error, NovaEstilo.TEXTO_ERROR)
	guardado.emit(ruta_res)
	return OK


## Compila el texto del editor y enseña el error (y marca su línea).
func compilar() -> void:
	ultimo = PksEtiquetas.de_texto(editor.text, ruta_res, proyecto)
	if _linea_error >= 0 and _linea_error < editor.get_line_count():
		editor.set_line_background_color(_linea_error, Color(0, 0, 0, 0))
	_linea_error = -1
	if ultimo.error.is_empty():
		var n := ultimo.etiquetas().size()
		_poner_estado(("Compila bien: %d scripts." % n) + ("" if not tiene_cambios() else " Sin guardar."), NovaEstilo.TEXTO_ESTADO)
		return
	var m := RegEx.create_from_string("line (\\d+):").search(ultimo.error)
	if m != null:
		_linea_error = int(m.get_string(1)) - 1
		if _linea_error >= 0 and _linea_error < editor.get_line_count():
			editor.set_line_background_color(_linea_error, NovaEstilo.ACENTO_FONDO)
	_poner_estado("No compila: " + ultimo.error, NovaEstilo.TEXTO_ERROR)


func abrir_fuera() -> void:
	if tiene_cambios():
		guardar()
	var abs := proyecto.a_abs(ruta_res)
	if not FileAccess.file_exists(abs):
		_poner_estado("Guarda primero: el archivo no existe.", NovaEstilo.TEXTO_AVISO)
		return
	if OS.shell_open(abs) != OK:
		_poner_estado("El sistema no tiene un programa para abrir .pks.", NovaEstilo.TEXTO_AVISO)


## Cierra la ventana; si hay cambios sin guardar, pregunta antes.
func cerrar() -> void:
	var w := get_window()
	if not tiene_cambios():
		if w != get_tree().root:
			w.hide()
			w.queue_free()
		return
	if _confirmar == null:
		_confirmar = ConfirmationDialog.new()
		_confirmar.title = "Cambios sin guardar"
		_confirmar.dialog_text = "%s tiene cambios sin guardar." % ruta_res.get_file()
		_confirmar.ok_button_text = "Guardar y cerrar"
		_confirmar.cancel_button_text = "Seguir editando"
		_confirmar.add_button("Descartar", true, "descartar")
		_confirmar.confirmed.connect(func() -> void:
			if guardar() == OK:
				_texto_guardado = editor.text
				cerrar())
		_confirmar.custom_action.connect(func(_a: StringName) -> void:
			_confirmar.hide()
			editor.text = _texto_guardado
			cerrar())
		add_child(_confirmar)
	_confirmar.popup_centered()


func _al_cambiar() -> void:
	_temporizador.start()


func _poner_estado(texto: String, variante: StringName) -> void:
	estado.text = texto
	estado.theme_type_variation = variante


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode == KEY_S and e.is_command_or_control_pressed() and editor.has_focus():
		guardar()
		get_viewport().set_input_as_handled()
