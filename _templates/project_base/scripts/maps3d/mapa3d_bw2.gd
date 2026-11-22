class_name Mapa3DBW2
extends Node3D
## Mapa 3D de Black 2 / White 2 recreado con sus propios recursos (tools/rpg/build_bw2_mapa3d.py):
## los trozos de la matriz y sus props están en la escena (Trozos, Props); este script pone el
## terreno (alturas y colisiones de FieldChunkAccessor_GetTerrainCore, src/ov036/field_map_chunk_height.c),
## la cámara del campo de B2W2 (FieldCameraApply_TransRot, src/ov036/field_camera.c), el jugador y el
## color de fondo de la luz del área. Unidades de la DS: una casilla mide 16.
##
## Se abre desde DEBUG > Mapas 3D. Esc vuelve a la escena desde la que se abrió (`volver_a`).
## Guía: docs/MAPA_3D_BW2.md.

const TILE := 16.0
const TROZO := 512.0
const SIN_TIPO := 0xffffffff
const CLASE_NINGUNA := 0xff
const FLAG_COLISION := 0x1

## JSON del mapa (data/mapas3d/<zona>.json).
@export_file("*.json") var datos: String = ""
## Dibujar el 3D a la mitad de resolución (320×180, ×2 sin filtrar): el aspecto de las 192 líneas de la DS.
@export var resolucion_ds := true
## Gráfico del jugador (hoja 3×8 de B2W2: andar arriba, abajo, izquierda, derecha y correr). Vacío =
## según PlayerData.appearance (Nate o Rosa).
@export var hoja_jugador: Texture2D

## Escena a la que vuelve Esc (la pone quien abre el mapa).
static var volver_a: String = ""

var info: Dictionary = {}
var planos: Array = []
## Vector2i(columna, fila) de la matriz -> datos del trozo.
var trozos: Dictionary = {}
var camara: Camera3D
var jugador: Jugador3DBW2
var _cam: Dictionary = {}


func _ready() -> void:
	cargar(datos)
	_preparar_materiales(self)
	camara = Camera3D.new()
	camara.name = "CamaraBW2"
	var c: Dictionary = info.get("camara", {})
	# fov es medio campo de visión vertical en índices de ángulo de la DS (65536 = vuelta).
	camara.fov = rad_to_deg(_idx(int(c.get("fov", 3640)))) * 2.0
	camara.near = float(c.get("cerca", 1.0))
	camara.far = float(c.get("lejos", 1024.0))
	var entorno := Environment.new()
	entorno.background_mode = Environment.BG_COLOR
	var f: Array = info.get("fondo", [0.5, 0.7, 1.0])
	entorno.background_color = Color(f[0], f[1], f[2])
	camara.environment = entorno
	add_child(camara)
	jugador = Jugador3DBW2.new()
	jugador.name = "Jugador"
	jugador.mapa = self
	jugador.hoja = hoja_jugador if hoja_jugador != null else _hoja_por_aspecto()
	add_child(jugador)
	var llegada: Array = info.get("llegada", [0, 0])
	jugador.colocar(Vector2i(int(llegada[0]), int(llegada[1])), RpgConst.DIR_SOUTH)
	camara.current = true
	actualizar_camara()
	if resolucion_ds and not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		_a_resolucion_ds()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		salir()


func salir() -> void:
	var destino := volver_a if volver_a != "" else "res://scenes/maps/map_test.tscn"
	get_tree().change_scene_to_file(destino)


func _physics_process(_delta: float) -> void:
	actualizar_camara()


# --- Datos y terreno ---------------------------------------------------------

func cargar(ruta: String) -> void:
	var texto := FileAccess.get_file_as_string(ruta)
	var parsed: Variant = JSON.parse_string(texto)
	if not parsed is Dictionary:
		push_error("Mapa3DBW2: no se pudo leer " + ruta)
		return
	info = parsed
	planos = info.get("planos", [])
	_cam = info.get("camara", {})
	trozos.clear()
	for t: Dictionary in info.get("trozos", []):
		var m: Array = t["matriz"]
		trozos[Vector2i(int(m[0]), int(m[1]))] = t


## Casilla del mundo (columna, fila) que contiene la posición.
static func casilla_de(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x / TILE), floori(pos.z / TILE))


## Centro de una casilla del mundo, a altura 0.
static func centro_casilla(c: Vector2i) -> Vector3:
	return Vector3((c.x + 0.5) * TILE, 0.0, (c.y + 0.5) * TILE)


