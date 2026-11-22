class_name PartyScreen
extends Control
## La lista del equipo de Pokémon Black 2 / White 2 (overlay 165 de pokebw2: pokelist.c, plist_sys.c,
## plist_plate.c, plist_menu.c), adaptada a la pantalla de Nova (320 × 180 a ×2): las seis placas en
## dos columnas sobre el fondo de cuadrícula, la barra de abajo con el mensaje y los botones, el menú de
## cada Pokémon y el cambio de posición con las placas que salen deslizándose y vuelven.
##
## Escena plantilla: scenes/ui/party/party_screen.tscn. Todo son nodos editables; las placas son la
## escena `plate_scene` (PartyPlate) y el menú, `Menu` (PartyMenu). Gráficos de
## tools/rpg/build_bw2_equipo.py (graphics/ui/equipo).
##
## Estados (los de PokeListWork.state):
##   ELEGIR         el cursor sobre una placa (seleccionada, con el borde que late): cruceta (arriba y
##                  abajo saltan de fila, izquierda y derecha de columna; da la vuelta y se salta los
##                  huecos), A abre su menú (o la elige, en el modo ELEGIR), B cierra.
##   MENU           el menú del Pokémon (DATOS, CAMBIAR, OBJETO, SALIR y los de `menu_pedido`), con el
##                  resto oscurecido y el brillo quieto (PokeList_OpenMenu).
##   MENU_OBJETO    DAR (la mochila en modo GIVE), QUITAR, SALIR.
##   ELEGIR_CAMBIO  «¿Con quién?»: la placa elegida queda marcada (verde) y el cursor va en «marcado y
##                  seleccionado»; A en otra empieza el cambio, A en la misma o B lo cancela.
##   CAMBIANDO      las dos placas salen 16 pasos de una pieza por su lado, se cambian y vuelven
##                  (PokeList_UpdateSwap), con sus sonidos.
##
## Modos: CAMPO (desde el menú del mapa), ELEGIR (elegir un Pokémon que cumpla `filtro`; emite
## `pokemon_elegido` y se cierra) y COMBATE (la lista del combate, b_plist_main.c de B2W2: el equipo en
## el orden del combate, `opciones.lista`; su menú es CAMBIAR, DATOS, SALIR; CAMBIAR pasa por
## `opciones.validar`, que devuelve el mensaje de por qué no puede salir —sin PS, ya combatiendo, ya
## elegido por el otro puesto…— o "" si puede, y entonces emite `pokemon_elegido`; con
## `opciones.puede_cancelar = false` (cambio forzado) B no la cierra).
##
## Abrir encima de cualquier escena:
##   var lista := PartyScreen.open_overlay(self)
##   lista.closed.connect(...)
## Callbacks: las señales de abajo; `menu_pedido` para añadir opciones propias al menú de un Pokémon
## (entradas.append({"texto": "VUELO", "id": &"vuelo", "accion": func(i): ...})).

signal closed
signal pokemon_elegido(indice: int)
## DATOS en el menú (la ficha del Pokémon la abre quien escuche).
signal datos_pedidos(indice: int)
signal cambiados(a: int, b: int)
signal objeto_dado(indice: int, objeto: StringName, anterior: StringName)
signal objeto_quitado(indice: int, objeto: StringName)
## Antes de abrir el menú de un Pokémon: se pueden añadir entradas propias a `entradas`
## ({"texto", "id", "accion": Callable(indice)}); van antes de SALIR.
signal menu_pedido(indice: int, entradas: Array)

enum Modo { CAMPO, ELEGIR, COMBATE }
enum Estado { CERRADA, ENTRANDO, ELEGIR, MENU, MENU_OBJETO, ELEGIR_CAMBIO, CAMBIANDO, SALIENDO }

const ESCENA := "res://scenes/ui/party/party_screen.tscn"

