class_name SummaryScreen
extends Control
## La ficha del Pokémon (Summary), con los gráficos de la de B2W2 (overlay 207, p_status) adaptados a
## una pantalla de 640 × 360 con cuatro páginas: Información, Estadísticas, Movimientos y Origen.
## Escena: scenes/ui/summary/summary_screen.tscn. A la izquierda, la columna del equipo
## (SummaryPartyColumn: los iconos de los seis, el que se ve resaltado; un clic en otro lo enseña);
## arriba, el paginador (SummaryPageDots: un cuadrito por página, el de la actual relleno). Cada
## componente (columna del equipo, paginador, cabecera, paneles, barras, hexágono, marcas, casillas de
## movimientos, ayudas...) es su propia escena en scenes/ui/summary/, y cada página también
## (summary_page_*.tscn).
##
## Dos estados:
##   - vista general: L / R cambian de página, arriba / abajo de Pokémon (saltándose los Huevos), B
##     cierra; A entra en la página si tiene algo con lo que interactuar (las marcas, los movimientos,
##     los apartados del origen); X, Y y Select son de cada página (SummaryPage.entrada_general).
##   - dentro de la página: los botones son de la página (SummaryPage.entrada); B vuelve a la vista
##     general.
##
## Personalizar:
##   - `paginas`: las escenas de las páginas (quitar, cambiar el orden, añadir una propia que extienda
##     SummaryPage).
##   - `perfil` (SummaryProfile): qué mecánicas se ven (teratipo, nivel Dinamax, factor Gigamax).
##   - `acciones[id] = func(pagina, id, datos) -> bool`: cambia lo que hace una acción de una página
##     (devolviendo true no se hace lo de por defecto). Todas pasan también por la señal `accion`.
##   - `proveedor_datos = func(pokemon, clave) -> Variant`: datos que el Pokémon no tiene (o para
##     cambiarlos): &"caracteristica", &"descripcion_movimiento", &"sprite_entrenador". null = lo de
##     por defecto.
##
## Uso:
##   var ficha := SummaryScreen.open_overlay(self, PlayerData.current.party, 0)
##   ficha.closed.connect(...)
##
## Elegir el movimiento que se olvida (PSTATUS_MODE_FORGET_MOVE de B2W2, al aprender uno con cuatro):
##   var ficha := SummaryScreen.open_overlay(self, [pokemon], 0, {"olvidar": "surf"})
##   var indice: int = await ficha.olvido_elegido   # el que se olvida, o -1 (ninguno)
## Solo se ve la página de movimientos, con el nuevo en una quinta casilla (SummaryPageMoves); no se
## cambia de página ni de Pokémon. {"olvidar_mo": true} deja olvidar los de MO (PSTATUS_MODE_FORGET_HM).

signal closed
signal pagina_cambiada(indice: int)
signal pokemon_cambiado(indice: int)
## Al entrar en una página (A) y al volver a la vista general.
signal interaccion_cambiada(dentro: bool)
signal accion(pagina: SummaryPage, id: StringName, datos: Variant)
## Modo olvidar: el movimiento elegido para olvidar (o -1); se emite antes de cerrarse.
signal olvido_elegido(indice: int)

const ESCENA := "res://scenes/ui/summary/summary_screen.tscn"

@export var paginas: Array[PackedScene] = []
@export var perfil: SummaryProfile
@export_group("Fondo")
## El fondo detrás de la ficha: un color liso (nodo %Fondo, un ColorRect que tapa toda la pantalla).
## Para poner una imagen u otra cosa, se cambia o se añade en la escena encima de %Fondo.
@export var color_fondo := Color("1b2a3a"):
	set(v):
		color_fondo = v
		var f := get_node_or_null("%Fondo") as ColorRect
		if f != null:
			f.color = v
