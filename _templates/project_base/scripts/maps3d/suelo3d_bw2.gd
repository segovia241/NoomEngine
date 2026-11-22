class_name Suelo3DBW2
extends Node
## Lo que hace el suelo al pisarlo en un mapa 3D de B2W2: la hierba que se sacude (fldeff_grass.c:
## un billboard por paso que hace su animación y se queda en su cuadro de reposo hasta que el actor
## sale de la casilla), su sonido si lo tiene y los encuentros salvajes del jugador (RpgEncounters,
## las mismas tasas y tablas que en 2D). Qué suelo hace qué lo dice la lista de efectos del mapa
## (Mapa3DBW2.efectos_suelo, EfectosSueloBW2: data/efectos_suelo/bw2.tres con la hierba de B2W2).
##
## Lo crea Campo3DBW2 y le conecta los actores (el jugador y los NPC) con `seguir`.
## Como en B2W2 (ActorTerrainEffect_TallGrass / TallGrassUp / GrassStill): al empezar un paso se
## lanza en la casilla de destino; si el paso es hacia el norte, al terminarlo; y quien se coloca en
## una casilla sin andar la tiene ya quieta (en su cuadro de reposo).

## Un encuentro salvaje del jugador ({"kind", "pokemon", "double", "zone", "stage"}, como RpgMap.wild_encounter).
signal encuentro(info: Dictionary)

## Adelanto hacia la cámara: el mismo que los personajes (Jugador3DBW2.ADELANTO), como B2W2, que
## dibuja la hierba con el mismo objectProjectionMatrixOffset que los actores. Le tapa las piernas a
## quien está en su casilla porque está 9 más arriba y 2 más al fondo (fldeff_grass.c): su plano
## queda 6 unidades por delante del suyo; la de la casilla de detrás queda 3,6 por detrás. Con más
## adelanto, la hierba de la casilla de detrás (la del seguidor) le tapaba la cabeza.
const ADELANTO := Jugador3DBW2.ADELANTO

var mapa: Mapa3DBW2
var efectos: EfectosSueloBW2
var encuentros: RpgEncounters
## Lo que se ha lanzado, en orden (lo usan las pruebas): «<efecto> x,z».
var registro: PackedStringArray = []
var _activos: Array[Dictionary] = []   # {actor, casilla, efecto, nodo, anim, cuadro, t, animar}
var _sonido: AudioStreamPlayer
var _jugador: Jugador3DBW2


func iniciar(m: Mapa3DBW2) -> void:
	mapa = m
	name = "Suelo"
	process_priority = 2
	efectos = m.efectos_suelo
	encuentros = RpgEncounters.new(null)
	encuentros.phenomena = false
	encuentros.tabla_propia = m.tabla_encuentros
	encuentros.tipo_de_casilla = tipo_de_encuentro
	_sonido = AudioStreamPlayer.new()
	_sonido.bus = &"SFX"
	add_child(_sonido)


func _exit_tree() -> void:
	if encuentros != null:
		encuentros.free()
		encuentros = null


## Sigue los pasos de un actor (el jugador también tiene encuentros).
func seguir(actor: Jugador3DBW2, es_jugador: bool) -> void:
	if es_jugador:
		_jugador = actor
	actor.paso_empezado.connect(func(_desde: Vector2i, hacia: Vector2i, dir: int) -> void:
		var e := efecto_en(hacia)
		if e != null and not (dir == RpgConst.DIR_NORTH and e.al_subir_al_terminar):
			lanzar(actor, hacia, e, true))
	actor.paso_terminado.connect(func(c: Vector2i, dir: int) -> void:
		var e := efecto_en(c)
		if e != null and dir == RpgConst.DIR_NORTH and e.al_subir_al_terminar:
			lanzar(actor, c, e, true)
		if es_jugador:
			_paso_del_jugador(c))
	actor.colocado.connect(func(c: Vector2i) -> void:
		var e := efecto_en(c)
		if e != null:
			lanzar(actor, c, e, false))
	var e0 := efecto_en(actor.casilla)
	if e0 != null:
		lanzar(actor, actor.casilla, e0, false)


## El efecto del suelo de una casilla (null si no tiene).
func efecto_en(c: Vector2i) -> EfectoSueloBW2:
	if efectos == null or mapa == null:
		return null
	var t := mapa.terreno_en(Mapa3DBW2.centro_casilla(c))
	if t.is_empty():
		return null
	return efectos.buscar(int(t["tipo"]))


## El tipo de encuentro de una casilla para RpgEncounters: el de su efecto o, surfeando, "surf".
func tipo_de_encuentro(c: Vector2i) -> String:
	if _jugador != null and _jugador.surfeando and Surf3DBW2.es_agua(mapa, c):
		return "surf"
	var e := efecto_en(c)
	return e.encuentro if e != null else ""