@export var plate_scene: PackedScene = preload("res://scenes/ui/party/party_plate.tscn")
## Esquina de cada placa en la pantalla de 320 × 180 (sPlatePos de B2W2, 0,8 / 128,16 … en la DS,
## centradas a lo ancho y 6 más arriba para que quepan sobre la barra).
@export var posiciones: Array[Vector2] = [Vector2(32, 2), Vector2(160, 10), Vector2(32, 50),
	Vector2(160, 58), Vector2(32, 98), Vector2(160, 106)]
## Fotogramas de una vuelta del brillo del borde (0x400 de 0x10000 por fotograma).
@export var fotogramas_brillo := 64
## Pasos del deslizamiento del cambio (de una pieza de 8 por fotograma).
@export var pasos_cambio := 16
## Repetición de la cruceta mantenida (fotogramas hasta la primera y entre las demás).
@export var repeticion_inicio := 20
@export var repeticion := 6

@export_group("Fondo con paralaje")
## El fondo de cuadrícula (BG3 de B2W2, que allí no se mueve) en un Parallax2D de Godot (`%Fondo`, en la
## raíz de la pantalla, sin escalar): su Sprite2D es la textura a ×2, `repeat_size` su tamaño en
## pantalla (512 × 512) y el nodo la repite (`repeat_times`) para cubrir todo; `autoscroll` lo mueve solo
## hacia abajo a la izquierda (de la esquina de arriba a la derecha a la de abajo a la izquierda), en
## píxeles de pantalla por segundo. Más capas: otros Parallax2D antes de `Escenario`.
@export var paralaje := true:
	set(v):
		paralaje = v
		if is_node_ready():
			%Fondo.autoscroll = autoscroll_fondo if v else Vector2.ZERO
@export var autoscroll_fondo := Vector2(-16, 12)

@export_group("Fundidos")
## Como B2W2 (EventFieldAppCall_Callback y PokeList_Main): el mapa funde a negro
## (FIELD_TRANSITION_FADE_BLACK: 16 fotogramas), la lista aparece desde negro (GFL_WipeSet 6, 1); al
## salir, la lista funde a negro (6) y el mapa se aclara (8). En segundos; 0 = de golpe.
@export var con_fundidos := true
@export var fundido_mapa_sale := 16.0 / 60.0
@export var fundido_lista_entra := 6.0 / 60.0
@export var fundido_lista_sale := 6.0 / 60.0
@export var fundido_mapa_entra := 8.0 / 60.0
## Al salir, el botón pulsado parpadea (TOUCHBAR_ANM_BACK_PRESS / CLOSE_PRESS: pulsado y normal, dos
## veces, 4 fotogramas cada uno) antes del fundido.
@export var fotogramas_pulsado := 4
@export var boton_volver_pulsado: Texture2D = preload("res://graphics/ui/equipo/boton_volver_pulsado.png")
@export var boton_cerrar_pulsado: Texture2D = preload("res://graphics/ui/equipo/boton_cerrar_pulsado.png")

@export_group("Textos")
@export var texto_elegir := "Elige a un Pokémon."
@export var texto_que_hacer := "¿Qué hacer con {nombre}?"
@export var texto_cambiar := "¿Con quién lo cambias?"
@export var texto_objeto := "¿Qué hacer con el objeto?"
@export var texto_no_lleva := "{nombre} no lleva ningún objeto."
@export var texto_quitado := "Has guardado {objeto} en la Mochila."
@export var texto_dado := "{nombre} lleva ahora {objeto}."
@export var texto_no_puede := "No puedes elegir ese Pokémon."
@export var menu_datos := "DATOS"
## DATOS abre la ficha del Pokémon (SummaryScreen, scenes/ui/summary/summary_screen.tscn) encima de la
## lista; con false solo emite `datos_pedidos` (para abrir una propia).
@export var abrir_ficha := true
## Opciones de la ficha (las de SummaryScreen.open_overlay: «acciones», «proveedor_datos», «perfil»).
var opciones_ficha: Dictionary = {}
## La ficha abierta desde DATOS (null si no hay).
var ficha: SummaryScreen
@export var menu_cambiar := "CAMBIAR"
@export var menu_objeto := "OBJETO"
@export var menu_salir := "SALIR"
@export var menu_entrar := "CAMBIAR"
@export var menu_dar := "DAR"
@export var menu_quitar := "QUITAR"

