class_name HerrTerreno3D
extends HBoxContainer
## Pinceles de terreno del editor de mapas 3D (la segunda fila de la barra): Subir, Bajar, Aplanar,
## Pintar, Rampa, Escalera y Quitar, con el material, el tamaño del pincel (1, 3 o 5 casillas) y el
## paso de altura (8 o 16). Se pinta como los tiles del 2D: clic y arrastrar sobre el mapa; cada
## casilla cambia una vez por trazo y el trazo entero es UN paso de deshacer (ComandoTerreno3D).
## La casilla «Bordes» pone o quita los bordes automáticos de la capa (orilla, hierba sobre el camino,
## bordillo, pie de las paredes; CapaTerreno3D.FRANJAS), también un paso de deshacer.
##
## También dibuja la capa de terreno editable en la vista (la misma malla que el juego, CapaTerreno3D),
## la vista previa del pincel y, con «Colisiones», los bordes que no se pueden cruzar (desniveles).
## docs/EDITOR_MAPAS_3D.md, «Terreno».

enum Pincel { SUBIR, BAJAR, APLANAR, PINTAR, RAMPA, ESCALERA, QUITAR, BLOQUEAR, LIBERAR, RECORTAR, RESTAURAR }

const BOTONES := [
	[Pincel.SUBIR, "Subir", "Levantar las casillas del pincel (un paso de altura por trazo)"],
	[Pincel.BAJAR, "Bajar", "Bajar las casillas del pincel"],
	[Pincel.APLANAR, "Aplanar", "Dejar las casillas a la altura de donde empieza el trazo"],
	[Pincel.PINTAR, "Pintar", "Poner el material (y su tipo de casilla: hierba alta = encuentros, agua = surf)"],
	[Pincel.RAMPA, "Rampa", "Rampa hacia la casilla vecina más alta de la capa"],
	[Pincel.ESCALERA, "Escalera", "Escalera hacia la casilla vecina más alta de la capa"],
	[Pincel.QUITAR, "Quitar", "Quitar casillas de la capa (vuelve el suelo de B2W2)"],
]
## Segunda tanda (detrás de «Colisión:»): colisiones y lo horneado en los trozos de B2W2.
const BOTONES_COLISION := [
	[Pincel.BLOQUEAR, "Bloquear", "Las casillas no se pueden pisar (sin cambiar el suelo)"],
	[Pincel.LIBERAR, "Liberar", "Las casillas se pueden pisar aunque el suelo de B2W2 las bloquee"],
	[Pincel.RECORTAR, "Recortar", "Quitar lo que viene dentro del mapa de B2W2 y sobresale del suelo (árboles, setos, farolas…); con «y su colisión», también deja pisar"],
	[Pincel.RESTAURAR, "Restaurar", "Deshace Bloquear, Liberar y Recortar en las casillas: vuelve lo de B2W2"],
]
const NOMBRES := {
	Pincel.SUBIR: "Subir", Pincel.BAJAR: "Bajar", Pincel.APLANAR: "Aplanar", Pincel.PINTAR: "Pintar",
	Pincel.RAMPA: "Rampa", Pincel.ESCALERA: "Escalera", Pincel.QUITAR: "Quitar", Pincel.BLOQUEAR: "Bloquear",
	Pincel.LIBERAR: "Liberar", Pincel.RECORTAR: "Recortar", Pincel.RESTAURAR: "Restaurar",
}
const TAMANOS := [1, 3, 5]
const PASOS := [16, 8]

var editor: EditorMapas3D
var pincel: int = Pincel.SUBIR
var material_sel: int = CapaTerreno3D.MAT_HIERBA
var tamano := 1
var paso := 16
var botones: Dictionary = {}   # {Pincel: Button}
var lista_material: OptionButton
var lista_tamano: OptionButton
var lista_paso: OptionButton
## Recortar también libera la colisión de las casillas que bloqueaban (el árbol quitado ya no estorba).
var recortar_colision := true
var casilla_colision: CheckBox
## Bordes automáticos de la capa (orilla, hierba sobre el camino, bordillo, pie de las paredes).
var casilla_bordes: CheckBox

