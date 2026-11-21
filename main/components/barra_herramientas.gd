extends PanelContainer
class_name NovaBarraHerramientas
## Barra de herramientas de Nova (docs/ESTILO_NOVA.md): un panel con la variante
## BarraHerramientas y una fila que salta de línea si no cabe (HFlowContainer).
##   var barra := NovaBarraHerramientas.new()
##   barra.boton("Guardar", "Guarda los cambios", guardar)
##   barra.separador()
##   padre.add_child(barra)
## Los controles se añaden a `fila` (también se puede hacer barra.fila.add_child(control)).

var fila := HFlowContainer.new()


func _init() -> void:
	theme_type_variation = NovaEstilo.BARRA_HERRAMIENTAS
	fila.add_theme_constant_override("h_separation", 4)
	fila.add_theme_constant_override("v_separation", 6)
	add_child(fila)


## Añade un botón (sin foco de teclado, para no robárselo al editor) y lo devuelve.
func boton(texto: String, ayuda := "", al_pulsar := Callable(), variante := &"") -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = ayuda
	b.focus_mode = Control.FOCUS_NONE
	b.theme_type_variation = variante
	if al_pulsar.is_valid():
		b.pressed.connect(al_pulsar)
	fila.add_child(b)
	return b


func separador() -> VSeparator:
	var s := VSeparator.new()
	fila.add_child(s)
	return s
