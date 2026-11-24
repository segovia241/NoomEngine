class_name Campo3DBW2
extends Node
## El juego encima de un mapa 3D de B2W2 (Mapa3DBW2 lo crea al empezar): los personajes del mapa
## (Personaje3DBW2, bajo el nodo `Personajes` de la escena), hablar con ellos, Surf (Surf3DBW2), el
## menú de Start y volver al sitio guardado al Continuar. Reutiliza las piezas del overworld 2D de
## Nova, que no dependen de RpgMap: la caja de mensajes (RpgMessageBox), la de Sí/No de los scripts
## (PksChoiceBox), el menú de Start (RpgStartMenu) y las pantallas (mochila, Pokédex, PC, guardar,
## opciones, DEBUG).
##
## Botones (RpgInput): A habla con quien tiene delante o, mirando al agua, pregunta si usar Surf;
## Start abre el menú. Mientras hay un mensaje, el menú o una pantalla, el jugador y los NPC se paran.
## Guardar apunta el mapa 3D, la casilla, la dirección y si se surfea (PlayerData.location_*), y
## Continuar vuelve ahí (GameState.resume_location).

## Un fotograma del campo, ya leídos los botones y movidas las cajas (lo esperan las corrutinas).
signal fotograma

const MENU_POKEDEX := "POKéDEX"
const MENU_POKEMON := "POKéMON"
const MENU_BAG := "MOCHILA"
const MENU_PC := "PC"
const MENU_SAVE := "GUARDAR"
const MENU_OPTIONS := "OPCIONES"
const MENU_DEBUG := "DEBUG"
const MENU_EXIT := "SALIR"
const MENU := [MENU_POKEDEX, MENU_POKEMON, MENU_BAG, MENU_PC, MENU_SAVE, MENU_OPTIONS, MENU_DEBUG, MENU_EXIT]
## Flag de la partida (PlayerData.flags) con el que se guarda que el jugador surfeaba.
const FLAG_SURF := "mapa3d_surfeando"
const TEXTO_SURF := "El agua es de un azul intenso.\n¿Quieres usar Surf?"
const TEXTO_USA_SURF := "¡%s ha usado Surf!"
## Al hablar con un Pokémon seguidor (como RpgFollowers.pokemon_message en el 2D).
const TEXTO_SEGUIDOR := "%s parece contento de ir contigo."
## Música de los combates contra entrenadores (la de map_test).
const MUSICA_ENTRENADOR := "res://data/music/battle_trainer.tres"

var mapa: Mapa3DBW2
var jugador: Jugador3DBW2
var personajes: Array[Personaje3DBW2] = []
var surf: Surf3DBW2
## Los warps del mapa: entrar y salir de interiores, accesos y rutas (Warps3DBW2).
var warps: Warps3DBW2
## Pokémon del equipo que siguen al jugador, en orden (Seguidor3DBW2; cuántos: GameFlags «followers»).
var seguidores: Array[Seguidor3DBW2] = []
## Ya se ha pedido un combate: el campo no se suelta hasta cambiar de escena.
var en_combate := false
## El suelo: hierba que se sacude, su sonido y los encuentros salvajes (Suelo3DBW2).
var suelo: Suelo3DBW2
## Los scripts .pks del mapa (ScriptMapa3DBW2): los de los NPC, carteles y casillas disparadoras.
var scripts: ScriptMapa3DBW2
## Las casillas que corren un script al pisarlas (Disparador3DBW2, hijos de «Disparadores»).
var disparadores: Array[Disparador3DBW2] = []
var caja: RpgMessageBox
var menu: RpgStartMenu
## Botones pulsados en este fotograma y mantenidos (máscaras de RpgInput).
var nuevas := 0
var mantenidas := 0
## Hablando, preguntando, saltando al agua, con el menú o una pantalla abierta.
var ocupado := false
## Lo que se ha hecho, en orden (lo usan las pruebas): «hablar <nodo>», «surf», «bajar», «menú»...
var registro: PackedStringArray = []
var _previas := 0
var _pantalla: Node
var _eleccion: PksChoiceBox