var _malla: MeshInstance3D
var _vista_pincel: MeshInstance3D
var _bordes: MeshInstance3D
var _trabajo: CapaTerreno3D
var _original: CapaTerreno3D
var _tocadas: Dictionary = {}
var _altura_inicio := 0
var _dir_rampa := 0


## Crea la fila y la engancha al editor (botones en el grupo de Seleccionar / Colocar).
func conectar(e: EditorMapas3D) -> void:
	editor = e
	var etiqueta := Label.new()
	etiqueta.text = "Terreno:"
	add_child(etiqueta)
	for d in BOTONES + [null] + BOTONES_COLISION:
		if d == null:
			add_child(VSeparator.new())
			var et := Label.new()
			et.text = "Colisión:"
			add_child(et)
			continue
		var b := Button.new()
		b.text = d[1]
		b.tooltip_text = d[2]
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.button_group = editor.boton_seleccionar.button_group
		var p: int = d[0]
		b.pressed.connect(func() -> void: elegir(p))
		add_child(b)
		botones[p] = b
	add_child(VSeparator.new())
	lista_material = OptionButton.new()
	lista_material.tooltip_text = "Material de Pintar y de las casillas nuevas"
	for m: Array in CapaTerreno3D.MATERIALES:
		lista_material.add_item(m[0])
	lista_material.focus_mode = Control.FOCUS_NONE
	lista_material.item_selected.connect(func(i: int) -> void: material_sel = i)
	add_child(lista_material)
	lista_tamano = OptionButton.new()
	lista_tamano.tooltip_text = "Tamaño del pincel (casillas)"
	for t: int in TAMANOS:
		lista_tamano.add_item("%d×%d" % [t, t])
	lista_tamano.focus_mode = Control.FOCUS_NONE
	lista_tamano.item_selected.connect(func(i: int) -> void:
		tamano = TAMANOS[i]
		_dibujar_pincel())
	add_child(lista_tamano)
	lista_paso = OptionButton.new()
	lista_paso.tooltip_text = "Lo que suben o bajan Subir y Bajar (16 = una casilla: acantilado; 8 = escalón que se puede andar)"
	for h: int in PASOS:
		lista_paso.add_item("Paso %d" % h)
	lista_paso.focus_mode = Control.FOCUS_NONE
	lista_paso.item_selected.connect(func(i: int) -> void: paso = PASOS[i])
	add_child(lista_paso)
	casilla_colision = CheckBox.new()
	casilla_colision.text = "y su colisión"
	casilla_colision.tooltip_text = "Recortar también deja pisar las casillas que bloqueaban"
	casilla_colision.button_pressed = recortar_colision
	casilla_colision.focus_mode = Control.FOCUS_NONE
	casilla_colision.toggled.connect(func(si: bool) -> void: recortar_colision = si)
	add_child(casilla_colision)
	add_child(VSeparator.new())
	casilla_bordes = CheckBox.new()
	casilla_bordes.text = "Bordes"
	casilla_bordes.tooltip_text = "Bordes automáticos al pintar, como en B2W2: orilla del agua, hierba sobre el camino y la arena, bordillo de la baldosa y pie de roca de las paredes"
	casilla_bordes.button_pressed = true
	casilla_bordes.focus_mode = Control.FOCUS_NONE
	casilla_bordes.toggled.connect(poner_bordes)
	add_child(casilla_bordes)
	var vista := editor.vista
	_malla = MeshInstance3D.new()
	_malla.name = "TerrenoEditable"
	vista.mundo.add_child(_malla)
	_vista_pincel = MeshInstance3D.new()
	_vista_pincel.name = "VistaPincel"
	_vista_pincel.mesh = ImmediateMesh.new()
	_vista_pincel.material_override = VistaMapa3D._material_lineas(Color(1.0, 1.0, 1.0))
	vista.vp.add_child(_vista_pincel)
	_bordes = MeshInstance3D.new()
	_bordes.name = "BordesTerreno"
	vista._colisiones.add_child(_bordes)
	vista.trazo_terreno.connect(_al_trazo)
	vista.cursor_cambiado.connect(func(_c: Vector2i, _p: Vector3, _b: bool) -> void: _dibujar_pincel())


