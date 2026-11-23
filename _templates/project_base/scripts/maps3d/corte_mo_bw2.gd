class_name CorteMOBW2
extends CanvasLayer
## El corte con el Pokémon al usar una MO, tras la pose del jugador (PlayHMCutInEffect de B2W2:
## EventFieldEffect_CreatePokeSprite en src/ov036/fld3d_ci.c). En B2W2 es una escena 3D propia (el
## sprite del Pokémon como textura, partículas, fundidos y su grito); aquí, una aproximación en 2D: se
## oscurece un poco la pantalla, sale una banda de lado a lado y el Pokémon (su sprite de frente, animado
## y a la escala del combate) entra por la derecha, se queda en el centro mientras suena su grito y sale
## por la izquierda. Vale en los mapas 3D y en los 2D.
##
##   var corte := CorteMOBW2.mostrar(self, pokemon)   # PartyPokemon
##   await corte.terminado

signal terminado

## Segundos: entrar, quedarse y salir.
@export var tiempo_entrar := 0.25
@export var tiempo_quieto := 0.9
@export var tiempo_salir := 0.25
## Oscurecido de la pantalla y la banda.
@export var color_oscuro := Color(0, 0, 0, 0.35)
@export var color_banda := Color("1b2a3a")
@export var alto_banda := 150.0

var pokemon: PartyPokemon
var _sprite: AnimatedSpeciesSprite


static func mostrar(host: Node, pk: PartyPokemon) -> CorteMOBW2:
	var c := CorteMOBW2.new()
	c.layer = 40
	c.pokemon = pk
	host.add_child(c)
	c._empezar.call_deferred()
	return c


func _empezar() -> void:
	var tam := get_viewport().get_visible_rect().size
	var oscuro := ColorRect.new()
	oscuro.color = Color(color_oscuro.r, color_oscuro.g, color_oscuro.b, 0.0)
	oscuro.size = tam
	oscuro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(oscuro)
	var banda := ColorRect.new()
	banda.color = color_banda
	banda.size = Vector2(tam.x, 0.0)
	banda.position = Vector2(0, tam.y / 2.0)
	banda.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banda)
	var centro := Vector2(tam.x / 2.0, tam.y / 2.0 + alto_banda / 2.0 - 12.0)
	_sprite = AnimatedSpeciesSprite.new()
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_sprite)
	if pokemon != null:
		_sprite.setup(SpeciesSprites.texture(pokemon.species, false, pokemon.shiny, pokemon.gender == "F"))
	_sprite.position = Vector2(tam.x + 120.0, centro.y)
	# Entrar: la pantalla se oscurece, la banda se abre y el Pokémon llega al centro.
	var tw := create_tween().set_parallel(true)
	tw.tween_property(oscuro, "color:a", color_oscuro.a, tiempo_entrar)
	tw.tween_property(banda, "size:y", alto_banda, tiempo_entrar)
	tw.tween_property(banda, "position:y", tam.y / 2.0 - alto_banda / 2.0, tiempo_entrar)
	tw.tween_property(_sprite, "position:x", centro.x, tiempo_entrar).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw.finished
	var grito: AudioStream = BattleStageView.species_cry(pokemon.species) if pokemon != null else null
	if grito != null:
		var a := AudioStreamPlayer.new()
		a.stream = grito
		a.bus = &"SFX"
		add_child(a)
		a.play()
	await get_tree().create_timer(tiempo_quieto).timeout
	# Salir: el Pokémon por la izquierda, la banda se cierra y se aclara.
	tw = create_tween().set_parallel(true)
	tw.tween_property(_sprite, "position:x", -120.0, tiempo_salir).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(banda, "size:y", 0.0, tiempo_salir)
	tw.tween_property(banda, "position:y", tam.y / 2.0, tiempo_salir)
	tw.tween_property(oscuro, "color:a", 0.0, tiempo_salir)
	await tw.finished
	terminado.emit()
	queue_free()