@export_group("Sonidos")
@export var sonido_cursor: AudioStream = preload("res://audio/sfx/ui/select.ogg")
@export var sonido_elegir: AudioStream = preload("res://audio/sfx/ui/decide.ogg")
@export var sonido_cancelar: AudioStream = preload("res://audio/sfx/ui/cancel.ogg")
@export var sonido_error: AudioStream = preload("res://audio/sfx/ui/beep.ogg")
@export var sonido_cambio_sale: AudioStream = preload("res://audio/sfx/ui/cambio_sale.ogg")
@export var sonido_cambio_entra: AudioStream = preload("res://audio/sfx/ui/cambio_entra.ogg")
## Salir con B (volver): SEQ_SE_CANCEL1, que es `sonido_cancelar`; con Start o el botón × (cerrar):
## SEQ_SE_CLOSE1.
@export var sonido_cerrar: AudioStream = preload("res://audio/sfx/ui/close.ogg")

var modo := Modo.CAMPO
var estado := Estado.CERRADA
var datos: PlayerData
## En el modo ELEGIR: func(p: PartyPokemon, indice: int) -> bool.
var filtro: Callable
var cursor := 0
## La placa marcada para el cambio (-1 = ninguna).
var marcado := -1
var placas: Array[PartyPlate] = []
## Lista propia de Pokémon (el combate: su orden y sus PS); vacía = el equipo de `datos`.
var lista: Array = []
## COMBATE: func(p: PartyPokemon, indice: int) -> String (mensaje de error, o "" si puede salir).
var validar: Callable
## B (y el botón de volver) cierran la lista; no en un cambio forzado.
var puede_cancelar := true
var _angulo := 0
var _brillo_quieto := false
var _paso := 0
var _saliendo := true
var _previas := 0
var _mantenida := 0
var _entradas_menu: Array = []


## Abre la lista encima de `host` (en una capa propia, que se borra al cerrar).
## `opciones`: {lista, validar, puede_cancelar, texto_elegir, fundidos: [mapa_sale, lista_entra,
## lista_sale, mapa_entra]} (sobre todo para el modo COMBATE).
static func open_overlay(host: Node, lista_modo: Modo = Modo.CAMPO, player_data: PlayerData = null,
		filtro_elegir: Callable = Callable(), scene_path: String = ESCENA, opciones: Dictionary = {}) -> PartyScreen:
	var capa := CanvasLayer.new()
	capa.layer = 30
	host.add_child(capa)
	var lista: PartyScreen = (load(scene_path) as PackedScene).instantiate()
	capa.add_child(lista)
	lista.closed.connect(capa.queue_free)
	lista.aplicar_opciones(opciones)
	lista.open(lista_modo, player_data, filtro_elegir)
	return lista


func aplicar_opciones(opciones: Dictionary) -> void:
	lista = opciones.get("lista", lista)
	validar = opciones.get("validar", validar)
	puede_cancelar = bool(opciones.get("puede_cancelar", puede_cancelar))
	texto_elegir = String(opciones.get("texto_elegir", texto_elegir))
	var f: Array = opciones.get("fundidos", [])
	if f.size() == 4:
		fundido_mapa_sale = f[0]
		fundido_lista_entra = f[1]
		fundido_lista_sale = f[2]
		fundido_mapa_entra = f[3]


func _ready() -> void:
	RpgInput.ensure_actions()
	%Fondo.autoscroll = autoscroll_fondo if paralaje else Vector2.ZERO
	%Menu.elegido.connect(_on_menu_elegido)
	%Menu.cancelado.connect(_on_menu_cancelado)
	%Menu.cerrar()
	%BotonVolver.gui_input.connect(_on_boton.bind(RpgInput.B))
	%BotonCerrar.gui_input.connect(_on_boton.bind(RpgInput.START))
	if estado == Estado.CERRADA and get_parent() == get_tree().root:
		open()   # abierta sola (F6): el equipo de la partida (o uno de ejemplo)