## Elige un pincel y pone la herramienta Terreno en la vista.
func elegir(p: int) -> void:
	pincel = p
	(botones[p] as Button).button_pressed = true
	editor.vista.poner_herramienta(VistaMapa3D.Herramienta.TERRENO)
	editor._panel_derecho()
	# Las colisiones se pintan viéndolas.
	if p in [Pincel.BLOQUEAR, Pincel.LIBERAR, Pincel.RECORTAR, Pincel.RESTAURAR]:
		editor.ver_colisiones(true)
	_dibujar_pincel()


func activo() -> bool:
	return editor != null and editor.vista.herramienta == VistaMapa3D.Herramienta.TERRENO


## Vuelve a dibujar la capa como está en el documento (al abrir, tras cada cambio, deshacer o rehacer).
func refrescar() -> void:
	if editor == null or editor.doc == null:
		return
	_dibujar(editor.doc.terreno.capa)
	casilla_bordes.set_pressed_no_signal(editor.doc.terreno.capa.bordes)
	editor.vista.aplicar_recortes()
	editor.vista._construir_colisiones()


## Pone o quita los bordes automáticos de la capa (un paso de deshacer).
func poner_bordes(si: bool) -> bool:
	if editor == null or editor.doc == null or editor.doc.terreno.capa.bordes == si:
		return false
	var c := editor.doc.terreno.capa.duplicar()
	c.bordes = si
	if c.vacia() or not editor.ejecutar(ComandoTerreno3D.new(c, "Bordes del terreno" if si else "Sin bordes del terreno")):
		refrescar()
		return false
	return true


# --- Trazo ----------------------------------------------------------------------------------------

func _al_trazo(fase: int, c: Vector2i) -> void:
	match fase:
		0: empezar(c)
		1: seguir(c)
		2: terminar()


func empezar(c: Vector2i) -> void:
	var doc := editor.doc
	if doc == null:
		return
	_original = doc.terreno.capa
	_trabajo = _original.duplicar()
	doc.terreno.poner_capa(_trabajo)
	_tocadas.clear()
	_altura_inicio = _trabajo.altura_de(c)
	_dir_rampa = _trabajo.direccion_rampa(c) if pincel in [Pincel.RAMPA, Pincel.ESCALERA] else 0
	if pincel in [Pincel.RAMPA, Pincel.ESCALERA] and _dir_rampa == 0:
		editor.avisar("La rampa sube hacia una casilla vecina más alta de la capa: no hay ninguna junto a (%d, %d)." % [c.x, c.y], true)
	seguir(c)


func seguir(c: Vector2i) -> void:
	if _trabajo == null:
		return
	var cambio := false
	for k in CapaTerreno3D.pincel(c, tamano):
		if _tocadas.has(k):
			continue
		_tocadas[k] = true
		cambio = true
		match pincel:
			Pincel.SUBIR:
				_trabajo.poner_altura(k, _trabajo.altura_de(k) + paso, material_sel)
			Pincel.BAJAR:
				_trabajo.poner_altura(k, _trabajo.altura_de(k) - paso, material_sel)
			Pincel.APLANAR:
				_trabajo.poner_altura(k, _altura_inicio, material_sel)
				_trabajo.poner_rampa(k, 0, false, material_sel)
			Pincel.PINTAR:
				_trabajo.pintar(k, material_sel)
			Pincel.RAMPA, Pincel.ESCALERA:
				if _dir_rampa > 0:
					_trabajo.poner_rampa(k, _dir_rampa, pincel == Pincel.ESCALERA, material_sel)
			Pincel.QUITAR:
				_trabajo.quitar(k)
			Pincel.BLOQUEAR:
				_trabajo.colisiones[k] = 1
			Pincel.LIBERAR:
				_trabajo.colisiones[k] = 0
			Pincel.RECORTAR:
				_trabajo.recortes[k] = true
				if recortar_colision and editor.doc.terreno.bloquea_sin_forzar(k):
					_trabajo.colisiones[k] = 0
			Pincel.RESTAURAR:
				_trabajo.recortes.erase(k)
				_trabajo.colisiones.erase(k)
	if cambio:
		_dibujar(_trabajo)
		if pincel >= Pincel.BLOQUEAR:
			editor.vista.aplicar_recortes()
			editor.vista._construir_colisiones()
		_dibujar_pincel()


