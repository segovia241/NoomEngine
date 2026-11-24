class_name DialogoCabecera3D
extends ConfirmationDialog
## «Mapa…» del editor de mapas 3D: la cabecera del mapa (Cabecera3D): nombre del lugar, cartel, escudo,
## música, clima, tipo (exterior, zona para las transiciones, entorno de los combates), encuentros,
## cámara (distancia, inclinación, campo de visión), casilla de llegada y color de fondo. Al aceptar, un
## paso de deshacer.

var editor: EditorMapas3D
var campo_nombre: LineEdit
var lista_cartel: OptionButton
var campo_escudo: SpinBox
var lista_musica: OptionButton
var lista_clima: OptionButton
var casilla_exterior: CheckBox
var lista_zona: OptionButton
var lista_entorno: OptionButton
var lista_encuentros: OptionButton
var campo_distancia: SpinBox
var campo_inclinacion: SpinBox
var campo_vision: SpinBox
var color_fondo: ColorPickerButton
## La casilla donde se empieza (DEBUG > Mapas 3D, partida nueva) si no se llega por un warp.
var campo_llegada_x: SpinBox
var campo_llegada_z: SpinBox
var _musicas: PackedStringArray = PackedStringArray()
var _encuentros: PackedStringArray = PackedStringArray()
var _climas: PackedStringArray = PackedStringArray()
## Los valores al abrir (aplicar solo pasa lo que cambió).
var _inicial: Dictionary = {}


func _init(e: EditorMapas3D) -> void:
	editor = e
	title = "Cabecera del mapa 3D"
	ok_button_text = "Aplicar"
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(420, 0)
	add_child(box)
	campo_nombre = LineEdit.new()
	campo_nombre.tooltip_text = "El nombre que sale en el cartel del lugar"
	box.add_child(NovaFilaCampo.crear("Nombre", campo_nombre, 130))
	lista_cartel = OptionButton.new()
	for c: Array in Cabecera3D.CARTELES:
		lista_cartel.add_item(c[1], c[0])
	lista_cartel.tooltip_text = "Cuándo sale el cartel del lugar al entrar (place_display de B2W2)"
	box.add_child(NovaFilaCampo.crear("Cartel del lugar", lista_cartel, 130))
	campo_escudo = SpinBox.new()
	campo_escudo.min_value = -1
	campo_escudo.max_value = 300
	campo_escudo.tooltip_text = "El escudo del cartel (name_icon de B2W2: 11 ciudad, 107 pueblo…; -1 ninguno)"
	box.add_child(NovaFilaCampo.crear("Escudo", campo_escudo, 130))
	lista_musica = OptionButton.new()
	lista_musica.fit_to_longest_item = false
	box.add_child(NovaFilaCampo.crear("Música", lista_musica, 130))
	lista_clima = OptionButton.new()
	box.add_child(NovaFilaCampo.crear("Clima", lista_clima, 130))
	casilla_exterior = CheckBox.new()
	casilla_exterior.text = "Exterior"
	casilla_exterior.tooltip_text = "Sin marcar: un interior (los combates de entrenador usan su transición)"
	box.add_child(NovaFilaCampo.crear("Tipo", casilla_exterior, 130))
	lista_zona = OptionButton.new()
	for z: Array in Cabecera3D.ZONAS:
		lista_zona.add_item(z[1], z[0])
	lista_zona.tooltip_text = "Elige la transición de los warps al entrar y salir (las tablas de B2W2)"
	box.add_child(NovaFilaCampo.crear("Zona", lista_zona, 130))
	lista_entorno = OptionButton.new()
	for t: Array in Cabecera3D.ENTORNOS:
		lista_entorno.add_item(t[1])
	box.add_child(NovaFilaCampo.crear("Combates", lista_entorno, 130))
	lista_encuentros = OptionButton.new()
	lista_encuentros.fit_to_longest_item = false
	lista_encuentros.tooltip_text = "La tabla de Pokémon salvajes de la hierba alta y el agua (data/encounters)"
	box.add_child(NovaFilaCampo.crear("Encuentros", lista_encuentros, 130))
	campo_distancia = _numero(60, 600, 1)
	box.add_child(NovaFilaCampo.crear("Cámara: distancia", campo_distancia, 130))
	campo_inclinacion = _numero(10, 89, 0.1)
	box.add_child(NovaFilaCampo.crear("Inclinación (°)", campo_inclinacion, 130))
	campo_vision = _numero(10, 90, 0.1)
	box.add_child(NovaFilaCampo.crear("Campo de visión (°)", campo_vision, 130))
	campo_llegada_x = _numero(-100000, 100000, 1)
	campo_llegada_x.tooltip_text = "La casilla donde se empieza en el mapa (si no se llega por un warp)"
	box.add_child(NovaFilaCampo.crear("Llegada X", campo_llegada_x, 130))
	campo_llegada_z = _numero(-100000, 100000, 1)
	box.add_child(NovaFilaCampo.crear("Llegada Z", campo_llegada_z, 130))
	color_fondo = ColorPickerButton.new()
	color_fondo.custom_minimum_size = Vector2(0, 28)
	box.add_child(NovaFilaCampo.crear("Fondo", color_fondo, 130))
	confirmed.connect(aplicar)