func open(lista_modo: Modo = Modo.CAMPO, player_data: PlayerData = null, filtro_elegir: Callable = Callable()) -> void:
	if not is_node_ready():
		await ready
	modo = lista_modo
	datos = player_data if player_data != null else PlayerData.current
	if datos == null:
		datos = PlayerData.new_game()
		for e in ["pikachu", "charizard", "garchomp"]:
			datos.add_to_party(PartyPokemon.create(e, 30))
	filtro = filtro_elegir
	_crear_placas()
	cursor = 0
	marcado = -1
	_previas = RpgInput.read_held()
	if con_fundidos and fundido_mapa_sale + fundido_lista_entra > 0.0:
		# El mapa funde a negro, y la lista aparece desde negro.
		estado = Estado.ENTRANDO
		visible = false
		await _fundido(1.0, fundido_mapa_sale)
		visible = true
		_ir_a(Estado.ELEGIR)
		estado = Estado.ENTRANDO
		await _fundido(0.0, fundido_lista_entra)
		_previas = RpgInput.read_held()
		estado = Estado.ELEGIR
	else:
		_ir_a(Estado.ELEGIR)


## Cierra la lista. `boton`: &"volver" (B: SEQ_SE_CANCEL1 y el botón de volver pulsado), &"cerrar"
## (Start o ×: SEQ_SE_CLOSE1 y el botón de cerrar) o &"" (al elegir un Pokémon: sin botón ni sonido).
func close(boton: StringName = &"") -> void:
	if estado == Estado.CERRADA or estado == Estado.SALIENDO:
		return
	estado = Estado.SALIENDO
	%Menu.cerrar()
	# PokeList_UpdateSelect (POKELIST_INPUT_CANCEL / CLOSE): la placa deja de estar seleccionada.
	if cursor >= 0 and cursor < placas.size():
		placas[cursor].estado = PartyPlate.Estado.NORMAL
	if boton != &"":
		_sonar(sonido_cancelar if boton == &"volver" else sonido_cerrar)
		await _pulsar(%BotonVolver if boton == &"volver" else %BotonCerrar,
			boton_volver_pulsado if boton == &"volver" else boton_cerrar_pulsado)
	if con_fundidos and is_inside_tree():
		await _fundido(1.0, fundido_lista_sale)
	estado = Estado.CERRADA
	closed.emit()
	# El mapa se aclara (el fundido es de RpgMapTravel, en la raíz: sigue aunque la lista ya no esté).
	if con_fundidos:
		RpgMapTravel.fade(0.0, fundido_mapa_entra)


## El fundido a negro de toda la pantalla (RpgMapTravel, por encima de las capas de la interfaz).
func _fundido(alfa: float, segundos: float) -> void:
	if segundos <= 0.0:
		RpgMapTravel.set_black(alfa > 0.5)
		return
	await RpgMapTravel.fade(alfa, segundos).finished


## El botón pulsado: pulsado, normal, pulsado, normal (TOUCHBAR_ANM_*_PRESS).
func _pulsar(boton: TextureRect, pulsado: Texture2D) -> void:
	if not boton.visible or pulsado == null:
		return
	var normal := boton.texture
	for i in 4:
		boton.texture = pulsado if i % 2 == 0 else normal
		for _f in fotogramas_pulsado:
			await get_tree().physics_frame
	boton.texture = normal


## El Pokémon de la placa `i` (null si está vacía).
func pokemon(i: int) -> PartyPokemon:
	if not lista.is_empty():
		return lista[i] if i >= 0 and i < lista.size() else null
	return datos.party[i] if datos != null and i >= 0 and i < datos.party.size() else null


func _crear_placas() -> void:
	for p in placas:
		p.queue_free()
	placas.clear()
	for i in posiciones.size():
		var p: PartyPlate = plate_scene.instantiate()
		p.lider = i == 0
		p.position = posiciones[i]
		p.indice = i
		p.pokemon = pokemon(i)
		p.pulsada.connect(_on_placa_pulsada)
		%Placas.add_child(p)
		placas.append(p)