## Lo crea Mapa3DBW2 al final de su _ready (con el terreno, la cámara y el jugador ya puestos).
func iniciar(m: Mapa3DBW2) -> void:
	mapa = m
	jugador = m.jugador
	name = "Campo"
	# Después de la cámara del mapa (Mapa3DBW2._process), para colocar los sprites con ella.
	process_priority = 1
	surf = Surf3DBW2.new()
	surf.name = "Surf"
	surf.mapa = m
	add_child(surf)
	caja = RpgMessageBox.new()
	add_child(caja)
	menu = RpgStartMenu.new()
	add_child(menu)
	menu.selected.connect(_on_menu_elegido)
	menu.closed.connect(_on_menu_cerrado, CONNECT_DEFERRED)
	# find_child: en la resolución DS el mundo pasa a un SubViewport.
	var nodo := m.find_child("Personajes", true, false)
	if nodo != null:
		for p in nodo.get_children():
			if p is Personaje3DBW2:
				personajes.append(p)
				p.iniciar(m)
	var nd := m.find_child("Disparadores", true, false)
	if nd != null:
		for d in nd.get_children():
			if d is Disparador3DBW2:
				disparadores.append(d)
	scripts = ScriptMapa3DBW2.new()
	add_child(scripts)
	scripts.iniciar(self)
	jugador.paso_terminado.connect(_al_pisar)
	suelo = Suelo3DBW2.new()
	add_child(suelo)
	suelo.iniciar(m)
	suelo.seguir(jugador, true)
	for p in personajes:
		suelo.seguir(p, false)
	suelo.encuentro.connect(combate_salvaje)
	_volver_al_sitio_guardado()
	jugador.paso_empezado.connect(func(desde: Vector2i, _hacia: Vector2i, _dir: int) -> void: _mover_seguidor(0, desde))
	jugador.colocado.connect(func(_c: Vector2i) -> void: colocar_seguidores())
	refrescar_seguidores()
	warps = Warps3DBW2.new()
	add_child(warps)
	warps.iniciar(self)
	# Llegando por un warp, la entrada (Warps3DBW2) descubre la pantalla; si no, el fundido de llegada.
	if warps.llegar():
		NovaScript.returning_from_battle = false
	else:
		_aclarar_al_llegar()


## Al volver del combate (o al cargar partida) la pantalla llega en negro: el combate funde a negro
## y deja el fundido de llegada en RpgMapTravel.next_arrival_fade (8 fotogramas de B2W2), como hace
## RpgMap._fade_in_after_load en el mapa 2D. Sin esto, la pantalla se queda negra.
func _aclarar_al_llegar() -> void:
	NovaScript.returning_from_battle = false
	var t := RpgMapTravel.next_arrival_fade
	RpgMapTravel.next_arrival_fade = -1.0
	if not RpgMapTravel.is_black():
		return
	# Dos fotogramas para que el mapa ya esté dibujado al aclarar.
	await get_tree().process_frame
	await get_tree().process_frame
	RpgMapTravel.fade(0.0, t if t >= 0.0 else RpgMapTravel.ARRIVAL_FADE)


## Combate salvaje (como map_test._start_wild_battle): apunta el sitio para volver aquí (GameState),
## la música de combate salvaje de B2W2 desde el encuentro y la transición de B2W2 de esa zona.
func combate_salvaje(info: Dictionary) -> void:
	if ocupado:
		return
	_lanzar_salvaje(info)


