class_name PartyPlate
extends Control
## La placa de un Pokémon en la lista del equipo de B2W2 (plist_plate.c de pokebw2): su fondo según el
## estado, el icono que salta si está seleccionado, el nombre y el sexo, el nivel, los PS con su barra,
## el objeto que lleva y su estado alterado. Escena plantilla: scenes/ui/party/party_plate.tscn; todo
## son nodos editables y las texturas salen de `carpeta` (graphics/ui/equipo, de
## tools/rpg/build_bw2_equipo.py) por su nombre, así que otra carpeta con los mismos nombres cambia el
## aspecto de todas las placas.
##
## Coordenadas en píxeles de la DS (la placa mide 128 × 48); PartyScreen las dibuja a ×2.
##
## El fondo según el estado (PokeListPlate_SetSelected y PokeListPlate_SetPalette):
##   normal                 sin seleccionar (si está debilitado: «debilitado»)
##   seleccionado           bajo el cursor (debilitado: «seleccionado_debilitado»), con el borde
##                          que late (el brillo de PokeList_Update; lo marca PartyScreen con `brillo`)
##   marcado                el primero elegido para cambiar de posición
##   marcado_seleccionado   el marcado bajo el cursor (y los seleccionados mientras se elige con quién
##                          cambiar)
## La primera placa (`lider`) tiene otra forma (la pestaña de la izquierda).

signal pulsada(placa: PartyPlate)

enum Estado { NORMAL, SELECCIONADO, MARCADO, MARCADO_SELECCIONADO }

const TAM := Vector2(128, 48)

## Carpeta de las texturas (placa_<estado>.png, placa_lider_<estado>.png, *_brillo/_apagado.png,
## placa_vacia.png, barra_ps.png, objeto.png, carta.png).
@export_dir var carpeta := "res://graphics/ui/equipo"
## La del primer Pokémon del equipo (otra forma).
@export var lider := false
## Texto del nivel antes del número. En la fuente pequeña de B2W2, «L» es el glifo «Lv.».
@export var prefijo_nivel := "L"
## Mientras está seleccionado, el icono salta `salto` píxeles cada `fotogramas_salto` fotogramas
## (PokeListPlate_Update: 6 y 10).
@export var salto := 6
@export var fotogramas_salto := 10
## Fotogramas de cada cuadro del icono según el color de los PS (icon_animations_128k.nanr).
@export var fotogramas_icono := {"verde": 12, "amarillo": 24, "rojo": 40}
## Colores del relleno de la barra de PS (arriba y abajo; PokeListPlate_DrawHpBar, 00.pal 10-15).
@export var colores_ps := {
	"verde": [Color8(98, 255, 98), Color8(24, 197, 32)],
	"amarillo": [Color8(255, 222, 0), Color8(238, 172, 0)],
	"rojo": [Color8(255, 156, 156), Color8(255, 74, 57)],
}

## Materiales del texto de B2W2 (texto_bw2.gdshader: la letra y la sombra): el del nombre, nivel y
## PS (0x440: blanco y gris de 00.pal), y los del símbolo de sexo (0x14c0 cian y 0xc80 rojo).
@export var material_macho: ShaderMaterial
@export var material_hembra: ShaderMaterial

## Posición del icono (su esquina) normal y seleccionado (PokeListPlate_GetIconPos: 24,16 y 26,19 con
## un cuadro de 32 centrado).
@export var pos_icono := Vector2(8, 0)
@export var pos_icono_seleccionado := Vector2(10, 3)

var pokemon: PartyPokemon
var indice := 0
var estado := Estado.NORMAL:
	set(v):
		estado = v
		_actualizar_fondo()
## Desplazamiento del deslizamiento del cambio de posición, en piezas de 8 (PokeListPlate_DrawSlid):
## la columna de la izquierda sale por la izquierda y la de la derecha por la derecha.
var paso_cambio := 0:
	set(v):
		paso_cambio = v
		_colocar_deslizamiento()

var _cuadros: Array[Texture2D] = []
var _t := 0
var _texturas := {}


func _ready() -> void:
	_colocar_deslizamiento()
	mostrar(pokemon, indice)


## Pone el Pokémon de la placa (null = hueco vacío).
func mostrar(p: PartyPokemon, i: int = indice) -> void:
	pokemon = p
	indice = i
	if not is_inside_tree():
		return
	var vacia := p == null
	%Contenido.visible = not vacia
	if not vacia:
		%Nombre.text = p.display_name() if not p.is_egg() else "HUEVO"
		_sexo()
		# PokeListPlate_DrawInfo: el nivel solo sin estado alterado y con PS; si no, el icono del estado.
		var con_estado := p.status != "" or p.hp == 0
		%Nivel.text = "" if p.is_egg() or con_estado else "%s%d" % [prefijo_nivel, p.level]
		var maximo := p.max_hp()
		var ps := clampi(p.hp if p.hp >= 0 else maximo, 0, maximo)
		%Ps.text = "" if p.is_egg() else "%3d/%3d" % [ps, maximo]
		%BarraPs.visible = not p.is_egg()
		_barra_ps(ps, maximo)
		_objeto()
		_estado_alterado()
		_cuadros = StorageSlot.icon_frames(p)
		%Icono.texture = _cuadros[0] if not _cuadros.is_empty() else null
	_t = 0
	_actualizar_fondo()


func debilitado() -> bool:
	return pokemon != null and not pokemon.is_egg() and pokemon.hp == 0