@export_group("Barra de botones")
## Botones que no se enseñan en la barra de abajo (siguen funcionando): L / R (páginas) y Select.
@export var botones_ocultos: PackedStringArray = ["L", "R", "SELECT"]
@export_group("Fundidos")
@export var con_fundidos := true
@export var fundido_entra := 6.0 / 30.0
@export var fundido_sale := 6.0 / 30.0
@export_group("Sonidos")
@export var sonidos := {
	&"cursor": preload("res://audio/sfx/ui/select.ogg"),
	&"pagina": preload("res://audio/sfx/ui/select.ogg"),
	&"pestana": preload("res://audio/sfx/ui/select.ogg"),
	&"marcar": preload("res://audio/sfx/ui/decide.ogg"),
	&"cambio": preload("res://audio/sfx/ui/cambio_entra.ogg"),
	&"cerrar": preload("res://audio/sfx/ui/cancel.ogg"),
	&"error": preload("res://audio/sfx/ui/beep.ogg"),
}

## Los Pokémon que se pueden ver (el equipo o una caja) y el que se ve.
var lista: Array = []
var indice := 0
var pagina := 0
## Callbacks (ver arriba).
var acciones: Dictionary = {}
var proveedor_datos: Callable = Callable()
var paginas_vivas: Array[SummaryPage] = []
## Dentro de la página (no en la vista general).
var interactuando := false
## Modo olvidar: el movimiento que quiere aprender ("" = ficha normal) y lo elegido (-1 = ninguno).
var movimiento_nuevo := ""
var olvido := -1
@export_group("Textos")
@export var texto_pagina := "Página"
@export var texto_volver := "Volver"
@export var texto_salir := "Salir"
var _previas := 0
var _ocupada := true
var _audio: AudioStreamPlayer


static func open_overlay(host: Node, pokemon: Array, inicio := 0, opciones: Dictionary = {},
		scene_path: String = ESCENA) -> SummaryScreen:
	var capa := CanvasLayer.new()
	capa.layer = int(opciones.get("capa", 31))
	host.add_child(capa)
	var ficha: SummaryScreen = (load(scene_path) as PackedScene).instantiate()
	capa.add_child(ficha)
	ficha.closed.connect(capa.queue_free)
	ficha.acciones = opciones.get("acciones", {})
	ficha.proveedor_datos = opciones.get("proveedor_datos", Callable())
	if opciones.has("perfil"):
		ficha.perfil = opciones["perfil"]
	ficha.con_fundidos = bool(opciones.get("con_fundidos", ficha.con_fundidos))
	if String(opciones.get("olvidar", "")) != "":
		ficha.poner_modo_olvidar(String(opciones["olvidar"]), bool(opciones.get("olvidar_mo", false)))
	ficha.open(pokemon, inicio, int(opciones.get("pagina", 0)))
	return ficha


func _ready() -> void:
	RpgInput.ensure_actions()
	if perfil == null:
		perfil = SummaryProfile.new()
	var f := get_node_or_null("%Fondo") as ColorRect
	if f != null:
		f.color = color_fondo
	_audio = AudioStreamPlayer.new()
	_audio.bus = &"SFX"
	add_child(_audio)
	for escena in paginas:
		if escena == null:
			continue
		var pg := escena.instantiate() as SummaryPage
		if pg == null:
			continue
		pg.pantalla = self
		pg.visible = false
		%Contenido.add_child(pg)
		pg.accion.connect(func(id: StringName, datos: Variant) -> void: accion.emit(pg, id, datos))
		paginas_vivas.append(pg)
	%Paginador.paginas = maxi(paginas_vivas.size(), 1)
	var equipo := get_node_or_null("%Equipo")
	if equipo != null:   # la columna del equipo es opcional (la escena de Nova no la trae de momento)
		equipo.elegido.connect(ir_a_pokemon)


## Modo olvidar (antes de `open`): la ficha se abre en la página de movimientos con `mv` como quinta
## casilla, y ya dentro de ella.
func poner_modo_olvidar(mv: String, con_mo := false) -> void:
	movimiento_nuevo = mv
	for i in paginas_vivas.size():
		if paginas_vivas[i] is SummaryPageMoves:
			(paginas_vivas[i] as SummaryPageMoves).poner_modo_olvidar(mv, con_mo)


