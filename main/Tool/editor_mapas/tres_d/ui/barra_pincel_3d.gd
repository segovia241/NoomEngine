class_name BarraPincel3D
extends HBoxContainer
## Las opciones del Pincel y la Goma del editor de mapas 3D (se ve con esas herramientas): tamaño
## del pincel (1, 3 o 5 celdas), celda (la del modelo, 8, 16, 32 o la rejilla de la barra), giro al
## azar y, para la goma, si borra solo el modelo elegido en la paleta. Cambia el Pincel3D de
## `herr` (HerrPincel3D).

const TAMANOS := [1, 3, 5]
## [lado, texto]: 0 = la del modelo; -1 = la rejilla de la barra.
const CELDAS := [[0.0, "Celda del modelo"], [8.0, "Celda 8"], [16.0, "Celda 16 (casilla)"], [32.0, "Celda 32"], [-1.0, "Celda: la rejilla"]]

var herr: HerrPincel3D
var tam: OptionButton
var celda: OptionButton
var giro: CheckBox
var solo: CheckBox
var aviso: Label


func _init(h: HerrPincel3D) -> void:
	herr = h
	name = "BarraPincel3D"
	var titulo := Label.new()
	titulo.text = "Pincel:"
	add_child(titulo)
	tam = OptionButton.new()
	tam.tooltip_text = "Celdas por lado del pincel"
	for n: int in TAMANOS:
		tam.add_item("%d × %d" % [n, n])
	tam.focus_mode = Control.FOCUS_NONE
	tam.item_selected.connect(func(i: int) -> void: herr.logica.tam = TAMANOS[i])
	add_child(tam)
	celda = OptionButton.new()
	celda.tooltip_text = "Una instancia por celda. La del modelo: 16 la hierba y las flores, 32 los árboles"
	for c: Array in CELDAS:
		celda.add_item(c[1])
	celda.focus_mode = Control.FOCUS_NONE
	celda.item_selected.connect(func(i: int) -> void: herr.logica.celda = CELDAS[i][0])
	add_child(celda)
	giro = CheckBox.new()
	giro.text = "Giro al azar"
	giro.tooltip_text = "Cada instancia girada 0, 90, 180 o 270°"
	giro.focus_mode = Control.FOCUS_NONE
	giro.toggled.connect(func(v: bool) -> void: herr.logica.giro_azar = v)
	add_child(giro)
	solo = CheckBox.new()
	solo.text = "Goma: solo ese modelo"
	solo.tooltip_text = "La goma borra solo los props del modelo elegido en la paleta (si no, todos los que estén debajo)"
	solo.button_pressed = herr.logica.solo_modelo
	solo.focus_mode = Control.FOCUS_NONE
	solo.toggled.connect(func(v: bool) -> void: herr.logica.solo_modelo = v)
	add_child(solo)
	aviso = Label.new()
	aviso.theme_type_variation = NovaEstilo.TEXTO_ESTADO
	add_child(aviso)


## Pone el texto de ayuda según la herramienta y el modelo.
func actualizar() -> void:
	if herr.goma:
		aviso.text = "Arrastra para borrar lo que hay bajo el pincel."
	elif herr.modelo.is_empty():
		aviso.text = "Elige en la paleta qué pintar (Naturaleza: árboles, hierba, flores)."
	else:
		aviso.text = "Arrastra para pintar %s (una por celda)." % herr.modelo.get_base_dir().get_file()