func _numero(minimo: float, maximo: float, paso: float) -> SpinBox:
	var s := SpinBox.new()
	s.min_value = minimo
	s.max_value = maximo
	s.step = paso
	return s


## Lo rellena con el mapa abierto y lo enseña.
func abrir() -> void:
	llenar()
	popup_centered()


func llenar() -> void:
	var doc := editor.doc
	if doc == null:
		return
	var info := doc.info
	campo_nombre.text = String(info.get("nombre", doc.zona))
	lista_cartel.select(maxi(0, lista_cartel.get_item_index(int(info.get("cartel", 1)))))
	campo_escudo.value = int(info.get("icono_nombre", -1))
	_musicas = Cabecera3D.recursos(doc.raiz_abs, Cabecera3D.MUSICA)
	lista_musica.clear()
	lista_musica.add_item("(la del JSON o ninguna)")
	for m in _musicas:
		lista_musica.add_item(m.get_file().get_basename())
	lista_musica.select(_musicas.find(String(info.get("pista_musica", ""))) + 1)
	_climas = Cabecera3D.climas()
	lista_clima.clear()
	for c in _climas:
		lista_clima.add_item(Cabecera3D.nombre_clima(c))
	lista_clima.select(maxi(0, _climas.find(String(info.get("clima", "CLEAR")))))
	casilla_exterior.button_pressed = bool(info.get("exterior", true))
	lista_zona.select(maxi(0, lista_zona.get_item_index(int(info.get("efecto_transicion", 0)))))
	var ent := String(info.get("entorno", "ground"))
	for i in Cabecera3D.ENTORNOS.size():
		if Cabecera3D.ENTORNOS[i][0] == ent:
			lista_entorno.select(i)
	_encuentros = Cabecera3D.recursos(doc.raiz_abs, Cabecera3D.ENCUENTROS)
	lista_encuentros.clear()
	lista_encuentros.add_item("(ninguna)")
	for t in _encuentros:
		lista_encuentros.add_item(t.get_file().get_basename())
	lista_encuentros.select(_encuentros.find(String(info.get("encuentros", ""))) + 1)
	var cam := Cabecera3D.camara(info)
	campo_distancia.value = float(cam["distancia"])
	campo_inclinacion.value = Cabecera3D.a_grados(float(cam["pitch"]))
	campo_vision.value = Cabecera3D.a_grados(float(cam["fov"])) * 2.0
	var ll: Array = info.get("llegada", [0, 0])
	campo_llegada_x.value = int(ll[0])
	campo_llegada_z.value = int(ll[1])
	var f: Array = info.get("fondo", [0.52, 0.77, 0.97])
	color_fondo.color = Color(float(f[0]), float(f[1]), float(f[2]))
	_inicial = valores()


## Los valores del diálogo como irían al JSON (null = sin la clave).
func valores() -> Dictionary:
	var cam := Cabecera3D.camara(editor.doc.info)
	cam["distancia"] = campo_distancia.value
	cam["pitch"] = Cabecera3D.a_idx(campo_inclinacion.value)
	cam["fov"] = Cabecera3D.a_idx(campo_vision.value / 2.0)
	var mus := lista_musica.selected - 1
	var enc := lista_encuentros.selected - 1
	var c := color_fondo.color
	return {
		"nombre": campo_nombre.text.strip_edges(),
		"cartel": lista_cartel.get_selected_id(),
		"icono_nombre": int(campo_escudo.value) if campo_escudo.value >= 0 else null,
		"pista_musica": _musicas[mus] if mus >= 0 else null,
		"clima": _climas[maxi(0, lista_clima.selected)],
		"exterior": casilla_exterior.button_pressed,
		"efecto_transicion": lista_zona.get_selected_id(),
		"entorno": Cabecera3D.ENTORNOS[maxi(0, lista_entorno.selected)][0],
		"encuentros": _encuentros[enc] if enc >= 0 else null,
		"camara": cam,
		"fondo": [snappedf(c.r, 0.0001), snappedf(c.g, 0.0001), snappedf(c.b, 0.0001)],
		"llegada": [int(campo_llegada_x.value), int(campo_llegada_z.value)],
	}


## Pasa al JSON del mapa lo que cambió en el diálogo desde que se abrió (un paso de deshacer; nada si no
## cambió nada: las claves que el mapa no tenía se quedan sin poner).
func aplicar() -> bool:
	if editor.doc == null:
		return false
	var ahora := valores()
	var cambio := {}
	for k in ahora:
		if JSON.stringify(ahora[k]) != JSON.stringify(_inicial.get(k)):
			# Como lo leído del disco (los números del JSON son float).
			cambio[k] = JSON.parse_string(JSON.stringify(ahora[k])) if ahora[k] != null else null
	if cambio.is_empty():
		return false
	var hecho := editor.ejecutar(Cabecera3D.Cambiar.new(cambio))
	if hecho:
		editor.vista.camara.environment.background_color = color_fondo.color
	_inicial = valores()
	return hecho