func _lanzar_salvaje(info: Dictionary) -> void:
	registro.append("combate %s" % info.get("kind", ""))
	_apuntar_vuelta()
	GameState.battle_stage_id = String(info.get("stage", ""))
	const MUSICA := "res://data/music/battle_wild.tres"
	if ResourceLoader.exists(MUSICA):
		RpgMusic.play(load(MUSICA), get_tree(), 0.0)
	var combate := (load("res://scenes/battle/battle_scene.tscn") as PackedScene).instantiate()
	combate.encounter = combate.Encounter.WILD
	var sets := PackedStringArray()
	var salvajes: Array[PartyPokemon] = []
	for p in info.get("pokemon", []):
		var pk := PartyPokemon.create(String(p["species"]), int(p["level"]))
		if pk != null:
			salvajes.append(pk)
			sets.append(pk.to_showdown_set())
	combate.wild_team = "\n\n".join(sets)
	combate.wild_party = salvajes
	if info.get("double", false):
		combate.battle_format = "gen9randomdoublesbattle"
	combate.use_encounter_music()
	combate.begin_loading()
	var fx := EncounterEffects.load_default().for_zone(String(info.get("zone", "grass")))
	EncounterTransition.play_into_scene(mapa, fx, combate)


## Antes de un combate: parar el campo y apuntar este mapa, la casilla y la dirección para volver
## aquí al acabar (GameState.back_scene; si no, el combate vuelve al mapa 2D de reserva).
func _apuntar_vuelta() -> void:
	_parar()
	en_combate = true
	GameState.return_scene = mapa.scene_file_path
	GameState.return_coords = jugador.casilla
	GameState.return_facing = jugador.direccion
	apuntar_sitio()


## Un combate pedido desde fuera del mapa (DEBUG > Combate; como RpgMap.request_battle en el 2D):
## info {kind: "wild"/"trainer", ...} de DebugMenu.battle_info. Vuelve aquí al acabar.
func pedir_combate(info: Dictionary) -> bool:
	match String(info.get("kind", "")):
		"wild":
			_lanzar_salvaje({"kind": "wild", "pokemon": info.get("pokemon", []), "zone": "grass",
				"double": bool(info.get("double", false)), "stage": String(info.get("stage", ""))})
			return true
		"trainer":
			_combate_entrenador(info)
			return true
	return false


## Combate contra un entrenador (como map_test._start_trainer_battle): su música, la transición de
## entrenador y el combate con su equipo.
func _combate_entrenador(info: Dictionary) -> void:
	registro.append("combate trainer")
	_apuntar_vuelta()
	var musica: RpgMusicTrack = info.get("battle_music")
	if musica == null and ResourceLoader.exists(MUSICA_ENTRENADOR):
		musica = load(MUSICA_ENTRENADOR)
	if musica != null:
		RpgMusic.play(musica, get_tree(), 0.0)
	var combate := (load("res://scenes/battle/battle_scene.tscn") as PackedScene).instantiate()
	combate.encounter = combate.Encounter.TRAINER
	combate.trainer_name = String(info.get("name", ""))
	combate.trainer_team = String(info.get("team", ""))
	combate.prize_money = int(info.get("prize", 0))
	combate.trainer_lose_text = String(info.get("lose_text", ""))
	combate.trainer_sprite = String(info.get("sprite", ""))
	if info.get("win_music") != null:
		combate.win_trainer_music = info["win_music"]
	if not String(info.get("format", "")).is_empty():
		combate.battle_format = String(info["format"])
	combate.use_encounter_music()
	combate.begin_loading()
	var fx := EncounterEffects.load_default().for_zone(zona_entrenador())
	EncounterTransition.play_into_scene(mapa, fx, combate)


## La transición del combate de entrenador (como EncounterEffects.zone_for): en el agua si se surfea;
## si no, la del entorno del mapa (Mapa3DBW2.entorno: «trainer_indoor» en cueva o interior).
func zona_entrenador() -> String:
	if jugador != null and jugador.surfeando:
		return "trainer_water"
	return "trainer_indoor" if mapa.entorno in ["cave", "indoor"] else "trainer"


## Continuar (o volver de otra escena): GameState.resume_location apunta este mapa, la casilla y la
## dirección; el flag FLAG_SURF, si se guardó surfeando.
func _volver_al_sitio_guardado() -> void:
	if GameState.return_scene.is_empty() or GameState.return_scene != mapa.scene_file_path:
		return
	jugador.colocar(GameState.return_coords, GameState.return_facing)
	GameState.return_scene = ""
	var pd := PlayerData.current
	if pd != null and bool(pd.flags.get(FLAG_SURF, false)) and Surf3DBW2.es_agua(mapa, jugador.casilla):
		surf.ponerse_a_surfear()