## El plano bajo la posición y su tipo de casilla: {"altura", "tipo", "normal"}; vacío fuera del mapa.
func terreno_en(pos: Vector3) -> Dictionary:
	var clave := Vector2i(floori(pos.x / TROZO), floori(pos.z / TROZO))
	if not trozos.has(clave):
		return {}
	var t: Dictionary = trozos[clave]
	var ter: Dictionary = t["terreno"]
	var centro: Array = t["centro"]
	# Posición relativa al centro del trozo, como la recibe GetTerrainCore.
	var lx := pos.x - float(centro[0])
	var lz := pos.z - float(centro[2])
	var x := lx + TROZO / 2.0
	var z := lz + TROZO / 2.0
	var ancho := int(ter["ancho"])
	var i := clampi(int(x / TILE), 0, ancho - 1) + ancho * clampi(int(z / TILE), 0, int(ter["alto"]) - 1)
	var p0 := int(ter["plano0"][i])
	var p1 := int(ter["plano1"][i])
	var plano := p0
	if p1 >= 0:
		var tx := fposmod(x, TILE)
		var tz := fposmod(z, TILE)
		if int(ter["diagonal"][i]) == 0:
			plano = p0 if tx + tz < TILE else p1
		else:
			plano = p0 if tx > tz else p1
	var altura := float(centro[1])
	var normal := Vector3.UP
	if plano >= 0:
		var p: Array = planos[plano]
		normal = Vector3(p[0], p[1], p[2])
		altura += -(float(p[3]) + normal.x * lx + normal.z * lz) / normal.y
	return {"altura": altura, "tipo": int(ter["tipo"][i]), "normal": normal}


func altura_en(pos: Vector3) -> float:
	var t := terreno_en(pos)
	return float(t.get("altura", 0.0))


## ¿La casilla bloquea el paso? (MapTile_BlocksCollision: sin tipo, clase ninguna o flag de colisión).
func bloquea(c: Vector2i) -> bool:
	var t := terreno_en(centro_casilla(c))
	if t.is_empty():
		return true
	var tipo := int(t["tipo"])
	return tipo == SIN_TIPO or (tipo & 0xffff) == CLASE_NINGUNA or ((tipo >> 16) & FLAG_COLISION) != 0


# --- Cámara ------------------------------------------------------------------

static func _idx(angulo: int) -> float:
	return float(angulo) / 65536.0 * TAU


## FieldCameraApply_TransRot: el ojo a `distancia` del objetivo (el jugador + target), en la dirección
## (sin yaw · cos pitch, sin pitch, cos yaw · cos pitch).
func actualizar_camara() -> void:
	if camara == null or jugador == null:
		return
	var off: Array = _cam.get("objetivo", [0.0, 4.0, 0.0])
	var objetivo := jugador.position + Vector3(off[0], off[1], off[2])
	var pitch := _idx(int(_cam.get("pitch", 9688)))
	var yaw := _idx(int(_cam.get("yaw", 0)))
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)).normalized()
	camara.position = objetivo + dir * float(_cam.get("distancia", 237))
	camara.look_at(objetivo, Vector3.UP)


# --- Aspecto -----------------------------------------------------------------

## Texturas sin filtrar (los samplers de los GLB de B2W2 son NEAREST) y el color de vértice, que es
## la luz que la DS lleva horneada en los modelos del mapa.
func _preparar_materiales(nodo: Node) -> void:
	if nodo is MeshInstance3D:
		var mi := nodo as MeshInstance3D
		if mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var mat := mi.mesh.surface_get_material(s)
				if mat is BaseMaterial3D:
					var bm := mat as BaseMaterial3D
					bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
					bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
					bm.vertex_color_use_as_albedo = true
	for h in nodo.get_children():
		_preparar_materiales(h)


func _hoja_por_aspecto() -> Texture2D:
	var chica := PlayerData.current != null and PlayerData.current.appearance == 1
	var ruta := "res://graphics/characters/bw2/%s/andar_correr.png" % ("rosa" if chica else "nate")
	return load(ruta) as Texture2D if ResourceLoader.exists(ruta) else null


## Mueve el mundo 3D a un SubViewport de la mitad de tamaño, ampliado ×2 sin filtrar.
func _a_resolucion_ds() -> void:
	var cont := SubViewportContainer.new()
	cont.name = "PantallaDS"
	cont.stretch = true
	cont.stretch_shrink = 2
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cont.set_anchors_preset(Control.PRESET_FULL_RECT)
	var vp := SubViewport.new()
	vp.name = "Mundo"
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	cont.add_child(vp)
	var capa := CanvasLayer.new()
	capa.name = "CapaDS"
	capa.layer = -1
	capa.add_child(cont)
	add_child(capa)
	for h in get_children():
		if h != capa:
			h.reparent(vp, false)
	camara.current = true