func modo_olvidar() -> bool:
	return not movimiento_nuevo.is_empty()


## Abre la ficha con los Pokémon de `pokemon` empezando por `inicio`, en la página `en_pagina`.
func open(pokemon: Array, inicio := 0, en_pagina := 0) -> void:
	lista = pokemon
	indice = clampi(inicio, 0, maxi(lista.size() - 1, 0))
	pagina = clampi(en_pagina, 0, maxi(paginas_vivas.size() - 1, 0))
	if modo_olvidar():
		for i in paginas_vivas.size():
			if paginas_vivas[i] is SummaryPageMoves:
				pagina = i
		%Paginador.visible = false
	# Lo que ya estaba pulsado al abrir (la A del menú) no cuenta como pulsado en la ficha.
	_previas = RpgInput.read_held()
	_poner_pagina()
	_poner_pokemon()
	if modo_olvidar():
		interactuando = true
		pagina_actual().empezar_interaccion()
		actualizar_botones()
	if con_fundidos:
		RpgMapTravel.set_black(true)
		await get_tree().process_frame
		await RpgMapTravel.fade(0.0, fundido_entra).finished
	_ocupada = false


func actual() -> PartyPokemon:
	return lista[indice] if indice >= 0 and indice < lista.size() else null


func pagina_actual() -> SummaryPage:
	return paginas_vivas[pagina] if pagina < paginas_vivas.size() else null


func cerrar() -> void:
	if _ocupada:
		return
	_ocupada = true
	sonido(&"cerrar")
	if con_fundidos:
		await RpgMapTravel.fade(1.0, fundido_sale).finished
	closed.emit()
	queue_free()
	if con_fundidos:
		RpgMapTravel.fade(0.0, fundido_entra)


func _process(_delta: float) -> void:
	var held := RpgInput.read_held()
	var nuevas := held & ~_previas
	_previas = held
	if _ocupada or nuevas == 0:
		return
	var pg := pagina_actual()
	if pg == null:
		return
	if modo_olvidar():
		# Todo va a la página; cuando decide, se cierra con lo elegido.
		if not pg.entrada(nuevas):
			terminar_olvido(int(pg.get("olvido")) if pg.get("olvido") != null else -1)
		return
	if interactuando:
		# Dentro de la página: B (o que la página lo pida) vuelve a la vista general.
		if nuevas & RpgInput.B or not pg.entrada(nuevas):
			salir_de_pagina()
		return
	if nuevas & RpgInput.L:
		cambiar_pagina(pagina - 1)
	elif nuevas & RpgInput.R:
		cambiar_pagina(pagina + 1)
	elif nuevas & RpgInput.UP:
		cambiar_pokemon(-1)
	elif nuevas & RpgInput.DOWN:
		cambiar_pokemon(1)
	elif nuevas & RpgInput.A:
		entrar_en_pagina()
	elif pg.entrada_general(nuevas):
		pass
	elif nuevas & RpgInput.B:
		cerrar()


## A en la vista general: entra en la página si tiene algo con lo que interactuar.
func entrar_en_pagina() -> void:
	var pg := pagina_actual()
	if pg == null or not pg.puede_interactuar():
		return
	interactuando = true
	sonido(&"cursor")
	pg.empezar_interaccion()
	actualizar_botones()
	interaccion_cambiada.emit(true)


func salir_de_pagina() -> void:
	var pg := pagina_actual()
	interactuando = false
	if pg != null and pg.interactuando:
		pg.terminar_interaccion()
	actualizar_botones()
	interaccion_cambiada.emit(false)


func cambiar_pagina(n: int) -> void:
	if paginas_vivas.is_empty():
		return
	n = wrapi(n, 0, paginas_vivas.size())
	if n == pagina:
		return
	var pg := pagina_actual()
	if interactuando:
		salir_de_pagina()
	if pg != null:
		pg.al_salir()
	pagina = n
	sonido(&"pagina")
	_poner_pagina()
	pagina_actual().mostrar(actual())
	pagina_cambiada.emit(pagina)