# --- Ocupación de casillas -------------------------------------------------------

## ¿Hay alguien (el jugador o un NPC) en la casilla `c` (o saliendo de ella)?
func ocupada(c: Vector2i) -> bool:
	if jugador != null and (c == jugador.casilla or (jugador.moviendo and c == Mapa3DBW2.casilla_de(jugador._desde))):
		return true
	return personaje_en(c) != null


func personaje_en(c: Vector2i) -> Personaje3DBW2:
	for p in personajes:
		if is_instance_valid(p) and p.ocupa(c):
			return p
	return null


## La regla del campo para Mapa3DBW2.puede_pasar (quien se mueve es quien está en `desde`): el
## jugador, por el agua solo surfeando y por tierra solo a pie; los NPC, nunca al agua; nadie a una
## casilla ocupada.
func permite_paso(desde: Vector2i, hacia: Vector2i) -> bool:
	if jugador != null and desde == jugador.casilla:
		if not Surf3DBW2.permite_paso(mapa, jugador.surfeando, hacia):
			return false
	elif Surf3DBW2.es_agua(mapa, hacia):
		return false
	elif seguidor_en(hacia) != null:
		# Los NPC no pisan a los seguidores; el jugador sí les pasa por encima (como en el 2D).
		return false
	return not ocupada(hacia)


# --- Cada fotograma --------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if mapa == null or jugador == null:
		return
	var held := RpgInput.read_held()
	nuevas = held & ~_previas
	mantenidas = held
	_previas = held
	var libre := not ocupado
	if caja.is_open():
		caja.update(nuevas)
	scripts.paso()
	if menu.is_open():
		menu.update(nuevas)
	if libre and not jugador.moviendo and not jugador.bloqueado:
		_entrada_del_jugador()
	fotograma.emit()


## A (hablar o Surf), Start (menú) y bajar del agua al empujar hacia tierra.
func _entrada_del_jugador() -> void:
	if nuevas & RpgInput.A:
		var frente := jugador.casilla + Jugador3DBW2._vector(jugador.direccion)
		var p := personaje_en(frente)
		if p != null:
			hablar(p)
			return
		var s := seguidor_en(frente)
		if s != null:
			hablar_seguidor(s)
			return
		var destino := surf.destino_entrada(jugador.direccion)
		if destino.x >= 0 or destino.y >= 0:
			_preguntar_surf(destino)
			return
	if nuevas & RpgInput.START:
		abrir_menu()
		return
	if jugador.surfeando and jugador._giro == 0:
		var dir := RpgInput.dpad_to_direction(mantenidas)
		if dir != RpgConst.DIR_NONE and dir == jugador.direccion:
			var tierra := surf.destino_salida(dir)
			if tierra.x >= 0 or tierra.y >= 0:
				_bajar_del_agua(tierra)


## Los sprites de los NPC y el Pokémon de Surf, con la cámara ya colocada y a la escala del jugador.
func _process(_delta: float) -> void:
	if mapa == null or mapa.camara == null:
		return
	var alto := mapa.alto_en_pixeles()
	for p in personajes:
		if is_instance_valid(p):
			p.ajustar_a_pantalla(mapa.camara, alto, jugador.escala_pantalla)
	surf.ajustar_a_pantalla(mapa.camara, alto, jugador.escala_pantalla)
	for sg in seguidores:
		if is_instance_valid(sg):
			# Mientras se hace Surf, ocultos (salen al volver a tierra, _mover_seguidor).
			if jugador.surfeando:
				sg.visible = false
			sg.ajustar_a_pantalla(mapa.camara, alto, jugador.escala_pantalla)


# --- Pokémon seguidores ---------------------------------------------------------------

## El seguidor en la casilla `c` (o null).
func seguidor_en(c: Vector2i) -> Seguidor3DBW2:
	for sg in seguidores:
		if is_instance_valid(sg) and sg.visible and sg.casilla == c:
			return sg
	return null