## El color de la barra de PS (HPGauge: verde por encima de la mitad, amarillo hasta un quinto, rojo).
func color_ps() -> String:
	if pokemon == null:
		return ""
	var maximo := maxi(1, pokemon.max_hp())
	var ps := pokemon.hp if pokemon.hp >= 0 else maximo
	if ps <= 0:
		return ""
	var r := float(ps) / maximo
	return "verde" if r > 0.5 else ("amarillo" if r > 0.2 else "rojo")


## El nombre de la textura del fondo para el estado actual.
func nombre_fondo() -> String:
	if pokemon == null:
		return "placa_vacia"
	var base := "placa_lider_" if lider else "placa_"
	match estado:
		Estado.MARCADO_SELECCIONADO:
			return base + "marcado_seleccionado"
		Estado.SELECCIONADO:
			return base + ("seleccionado_debilitado" if debilitado() else "seleccionado")
		Estado.MARCADO:
			return base + "marcado"
	return base + ("debilitado" if debilitado() else "normal")


## ¿Lleva el borde que late? (las paletas 6, 7 y 8: las de seleccionado).
func con_brillo() -> bool:
	return pokemon != null and (estado == Estado.SELECCIONADO or estado == Estado.MARCADO_SELECCIONADO)


## El brillo del borde (PokeList_Update): 0 = el color brillante, 1 = el apagado.
func brillo(proporcion: float) -> void:
	if con_brillo():
		%Brillo.modulate.a = 1.0 - clampf(proporcion, 0.0, 1.0)


func _textura(nombre: String) -> Texture2D:
	if not _texturas.has(nombre):
		var ruta := carpeta.path_join(nombre + ".png")
		_texturas[nombre] = load(ruta) if ResourceLoader.exists(ruta) else null
	return _texturas[nombre]


func _actualizar_fondo() -> void:
	if not is_inside_tree():
		return
	var nombre := nombre_fondo()
	if con_brillo():
		# El apagado debajo y el brillante encima con la opacidad que toque: la mezcla de los dos es la
		# de la paleta de B2W2 (solo cambian los colores del borde).
		%Fondo.texture = _textura(nombre + "_apagado")
		%Brillo.texture = _textura(nombre + "_brillo")
		%Brillo.visible = true
	else:
		%Fondo.texture = _textura(nombre)
		%Brillo.visible = false
	%Icono.position = pos_icono_seleccionado if _seleccionado() else pos_icono


func _seleccionado() -> bool:
	return estado == Estado.SELECCIONADO or estado == Estado.MARCADO_SELECCIONADO


func _sexo() -> void:
	var sexo := %Sexo as Label
	match pokemon.gender if not pokemon.is_egg() else "N":
		"M":
			sexo.text = "♂"
			sexo.material = material_macho
		"F":
			sexo.text = "♀"
			sexo.material = material_hembra
		_:
			sexo.text = ""


func _barra_ps(ps: int, maximo: int) -> void:
	var c := color_ps()
	var colores: Array = colores_ps.get(c if c != "" else "rojo", colores_ps["rojo"])
	# HPGauge_GetFill: al menos un píxel si le queda algo.
	var ancho := 0 if ps <= 0 else maxi(1, int(48.0 * ps / maxi(1, maximo)))
	for i in 2:
		var fila := %RellenoPs.get_child(i) as ColorRect
		fila.color = colores[i]
		fila.size.x = ancho


func _objeto() -> void:
	var item := pokemon.item
	%Objeto.visible = item != &""
	if item != &"":
		var gi := GameItem.get_item(item)
		var es_carta := gi != null and gi.is_mail()
		%Objeto.texture = _textura("carta" if es_carta else "objeto")


func _estado_alterado() -> void:
	var tex: Texture2D = null
	var clave := ""
	if debilitado():
		clave = "fnt"
	else:
		match pokemon.status:
			"par": clave = "par"
			"slp": clave = "slp"
			"frz": clave = "frz"
			"psn", "tox": clave = "psn"
			"brn": clave = "brn"
	if clave != "":
		var ruta := "res://graphics/ui/battle/hud/status_%s.png" % clave
		tex = load(ruta) if ResourceLoader.exists(ruta) else null
	%Estado.texture = tex
	%Estado.visible = tex != null


func _colocar_deslizamiento() -> void:
	var dx := paso_cambio * 8.0 * (-1.0 if indice % 2 == 0 else 1.0)
	if has_node("%Fondo"):
		for n in [%Fondo, %Brillo, %Contenido]:
			n.position.x = dx


func _physics_process(_d: float) -> void:
	if pokemon == null or not is_inside_tree():
		return
	_t += 1
	# El icono: salta si está seleccionado; anima sus dos cuadros según los PS.
	var base := pos_icono_seleccionado if _seleccionado() else pos_icono
	if _seleccionado() and (_t / fotogramas_salto) % 2 == 1:
		base.y -= salto
	%Icono.position = base
	if _cuadros.size() >= 2:
		var c := color_ps()
		var cuadro := 0
		if c == "":
			cuadro = 0   # debilitado: quieto
		elif pokemon.status != "":
			# Con estado: quieto 90 fotogramas y un parpadeo de 2 (sin icono).
			%Icono.visible = (_t % 94) < 90 or (_t % 94) >= 92
		else:
			%Icono.visible = true
			var f: int = int(fotogramas_icono.get(c, 12))
			cuadro = (_t / f) % 2
		%Icono.texture = _cuadros[cuadro]


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		pulsada.emit(self)
		accept_event()
