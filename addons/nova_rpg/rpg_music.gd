class_name RpgMusic
extends RefCounted
## Música de los mapas, que sigue sonando al cambiar de escena: un AudioStreamPlayer (bus Music)
## colgado de la raíz del árbol, no de la escena. Como en pokeemerald (Overworld_PlaySpecialMapMusic
## / TryFadeOutOldMapMusic): si el mapa nuevo tiene la misma música, sigue sin cortarse; si es otra,
## la vieja se funde y empieza la nueva.
##
##   RpgMusic.play(map.music)          # la del mapa (null = silencio)
##   RpgMusic.fade_out(0.5)            # p. ej. al cruzar una puerta
##   RpgMusic.stop()

## Segundos del fundido de salida de la música anterior.
static var fade_time := 0.6
static var _player: AudioStreamPlayer
static var _current: RpgMusicTrack
static var _tween: Tween


## Pone una música. Si ya suena esa misma, no hace nada (salvo volver a subirla si se estaba fundiendo).
static func play(track: RpgMusicTrack, tree: SceneTree = null) -> void:
	var p := _ensure_player(tree)
	if p == null:
		return
	if track != null and track == _current and (p.playing or not p.is_inside_tree()):
		_kill_tween()
		p.volume_db = track.volume_db
		return
	if track == null or track.stream == null:
		stop()
		return
	_kill_tween()
	_current = track
	p.stream = track.prepared_stream()
	p.volume_db = track.volume_db
	if p.is_inside_tree():
		p.play()
	else:
		p.play.call_deferred()   # tras el add_child diferido de _ensure_player


## La música que suena ahora (o null).
static func current() -> RpgMusicTrack:
	return _current if _player != null and is_instance_valid(_player) and _player.playing else null


## Funde la música a silencio en `seconds` y la para. Devuelve el Tween (o null).
static func fade_out(seconds: float = -1.0) -> Tween:
	if _player == null or not is_instance_valid(_player) or not _player.playing:
		return null
	_kill_tween()
	_tween = _player.create_tween()
	_tween.tween_property(_player, "volume_db", -60.0, fade_time if seconds < 0.0 else seconds)
	_tween.tween_callback(stop)
	return _tween


static func stop() -> void:
	_kill_tween()
	_current = null
	if _player != null and is_instance_valid(_player):
		_player.stop()


static func is_playing() -> bool:
	return _player != null and is_instance_valid(_player) and _player.playing


static func _ensure_player(tree: SceneTree) -> AudioStreamPlayer:
	if _player != null and is_instance_valid(_player):
		return _player
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	_player = AudioStreamPlayer.new()
	_player.name = "RpgMusic"
	_player.bus = &"Music"
	tree.root.add_child.call_deferred(_player)
	return _player


static func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