## Rehace la fila con los primeros Pokémon del equipo que pueden salir (RpgFollowers.eligible: con
## PS, sin huevos), hasta GameFlags «followers». Los que siguen igual se quedan donde están. Se
## llama al entrar en el mapa y al soltar el campo (tras la mochila, el DEBUG, un combate...).
func refrescar_seguidores() -> void:
	var pd := PlayerData.current
	var quiero: Array[PartyPokemon] = []
	if pd != null and mapa.pokemon_seguidores:
		quiero = RpgFollowers.eligible(pd.party, GameFlags.value("followers"))
	var hojas: Array[Texture2D] = []
	for pk in quiero:
		var g := OverworldSprites.for_pokemon(pk)
		hojas.append(g.texture if g != null else null)
	var igual := quiero.size() == seguidores.size()
	for i in mini(quiero.size(), seguidores.size()):
		igual = igual and is_instance_valid(seguidores[i]) and seguidores[i].pokemon == quiero[i] and seguidores[i].hoja == hojas[i]
	if igual:
		return
	for sg in seguidores:
		if is_instance_valid(sg):
			sg.queue_free()
	seguidores.clear()
	for i in quiero.size():
		if hojas[i] == null:
			continue
		var sg := Seguidor3DBW2.new()
		sg.name = "Seguidor%d" % seguidores.size()
		sg.pokemon = quiero[i]
		sg.hoja = hojas[i]
		sg.mapa = mapa
		jugador.get_parent().add_child(sg)
		var n := seguidores.size()
		sg.paso_empezado.connect(func(desde: Vector2i, _hacia: Vector2i, _dir: int) -> void: _mover_seguidor(n + 1, desde))
		suelo.seguir(sg, false)
		seguidores.append(sg)
	colocar_seguidores()


## Pone la fila detrás del jugador (al entrar, al volver de un combate, al teletransportarse): cada
## uno detrás del anterior si se puede pasar; si no, a un lado; si no, en la casilla del anterior.
func colocar_seguidores() -> void:
	var lider := jugador.casilla
	var dir := jugador.direccion
	var vistas := {lider: true}
	for sg in seguidores:
		if not is_instance_valid(sg):
			continue
		var sitio := lider
		var atras := Jugador3DBW2._vector(_opuesta(dir))
		for d in [atras, Vector2i(atras.y, atras.x), Vector2i(-atras.y, -atras.x)]:
			var c: Vector2i = lider + d
			if not vistas.has(c) and not mapa.bloquea(c) and not Surf3DBW2.es_agua(mapa, c) and not ocupada(c):
				sitio = c
				break
		sg.colocar(sitio, dir)
		sg.visible = not jugador.surfeando
		vistas[sitio] = true
		lider = sitio


## El seguidor `i` pisa la casilla `desde` que deja el de delante.
func _mover_seguidor(i: int, desde: Vector2i) -> void:
	if i >= seguidores.size() or not is_instance_valid(seguidores[i]):
		return
	var sg := seguidores[i]
	if jugador.surfeando:
		sg.visible = false
		return
	if not sg.visible:
		# Vuelve a salir al bajar del agua: en la primera casilla de tierra que deja el de delante.
		if Surf3DBW2.es_agua(mapa, desde):
			return
		sg.colocar(desde, jugador.direccion)
		sg.visible = true
		_mover_seguidor(i + 1, desde)
		return
	sg.seguir_a(desde, jugador.corriendo)


## Hablar con un Pokémon seguidor: se gira hacia el jugador y «X parece contento de ir contigo.».
func hablar_seguidor(sg: Seguidor3DBW2) -> void:
	_parar()
	registro.append("hablar seguidor")
	while sg.moviendo:
		await fotograma
	sg.mirar_a(_opuesta(jugador.direccion))
	await mensaje(TEXTO_SEGUIDOR % (sg.pokemon.display_name() if sg.pokemon != null else "…"), sg)
	_soltar()


