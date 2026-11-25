@tool
class_name CapaTiles3D
extends Node3D
## Los tiles 3D de un mapa (el hijo «Tiles3D» de un Mapa3DBW2; docs/EDITOR_MAPAS_3D_TILES.md): la
## rejilla de casillas con su tile de suelo, su objeto y su altura, pintada en el editor de mapas 3D de
## Nova como los tiles del 2D. Al cargar genera su malla (MallaTiles3D, por bloques) con el tileset
## (`tileset`, un JSON de data/tiles3d/). Mapa3DBW2 la mira antes que la capa de terreno y los trozos:
## altura, tipo de casilla (agua para el Surf, hierba alta para los encuentros, colisión) y paso
## (no se cruza un desnivel de más de 8). También se ve en el editor de Godot (@tool).
##
## `celdas`: 5 enteros por casilla (x, z, altura, suelo, objeto; RejillaTiles3D) y `colisiones`
## (x, z, 1 bloquea / 0 libre).

const NODO := "Tiles3D"
const SCRIPT := "res://addons/nova_tiles3d/capa_tiles_3d.gd"

## El tileset (res://data/tiles3d/<nombre>.json).
@export_file("*.json") var tileset := "":
	set(v):
		tileset = v
		_pedir_construir()
@export var celdas := PackedInt32Array():
	set(v):
		celdas = v
		_pedir_construir()
@export var colisiones := PackedInt32Array():
	set(v):
		colisiones = v
		_pedir_construir()

var rejilla: RejillaTiles3D
var juego: Tileset3D
## Altura del terreno de debajo (trozos o capa de terreno) bajo un punto, o null; la pone el mapa.
var altura_base: Callable
## Lo que se hace con cada modelo recién puesto (Node3D): el juego le pone el material de la DS.
var preparar_modelo: Callable
var _pendiente := false


func _ready() -> void:
	leer()
	if Engine.is_editor_hint():
		construir(altura_base)


## Lee `celdas`, `colisiones` y el tileset.
func leer() -> void:
	if juego == null or juego.ruta != tileset:
		juego = Tileset3D.cargar(tileset) if not tileset.is_empty() else null
	rejilla = RejillaTiles3D.desde_datos(celdas, colisiones)
	rejilla.tileset = juego
	rejilla.altura_base = altura_base


func _pedir_construir() -> void:
	if not Engine.is_editor_hint() or not is_inside_tree() or _pendiente:
		return
	_pendiente = true
	(func() -> void:
		_pendiente = false
		leer()
		construir(altura_base)).call_deferred()


## Genera las mallas (la llama Mapa3DBW2 al cargar, con la altura de lo de debajo).
func construir(base: Callable = Callable()) -> void:
	altura_base = base
	if rejilla == null:
		leer()
	rejilla.altura_base = base
	for n in get_children():
		if n.has_meta("malla_tiles") or n.has_meta("modelo_tiles") or n.has_meta("agua_tiles"):
			remove_child(n)
			n.free()
	var mallas := MallaTiles3D.mallas(rejilla, juego)
	var claves: Array = mallas.keys()
	claves.sort()
	for b: Vector2i in claves:
		var mi := MeshInstance3D.new()
		mi.name = "Bloque_%d_%d" % [b.x, b.y]
		mi.mesh = mallas[b]
		# El suelo va en su propia capa de dibujo: el reflejo del agua (ReflejoAgua3D) mira desde debajo y
		# no debe verlo (taparía todo).
		mi.layers = ReflejoAgua3D.CAPA_SUELO
		mi.set_meta("malla_tiles", true)
		add_child(mi)
	# El agua nativa (AguaTiles3D): la superficie de los tiles de agua con `agua_nativa`, con su shader.
	# En el juego, además, el reflejo de la escena (ReflejoAgua3D) para las que lo piden (`reflejo`).
	var espejo: ReflejoAgua3D = null
	for agua: MeshInstance3D in AguaTiles3D.nodos(rejilla, juego):
		agua.layers = ReflejoAgua3D.CAPA_SUELO
		add_child(agua)
		var cuanto := float(agua.get_meta("agua_reflejo", 0.0))
		if cuanto <= 0.0 or Engine.is_editor_hint():
			continue
		if espejo == null:
			espejo = ReflejoAgua3D.new()
			espejo.name = "ReflejoAgua"
			espejo.altura = float(agua.get_meta("agua_altura", 0.0)) + position.y
			espejo.set_meta("agua_tiles", true)
		if is_equal_approx(espejo.altura, float(agua.get_meta("agua_altura", 0.0)) + position.y):
			espejo.materiales[agua.material_override] = cuanto
	if espejo != null:
		add_child(espejo)
	# Los objetos que son modelos .glb (árboles de B2W2…), uno por casilla, en su huella.
	var i := 0
	for m: Dictionary in MallaTiles3D.modelos(rejilla, juego):
		var escena := load(str(m["modelo"])) as PackedScene if ResourceLoader.exists(str(m["modelo"])) else null
		if escena == null:
			continue
		var n := escena.instantiate() as Node3D
		n.name = "Modelo_%d" % i
		i += 1
		n.position = m["posicion"]
		n.rotation.y = -PI / 2.0 * int(m["giro"])
		n.set_meta("modelo_tiles", true)
		add_child(n)
		if preparar_modelo.is_valid():
			preparar_modelo.call(n)


func tiene(c: Vector2i) -> bool:
	return rejilla != null and rejilla.tiene(c)


## {"altura", "tipo", "normal"} bajo el punto; vacío si la casilla no es de los tiles.
func terreno_en(pos: Vector3) -> Dictionary:
	if rejilla == null:
		leer()
	return rejilla.terreno_en(pos)


## Colisión forzada (1 bloquea, 0 libre, -1 la del tile).
func colision_en(c: Vector2i) -> int:
	return rejilla.colision_en(c) if rejilla != null else -1


func permite_paso(desde: Vector2i, hacia: Vector2i) -> bool:
	return rejilla == null or rejilla.permite_paso(desde, hacia)