func _ir_a(nuevo: Estado) -> void:
	estado = nuevo
	var en_menu := nuevo == Estado.MENU or nuevo == Estado.MENU_OBJETO
	# Con el menú abierto, todo lo demás a media luz y el brillo quieto (PokeList_OpenMenu).
	%Oscurecer.visible = en_menu
	_brillo_quieto = en_menu
	%BotonVolver.visible = not en_menu and nuevo != Estado.CAMBIANDO and puede_cancelar
	%BotonCerrar.visible = %BotonVolver.visible and modo == Modo.CAMPO
	if not en_menu:
		%Menu.cerrar()
	match nuevo:
		Estado.ELEGIR:
			_mensaje(texto_elegir)
		Estado.ELEGIR_CAMBIO:
			_mensaje(texto_cambiar)
	_pintar()


## Los estados de las placas (PokeListPlate_SetSelected / SetPalette).
func _pintar() -> void:
	for i in placas.size():
		var e := PartyPlate.Estado.NORMAL
		match estado:
			Estado.ELEGIR_CAMBIO:
				if i == cursor:
					e = PartyPlate.Estado.MARCADO_SELECCIONADO
				elif i == marcado:
					e = PartyPlate.Estado.MARCADO
			Estado.CAMBIANDO:
				if i == cursor or i == marcado:
					e = PartyPlate.Estado.MARCADO
			_:
				if i == cursor:
					e = PartyPlate.Estado.SELECCIONADO
		placas[i].estado = e


func _mensaje(texto: String, p: PartyPokemon = null, objeto := "") -> void:
	var t := texto
	if p != null:
		t = t.replace("{nombre}", p.display_name())
	t = t.replace("{objeto}", objeto)
	%Mensaje.text = t


func _physics_process(_d: float) -> void:
	if estado == Estado.CERRADA:
		return
	# El brillo del borde de la placa seleccionada (PokeList_Update): (seno + 1) / 2; quieto con el
	# menú abierto (en su punto más brillante: 0xc000).
	if _brillo_quieto:
		_angulo = fotogramas_brillo * 3 / 4
	else:
		_angulo = (_angulo + 1) % fotogramas_brillo
	var proporcion := (sin(TAU * _angulo / fotogramas_brillo) + 1.0) / 2.0
	for p in placas:
		p.brillo(proporcion)
	if estado == Estado.CAMBIANDO:
		_avanzar_cambio()
		return
	if estado == Estado.ENTRANDO or estado == Estado.SALIENDO:
		return
	var held := RpgInput.read_held()
	var nuevas := held & ~_previas
	_previas = held
	# La cruceta mantenida se repite.
	var dirs := held & (RpgInput.UP | RpgInput.DOWN | RpgInput.LEFT | RpgInput.RIGHT)
	if dirs != 0:
		_mantenida += 1
		if _mantenida > repeticion_inicio and (_mantenida - repeticion_inicio) % repeticion == 0:
			nuevas |= dirs
	else:
		_mantenida = 0
	if nuevas != 0:
		teclas(nuevas)


## Las teclas nuevas de este fotograma (máscaras de RpgInput).
func teclas(nuevas: int) -> void:
	match estado:
		Estado.MENU, Estado.MENU_OBJETO:
			%Menu.teclas(nuevas)
		Estado.ELEGIR, Estado.ELEGIR_CAMBIO:
			var dir := 0
			if nuevas & RpgInput.UP:
				dir = -2
			elif nuevas & RpgInput.DOWN:
				dir = 2
			elif nuevas & RpgInput.LEFT:
				dir = -1
			elif nuevas & RpgInput.RIGHT:
				dir = 1
			if dir != 0:
				_mover(dir)
			elif nuevas & RpgInput.A:
				_confirmar()
			elif nuevas & RpgInput.B:
				_cancelar()
			elif nuevas & RpgInput.START and estado == Estado.ELEGIR and puede_cancelar:
				close(&"cerrar")