## El .pks de un NPC o disparador: el suyo o el del mapa (scripts/maps3d/<zona>.pks).
func _ruta_script(ruta: String) -> String:
	if not ruta.is_empty():
		return ruta
	return "res://scripts/maps3d/%s.pks" % String(mapa.info.get("zona", ""))


## Al acabar un paso: la casilla disparadora de debajo corre su script.
func _al_pisar(c: Vector2i, _dir: int) -> void:
	if ocupado or scripts.ocupado() or (warps != null and warps.pasando):
		return
	for d in disparadores:
		if is_instance_valid(d) and d.cubre(c) and not d.etiqueta.is_empty():
			registro.append("disparador " + String(d.name))
			_parar()
			await scripts.correr(_ruta_script(d.script_pks), d.etiqueta)
			if ocupado and not en_combate:
				_soltar()
			return


# --- Parar y soltar ----------------------------------------------------------------

func _parar() -> void:
	ocupado = true
	jugador.bloqueado = true
	for p in personajes:
		if is_instance_valid(p):
			p.bloqueado = true


func _soltar() -> void:
	# Camino del combate (p. ej. el DEBUG se cierra en diferido después de pedirlo): sigue parado.
	if en_combate:
		return
	ocupado = false
	jugador.bloqueado = false
	for p in personajes:
		if is_instance_valid(p):
			p.bloqueado = false
	# El equipo puede haber cambiado (mochila, DEBUG, PC...).
	refrescar_seguidores()


# --- Mensajes ----------------------------------------------------------------------

## Muestra un mensaje y espera a que se cierre (A o B). Corrutina. `quien`: quién habla (la cola de
## la caja apunta a él); `estilo`: el de data/mensajes ("" = el diálogo de B2W2).
func mensaje(texto: String, quien: Variant = null, estilo := "") -> void:
	caja.show_message(texto, false, estilo, quien)
	while caja.is_open():
		await fotograma


## Pregunta Sí / No debajo del mensaje (MSGBOX_YESNO). Devuelve true si se elige Sí. Corrutina.
func preguntar(texto: String) -> bool:
	caja.show_message(texto, true)
	while caja.is_open() and not caja.is_printed():
		await fotograma
	_eleccion = PksChoiceBox.new(PackedStringArray(["SÍ", "NO"]), 0, true, 1)
	add_child(_eleccion)
	await fotograma
	while not _eleccion.update(nuevas):
		await fotograma
	var si := _eleccion.result == 0
	_eleccion.queue_free()
	_eleccion = null
	caja.close()
	return si


## Hablar con un NPC (el script estándar: lock, faceplayer, msgbox, release). Corrutina. Con script
## (.pks) corre su etiqueta.
func hablar(p: Personaje3DBW2) -> void:
	if not p.etiqueta.is_empty():
		registro.append("script " + String(p.name))
		_parar()
		await scripts.correr(_ruta_script(p.script_pks), p.etiqueta, p)
		if ocupado and not en_combate:
			_soltar()
		return
	_parar()
	registro.append("hablar " + String(p.name))
	# Si estaba dando un paso, lo acaba antes de girarse.
	while p.moviendo:
		await fotograma
	if not p.cartel:
		p.mirar_a(_opuesta(jugador.direccion))
	var texto := p.mensaje if not p.mensaje.is_empty() else "…"
	await mensaje(texto.replace("{nombre}", _nombre_jugador()), p, p.estilo_mensaje)
	_soltar()


static func _opuesta(dir: int) -> int:
	match dir:
		RpgConst.DIR_NORTH: return RpgConst.DIR_SOUTH
		RpgConst.DIR_SOUTH: return RpgConst.DIR_NORTH
		RpgConst.DIR_WEST: return RpgConst.DIR_EAST
		RpgConst.DIR_EAST: return RpgConst.DIR_WEST
	return dir


static func _nombre_jugador() -> String:
	return PlayerData.current.player_name if PlayerData.current != null else ""


# --- Surf ---------------------------------------------------------------------------

