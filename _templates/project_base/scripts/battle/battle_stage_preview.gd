extends Node2D
## Vista previa de los escenarios de combate, sin combate: para ver cómo queda un escenario
## (fondo, suelos, Pokémon en individual, dobles o triples, música y cámara) e ir ajustándolo.
## Ábrela con F6 (o "Run Current Scene"). En el editor, el nodo Stage enseña el escenario al
## momento: cambia su `stage` o edita el .tres en res://data/battle_stages/.
##
## Controles:
##   izquierda/derecha  escenario anterior / siguiente (con la presentación de la cámara)
##   arriba/abajo       individual -> dobles -> triples
##   A                  ataque de ejemplo (cámara: atacante -> objetivo -> normal)
##   B                  plano general (ataque a varios)
##   Select             activar / desactivar la cámara
##   Start              música on / off

## Especies de ejemplo: jugador y rival (sprites en res://graphics/pokemon/back y front).
@export var player_species: PackedStringArray = ["pikachu", "lucario", "charizard"]
@export var foe_species: PackedStringArray = ["garchomp", "gengar", "gyarados"]
## Recorrer todos los escenarios de res://data/battle_stages/ con izquierda/derecha.
@export var cycle_stages := true

@onready var view: BattleStageView = $Stage
var _ids := PackedStringArray()
var _prev := 0
var _turn := 0
var _info: Label


func _ready() -> void:
	RpgInput.ensure_actions()
	_ids = BattleStage.list_ids()
	_info = Label.new()
	_info.position = Vector2(6, 268)
	_info.size = Vector2(628, 88)
	_info.add_theme_font_size_override("font_size", 12)
	_info.add_theme_color_override("font_color", Color.WHITE)
	_info.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	var bar := ColorRect.new()
	bar.color = Color(0.12, 0.14, 0.2)
	bar.position = Vector2(0, view.visible_height)
	bar.size = Vector2(view.view_size.x, view.view_size.y - view.visible_height)
	var ui := CanvasLayer.new()
	add_child(ui)
	ui.add_child(bar)
	ui.add_child(_info)
	_place_battlers()
	view.camera.intro()
	_refresh()


func _place_battlers() -> void:
	view.clear_battlers()
	for i in view.player_side_size:
		view.set_battler(i * 2, player_species[i % player_species.size()])
	for i in view.foe_side_size:
		view.set_battler(i * 2 + 1, foe_species[i % foe_species.size()])


func _physics_process(_d: float) -> void:
	var held := RpgInput.read_held()
	var keys := held & ~_prev
	_prev = held
	if keys == 0:
		return
	if keys & (RpgInput.LEFT | RpgInput.RIGHT) and cycle_stages and not _ids.is_empty():
		var cur := _ids.find(view.stage.get_id()) if view.stage else -1
		cur = (cur + (1 if keys & RpgInput.RIGHT else -1) + _ids.size()) % _ids.size()
		view.stage = BattleStage.load_id(_ids[cur])
		if view.music_player.playing:
			view.play_music()
		view.camera.intro()
	elif keys & (RpgInput.UP | RpgInput.DOWN):
		var n := view.player_side_size + (1 if keys & RpgInput.DOWN else -1)
		n = wrapi(n, 1, 4)
		view.player_side_size = n
		view.foe_side_size = n
		_place_battlers()
		view.camera.reset(0.2)
	elif keys & RpgInput.A:
		# Turnos alternos: un Pokémon del jugador ataca a uno del rival y al revés.
		var n := view.player_side_size
		var user := ((_turn / 2) % n) * 2 + (_turn % 2)
		var target := ((_turn / 2 + 1) % n) * 2 + (1 - _turn % 2)
		_turn += 1
		view.camera.attack(user, target)
		view.get_tree().create_timer(view.camera.settings.move_duration * 2.0 + view.camera.settings.hold_duration).timeout.connect(view.hit.bind(target))
	elif keys & RpgInput.B:
		view.camera.attack((_turn % view.player_side_size) * 2, -1, true)
	elif keys & RpgInput.SELECT:
		view.camera_enabled = not view.camera_enabled
	elif keys & RpgInput.START:
		if view.music_player.playing:
			view.stop_music()
		else:
			view.play_music()
	_refresh()


func _refresh() -> void:
	var s := view.stage
	var formats := ["", "individual", "dobles", "triples"]
	_info.text = "%s  (%s)   %s   cámara: %s   música: %s\n←/→ escenario   ↑/↓ formato   A ataque   B plano general\nSelect cámara   Start música" % [
		s.display_name if s else "(sin escenario)", s.get_id() if s else "-", formats[view.player_side_size],
		"sí" if view.is_camera_enabled() else "no", "sí" if view.music_player.playing else "no"]