## Suelta el ratón: el trazo entero pasa al documento como un comando (un paso de deshacer).
func terminar() -> bool:
	if _trabajo == null:
		return false
	var doc := editor.doc
	var hecho := _trabajo
	_trabajo = null
	doc.terreno.poner_capa(_original)
	var nombre: String = NOMBRES[pincel] + (" colisión" if pincel in [Pincel.BLOQUEAR, Pincel.LIBERAR] else " terreno")
	if hecho.firma() == _original.firma() or not editor.ejecutar(ComandoTerreno3D.new(hecho, nombre)):
		refrescar()
		return false
	return true


## Un trazo entero de una vez (para atajos y pruebas): empieza en la primera casilla y pasa por las demás.
func trazo(casillas: Array[Vector2i]) -> bool:
	if casillas.is_empty():
		return false
	empezar(casillas[0])
	for i in range(1, casillas.size()):
		seguir(casillas[i])
	return terminar()


# --- Dibujo ----------------------------------------------------------------------------------------

func _dibujar(capa: CapaTerreno3D) -> void:
	_malla.mesh = capa.malla(editor.doc.raiz_abs)
	_dibujar_bordes(capa)


## Bordes que no se pueden cruzar andando entre casillas de la capa y sus vecinas (desniveles de más
## de 8 y lados de las rampas): una franja roja vertical, dentro de la capa «Colisiones».
func _dibujar_bordes(capa: CapaTerreno3D) -> void:
	var im := ImmediateMesh.new()
	var hay := false
	for c: Vector2i in CapaTerreno3D.ordenadas(capa.celdas):
		for l in CapaTerreno3D.LADOS.size():
			var lado: Array = CapaTerreno3D.LADOS[l]
			var v: Vector2i = c + lado[0]
			# Cada borde entre dos casillas de la capa, una vez.
			if capa.tiene(v) and (v.y < c.y or (v.y == c.y and v.x < c.x)):
				continue
			if capa.permite_paso(c, v) and capa.permite_paso(v, c):
				continue
			var e := CapaTerreno3D.esquinas(capa.celdas, c)
			var x0 := c.x * 16.0
			var z0 := c.y * 16.0
			var esq := [Vector3(x0, 0, z0), Vector3(x0 + 16, 0, z0), Vector3(x0 + 16, 0, z0 + 16), Vector3(x0, 0, z0 + 16)]
			var a: Vector3 = esq[lado[1]]
			var b: Vector3 = esq[lado[2]]
			a.y = e[lado[1]] + 1.0
			b.y = e[lado[2]] + 1.0
			if not hay:
				im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
				hay = true
			for p in [a, b, b + Vector3(0, 5, 0), a, b + Vector3(0, 5, 0), a + Vector3(0, 5, 0)]:
				im.surface_add_vertex(p)
	if hay:
		im.surface_end()
	_bordes.mesh = im
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.95, 0.15, 0.15, 0.6)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_bordes.material_override = mat


## El contorno de las casillas del pincel sobre el terreno, bajo el cursor.
func _dibujar_pincel() -> void:
	var im := _vista_pincel.mesh as ImmediateMesh
	im.clear_surfaces()
	var vista := editor.vista if editor != null else null
	if vista == null or not activo() or not vista.hay_cursor or editor.doc == null:
		return
	var t := editor.doc.terreno
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for c in CapaTerreno3D.pincel(vista.cursor, tamano):
		var x0 := c.x * 16.0 + 0.5
		var z0 := c.y * 16.0 + 0.5
		var x1 := x0 + 15.0
		var z1 := z0 + 15.0
		var q := [Vector3(x0, 0, z0), Vector3(x1, 0, z0), Vector3(x1, 0, z1), Vector3(x0, 0, z1)]
		for i in 4:
			q[i].y = t.altura_en(Vector3(q[i].x, 0, q[i].z)) + 0.5 if t.dentro(q[i]) else 0.5
		for i in 4:
			im.surface_add_vertex(q[i])
			im.surface_add_vertex(q[(i + 1) % 4])
	im.surface_end()