## PokeList_ReadCursorKeys: suma y da la vuelta, saltándose los huecos vacíos.
func _mover(dir: int) -> void:
	var n := placas.size()
	var pos := cursor
	for _i in n:
		pos += dir
		if pos >= n:
			pos -= n
		elif pos < 0:
			pos += n
		if pokemon(pos) != null:
			break
	if pos != cursor and pokemon(pos) != null:
		cursor = pos
		_sonar(sonido_cursor)
		_pintar()


func _confirmar() -> void:
	var p := pokemon(cursor)
	if p == null:
		return
	if estado == Estado.ELEGIR_CAMBIO:
		if cursor == marcado:
			_cancelar()
		else:
			_empezar_cambio()
		return
	if modo == Modo.ELEGIR:
		if filtro.is_valid() and not bool(filtro.call(p, cursor)):
			_sonar(sonido_error)
			_mensaje(texto_no_puede, p)
			return
		_sonar(sonido_elegir)
		pokemon_elegido.emit(cursor)
		close()
		return
	_sonar(sonido_elegir)
	_abrir_menu()


func _cancelar() -> void:
	if estado == Estado.ELEGIR_CAMBIO:
		_sonar(sonido_cancelar)
		marcado = -1
		_ir_a(Estado.ELEGIR)
	elif not puede_cancelar:
		_sonar(sonido_error)
	else:
		close(&"volver")


func _abrir_menu() -> void:
	var p := pokemon(cursor)
	if modo == Modo.COMBATE:
		# b_plist_main.c: la página del Pokémon elegido (CAMBIAR, DATOS, volver).
		_entradas_menu = [{"texto": menu_entrar, "id": &"entrar"}, {"texto": menu_datos, "id": &"datos"}]
	else:
		_entradas_menu = [{"texto": menu_datos, "id": &"datos"}, {"texto": menu_cambiar, "id": &"cambiar"}]
		if not p.is_egg():
			_entradas_menu.append({"texto": menu_objeto, "id": &"objeto"})
	var propias: Array = []
	menu_pedido.emit(cursor, propias)
	_entradas_menu.append_array(propias)
	_entradas_menu.append({"texto": menu_salir, "id": &"salir"})
	_ir_a(Estado.MENU)
	_mensaje(texto_que_hacer, p)
	%Menu.abrir(_entradas_menu)


func _on_menu_elegido(id: StringName) -> void:
	var p := pokemon(cursor)
	if estado == Estado.MENU_OBJETO:
		match id:
			&"dar":
				_dar_objeto()
			&"quitar":
				_quitar_objeto()
			_:
				_ir_a(Estado.ELEGIR)
		return
	match id:
		&"entrar":
			# BPlistMain_GetSwitchError: si no puede salir, su mensaje y se queda en la lista.
			var error: String = String(validar.call(p, cursor)) if validar.is_valid() else ""
			if error != "":
				_sonar(sonido_error)
				_ir_a(Estado.ELEGIR)
				_mensaje(error, p)
				return
			_ir_a(Estado.ELEGIR)
			pokemon_elegido.emit(cursor)
			close()
		&"datos":
			_ir_a(Estado.ELEGIR)
			datos_pedidos.emit(cursor)
			if abrir_ficha:
				_abrir_ficha()
		&"cambiar":
			marcado = cursor
			_ir_a(Estado.ELEGIR_CAMBIO)
		&"objeto":
			estado = Estado.MENU_OBJETO
			_mensaje(texto_objeto, p)
			%Menu.abrir([{"texto": menu_dar, "id": &"dar"}, {"texto": menu_quitar, "id": &"quitar"},
				{"texto": menu_salir, "id": &"salir"}])
		&"salir":
			_ir_a(Estado.ELEGIR)
		_:
			for e in _entradas_menu:
				if StringName(e.get("id", "")) == id:
					_ir_a(Estado.ELEGIR)
					var accion: Callable = e.get("accion", Callable())
					if accion.is_valid():
						accion.call(cursor)
					return