## Mirando al agua: «¿Quieres usar Surf?» si el equipo puede (si no, solo el aviso). Corrutina.
func _preguntar_surf(destino: Vector2i) -> void:
	_parar()
	var quien := Surf3DBW2.pokemon_con_surf()
	if quien.is_empty():
		registro.append("agua sin surf")
		await mensaje("El agua es de un azul intenso.")
		_soltar()
		return
	if not await preguntar(TEXTO_SURF):
		registro.append("surf no")
		_soltar()
		return
	await mensaje(TEXTO_USA_SURF % quien)
	registro.append("surf")
	await usar_mo("surf")
	await surf.entrar(destino)
	_soltar()


## Lo de antes de una MO, como B2W2 (global_10000: PlayerSetSpecialSequence 128 + movimiento 162,
## PlayHMCutInEffect, PlayerSetSpecialSequence 8): el jugador saca la Poké Ball (pose «mo»), sale el
## corte con el Pokémon que la sabe (CorteMOBW2) y vuelve a su hoja. Corrutina.
func usar_mo(movimiento: String) -> void:
	registro.append("pose mo")
	await jugador.reproducir_pose("mo")
	var pk := Surf3DBW2.pokemon_con_mo(movimiento)
	if pk != null:
		registro.append("corte mo " + pk.species)
		await CorteMOBW2.mostrar(mapa, pk).terminado
	jugador.terminar_pose()


func _bajar_del_agua(tierra: Vector2i) -> void:
	_parar()
	registro.append("bajar")
	await surf.salir(tierra)
	_soltar()


# --- Menú de Start -----------------------------------------------------------------

func abrir_menu() -> void:
	_parar()
	registro.append("menú")
	menu.open(PackedStringArray(MENU))


func _on_menu_elegido(_i: int, opcion: String) -> void:
	registro.append("menú " + opcion)
	match opcion:
		MENU_BAG:
			var bag := BagScreen.open_overlay(self, BagScreen.Mode.FIELD)
			bag.field_action.connect(func(item: GameItem, _accion: String) -> void:
				_mensaje_suelto("%s: ¡Este no es momento de usar eso!" % item.name))
			_abrir_pantalla(bag)
		MENU_POKEDEX:
			_abrir_pantalla(PokedexScreen.open_overlay(self))
		MENU_POKEMON:
			# La lista del equipo (PartyScreen); al cerrarla, la fila de seguidores se rehace (_soltar).
			_abrir_pantalla(PartyScreen.open_overlay(self))
		MENU_PC:
			_abrir_pantalla(StorageScreen.open_overlay(self))
		MENU_SAVE:
			apuntar_sitio()
			_abrir_pantalla(SaveScreen.open_overlay(self))
		MENU_OPTIONS:
			_abrir_pantalla(OptionsMenu.open_overlay(self))
		MENU_DEBUG:
			_abrir_pantalla(DebugMenu.open_overlay(self))


func _abrir_pantalla(pantalla: Node) -> void:
	_pantalla = pantalla
	if pantalla == null or not pantalla.has_signal("closed"):
		_pantalla = null
		return
	# Algunas pantallas emiten `closed` con un valor (OptionsMenu, SaveScreen).
	pantalla.closed.connect(func(_r: Variant = null) -> void:
		_pantalla = null
		if not caja.is_open():
			_soltar(), CONNECT_DEFERRED)


func _on_menu_cerrado() -> void:
	if _pantalla == null and not caja.is_open():
		_soltar()


## Un mensaje al volver de una pantalla (p. ej. un objeto de la mochila que no se puede usar aquí).
func _mensaje_suelto(texto: String) -> void:
	_parar()
	await mensaje(texto)
	if _pantalla == null:
		_soltar()


## Apunta en la partida dónde está el jugador (lo que usa Continuar): este mapa 3D, la casilla, la
## dirección y si surfea. GameState.save_game solo lo hace con un RpgMap.
func apuntar_sitio() -> void:
	var pd := PlayerData.current
	if pd == null:
		return
	pd.location_scene = mapa.scene_file_path
	pd.location_coords = jugador.casilla
	pd.location_facing = jugador.direccion
	pd.flags[FLAG_SURF] = jugador.surfeando