## Lanza el efecto `e` del actor en la casilla `c`: con su animación (`animar`) o ya en reposo.
func lanzar(actor: Jugador3DBW2, c: Vector2i, e: EfectoSueloBW2, animar: bool) -> void:
	# Uno por actor y casilla (si ya hay uno, se vuelve a empezar).
	for a in _activos.duplicate():
		if a["actor"] == actor and a["casilla"] == c:
			_quitar(a)
	var anim := e.animacion_de(RpgSeason.current())
	if anim == &"":
		return
	var b := Billboard3DBW2.new()
	b.name = "Efecto_%s" % e.nombre
	b.ancla = Vector2(0.5, 0.5)
	if e.con_luz:
		b.tinte = mapa.luz_efectos
	add_child(b)
	var a := {"actor": actor, "casilla": c, "efecto": e, "nodo": b, "anim": anim,
		"cuadro": 0 if animar else _reposo(e, anim), "t": 0.0, "animar": animar}
	_poner_cuadro(a)
	_activos.append(a)
	registro.append("%s %d,%d" % [e.nombre, c.x, c.y])
	if animar and e.sonido != null:
		_sonido.stream = e.sonido
		_sonido.volume_db = e.volumen_db
		_sonido.play()


func activos() -> int:
	return _activos.size()


func _process(delta: float) -> void:
	if mapa == null or mapa.camara == null:
		return
	var alto := mapa.alto_en_pixeles()
	var escala := _jugador.escala_pantalla if _jugador != null else 1
	for a in _activos.duplicate():
		var actor: Jugador3DBW2 = a["actor"]
		var e: EfectoSueloBW2 = a["efecto"]
		# Se va cuando el actor ya no está en su casilla (GrassTask_IsActorOnTile).
		if not is_instance_valid(actor) or not sigue_en(actor, a["casilla"], e):
			_quitar(a)
			continue
		if a["animar"]:
			_animar(a, delta)
		var centro := Mapa3DBW2.centro_casilla(a["casilla"])
		centro.y = mapa.altura_en(centro)
		var b: Billboard3DBW2 = a["nodo"]
		b.colocar(mapa.camara, alto, centro + e.desplazamiento, ADELANTO, maxi(1, roundi(escala * e.escala)))


## ¿Sigue el actor en la casilla del efecto? (GrassTask_IsActorOnTile de B2W2): sí si está en ella; y
## también si sale hacia el norte desde ella y aún no ha acabado el paso, salvo la hierba que acaba al
## salir (la muy alta).
static func sigue_en(actor: Jugador3DBW2, c: Vector2i, e: EfectoSueloBW2) -> bool:
	if actor.casilla == c:
		return true
	if e.acaba_al_salir or not actor.moviendo or actor.direccion != RpgConst.DIR_NORTH:
		return false
	return Mapa3DBW2.casilla_de(actor._desde) == c


## Avanza la animación (duración de cada cuadro / velocidad de la animación); al acabar, el reposo.
func _animar(a: Dictionary, delta: float) -> void:
	var e: EfectoSueloBW2 = a["efecto"]
	var sf := e.animacion
	var anim: StringName = a["anim"]
	var vel := maxf(0.001, sf.get_animation_speed(anim))
	a["t"] += delta
	while a["animar"]:
		var dur := sf.get_frame_duration(anim, a["cuadro"]) / vel
		if a["t"] < dur:
			break
		a["t"] -= dur
		if a["cuadro"] + 1 >= sf.get_frame_count(anim):
			a["cuadro"] = _reposo(e, anim)
			a["animar"] = false
		else:
			a["cuadro"] += 1
	_poner_cuadro(a)


func _poner_cuadro(a: Dictionary) -> void:
	var e: EfectoSueloBW2 = a["efecto"]
	var tex := e.animacion.get_frame_texture(a["anim"], a["cuadro"])
	var b: Billboard3DBW2 = a["nodo"]
	if tex != null and b.hoja != tex:
		b.hoja = tex
		b.marco = Vector2i(tex.get_size())
		b.fotograma = 0
		b.actualizar_material()


static func _reposo(e: EfectoSueloBW2, anim: StringName) -> int:
	return clampi(e.cuadro_reposo, 0, maxi(0, e.animacion.get_frame_count(anim) - 1))


func _quitar(a: Dictionary) -> void:
	_activos.erase(a)
	var b: Node = a["nodo"]
	if is_instance_valid(b):
		b.queue_free()


## Un paso del jugador terminado: el encuentro salvaje (si toca).
func _paso_del_jugador(c: Vector2i) -> void:
	if encuentros == null or encuentros.table() == null or not mapa.encuentros_activos:
		return
	var info := encuentros.on_step(c)
	if not info.is_empty():
		registro.append("encuentro %s" % info["kind"])
		encuentro.emit(info)