## Enseña el Pokémon `n` de la lista (el clic en la columna del equipo). Los Huevos no se enseñan.
func ir_a_pokemon(n: int) -> void:
	if _ocupada or n == indice or n < 0 or n >= lista.size():
		return
	var p: PartyPokemon = lista[n]
	if p == null or p.is_egg():
		return
	if interactuando:
		salir_de_pagina()
	indice = n
	sonido(&"cursor")
	_poner_pokemon()
	pokemon_cambiado.emit(indice)


## El siguiente (paso 1) o el anterior (-1) Pokémon que no sea un Huevo.
func cambiar_pokemon(paso: int) -> void:
	if lista.size() < 2:
		return
	var n := indice
	for i in lista.size():
		n = wrapi(n + paso, 0, lista.size())
		var p: PartyPokemon = lista[n]
		if p != null and not p.is_egg():
			break
	if n == indice:
		return
	if interactuando:
		salir_de_pagina()
	indice = n
	sonido(&"cursor")
	_poner_pokemon()
	pokemon_cambiado.emit(indice)


## Modo olvidar: cierra la ficha con el movimiento elegido (-1 = ninguno).
func terminar_olvido(i: int) -> void:
	if _ocupada:
		return
	olvido = i
	olvido_elegido.emit(i)
	_ocupada = true
	if con_fundidos:
		await RpgMapTravel.fade(1.0, fundido_sale).finished
	closed.emit()
	queue_free()
	if con_fundidos:
		RpgMapTravel.fade(0.0, fundido_entra)


func _poner_pagina() -> void:
	for i in paginas_vivas.size():
		paginas_vivas[i].visible = i == pagina
	%Paginador.actual = pagina
	var pg := pagina_actual()
	if pg != null:
		pg.al_entrar()
	actualizar_botones()


func _poner_pokemon() -> void:
	var pg := pagina_actual()
	if pg != null:
		pg.mostrar(actual())
	var equipo := get_node_or_null("%Equipo")
	if equipo != null:
		equipo.mostrar(lista, indice)
	actualizar_botones()


## Las ayudas de los botones: en la vista general L / R, A (si se puede entrar en la página), los de la
## página y B; dentro de la página, los de la página y B.
func actualizar_botones() -> void:
	var pg := pagina_actual()
	if pg == null:
		return
	var pistas: Array = []
	if modo_olvidar():
		pistas.append_array(pg.botones_interaccion)
		pistas.append(["B", texto_volver])
	elif interactuando:
		pistas.append_array(pg.botones_interaccion)
		pistas.append(["B", texto_volver])
	else:
		pistas.append(["L", ""])
		pistas.append(["R", texto_pagina])
		if pg.puede_interactuar():
			pistas.append(["A", pg.texto_entrar])
		pistas.append_array(pg.botones)
		pistas.append(["B", texto_salir])
	%Botones.pistas = pistas.filter(func(b: Array) -> bool: return not botones_ocultos.has(String(b[0])))


## Lo que piden las páginas (SummaryPage.dato).
func dato(p: PartyPokemon, clave: StringName, defecto: Variant) -> Variant:
	if proveedor_datos.is_valid():
		var v: Variant = proveedor_datos.call(p, clave)
		if v != null:
			return v
	return defecto


## Lo que piden las páginas (SummaryPage.hacer): el callback de `acciones[id]`, si lo hay.
func llamar_accion(pg: SummaryPage, id: StringName, datos: Variant) -> bool:
	var c: Variant = acciones.get(id)
	if c is Callable and (c as Callable).is_valid():
		return bool((c as Callable).call(pg, id, datos))
	return false


func sonido(nombre: StringName) -> void:
	var s: AudioStream = sonidos.get(nombre)
	if s == null or _audio == null:
		return
	_audio.stream = s
	_audio.play()