## Abre la ficha del Pokémon del cursor sobre la lista (con los de la lista, para pasar de uno a otro);
## al cerrarla vuelve a la lista en el último que se vio.
func _abrir_ficha() -> void:
	var todos: Array = []
	var i := 0
	while pokemon(i) != null:
		todos.append(pokemon(i))
		i += 1
	if todos.is_empty():
		return
	set_physics_process(false)
	ficha = SummaryScreen.open_overlay(self, todos, cursor, opciones_ficha)
	ficha.closed.connect(func() -> void:
		cursor = ficha.indice if ficha != null else cursor
		ficha = null
		# Lo que se mantiene al cerrar la ficha (la B) no cuenta como pulsado de nuevo en la lista.
		_previas = RpgInput.read_held()
		set_physics_process(true)
		_pintar())


func _on_menu_cancelado() -> void:
	_ir_a(Estado.ELEGIR)


func _dar_objeto() -> void:
	var p := pokemon(cursor)
	var i := cursor
	%Menu.cerrar()
	var bolsa := BagScreen.open_overlay(self, BagScreen.Mode.GIVE, datos)
	var elegido := [false]
	bolsa.item_chosen.connect(func(it: GameItem) -> void:
		elegido[0] = true
		var anterior := p.item
		if datos.bag.remove(it.id):
			if anterior != &"":
				datos.bag.add(anterior)
			p.item = it.id
			placas[i].mostrar(p, i)
			objeto_dado.emit(i, it.id, anterior)
		_ir_a(Estado.ELEGIR)
		_mensaje(texto_dado, p, it.name if it.name != "" else String(it.id)))
	bolsa.closed.connect(func() -> void:
		if not elegido[0]:
			_ir_a(Estado.ELEGIR))


func _quitar_objeto() -> void:
	var p := pokemon(cursor)
	_ir_a(Estado.ELEGIR)
	if p.item == &"":
		_mensaje(texto_no_lleva, p)
		return
	var item := p.item
	if datos.bag.add(item):
		p.item = &""
		placas[cursor].mostrar(p, cursor)
		objeto_quitado.emit(cursor, item)
		var gi := GameItem.get_item(item)
		_mensaje(texto_quitado, p, gi.name if gi != null and gi.name != "" else String(item))


# --- Cambio de posición (PokeList_StartSwap / UpdateSwap / EndSwap) ------------------------------

func _empezar_cambio() -> void:
	_ir_a(Estado.CAMBIANDO)
	_paso = 0
	_saliendo = true
	_sonar(sonido_cambio_sale)


func _avanzar_cambio() -> void:
	var a := placas[cursor]
	var b := placas[marcado]
	if _saliendo:
		_paso += 1
		a.paso_cambio = _paso
		b.paso_cambio = _paso
		if _paso >= pasos_cambio:
			var tmp: PartyPokemon = datos.party[cursor]
			datos.party[cursor] = datos.party[marcado]
			datos.party[marcado] = tmp
			a.mostrar(pokemon(cursor), cursor)
			b.mostrar(pokemon(marcado), marcado)
			_saliendo = false
			_sonar(sonido_cambio_entra)
	else:
		_paso -= 1
		a.paso_cambio = _paso
		b.paso_cambio = _paso
		if _paso <= 0:
			var otro := marcado
			marcado = -1
			_ir_a(Estado.ELEGIR)
			cambiados.emit(cursor, otro)


# --- Ratón ----------------------------------------------------------------------------------------

func _on_placa_pulsada(placa: PartyPlate) -> void:
	if estado != Estado.ELEGIR and estado != Estado.ELEGIR_CAMBIO:
		return
	if pokemon(placa.indice) == null:
		return
	cursor = placa.indice
	_pintar()
	_confirmar()


func _on_boton(e: InputEvent, tecla: int) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		teclas(tecla)


func _sonar(s: AudioStream) -> void:
	if s != null:
		%Sonido.stream = s
		%Sonido.play()
