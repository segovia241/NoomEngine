extends HBoxContainer
class_name NovaFilaCampo
## Fila «etiqueta + control» de los formularios de Nova (docs/ESTILO_NOVA.md):
##   formulario.add_child(NovaFilaCampo.crear("Nombre", LineEdit.new()))
## La etiqueta va con la variante TextoSecundario y un ancho fijo para que los controles de
## varias filas queden alineados; el control ocupa el resto.

const ANCHO_ETIQUETA := 110

var etiqueta: Label
var control: Control


static func crear(texto: String, campo: Control, ancho := ANCHO_ETIQUETA) -> NovaFilaCampo:
	var fila := NovaFilaCampo.new()
	fila.add_theme_constant_override("separation", 8)
	fila.etiqueta = Label.new()
	fila.etiqueta.text = texto
	fila.etiqueta.theme_type_variation = NovaEstilo.TEXTO_SECUNDARIO
	fila.etiqueta.custom_minimum_size = Vector2(ancho, 0)
	fila.add_child(fila.etiqueta)
	fila.control = campo
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(campo)
	return fila
