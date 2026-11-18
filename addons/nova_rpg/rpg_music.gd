class_name RpgMusic
extends RefCounted
## Música de los mapas, que sigue sonando al cambiar de escena: dos AudioStreamPlayer (bus Music)
## colgados de la raíz del árbol, no de la escena. Al cambiar de música se funden: la que sonaba
## baja hasta el silencio (`fade_out_time`) mientras la nueva sube desde el silencio
## (`fade_in_time`). Si el mapa nuevo tiene la misma música, sigue sin cortarse.
##
##   RpgMusic.play(map.music)          # la del mapa, con fundido (null = sigue la que suene)
##   RpgMusic.fade_out(0.5)            # p. ej. al cruzar una puerta
##   RpgMusic.stop()                   # de golpe

## Segundos en que baja la música que sonaba y en que sube la nueva.
static var fade_out_time := 0.8
static var fade_in_time := 0.8
## Volumen (dB) desde el que sube la nueva y hasta el que baja la vieja antes de pararse.
const SILENCE_DB := -50.0

static var _players: Array[AudioStreamPlayer] = []
static var _active := 0
static var _current: RpgMusicTrack
static var _tweens := {}


## Pone una música con fundido. Si ya suena esa misma, sigue (y vuelve a subir si se estaba yendo).
## `fade` (segundos) cambia los dos fundidos; 0 = de golpe (la música de combate al encontrar un
## Pokémon salvaje, como en B2W2).
static func play(track: RpgMusicTrack, tree: SceneTree = null, fade: float = -1.0) -> void:
	var t_out := fade_out_time if fade < 0.0 else fade
	var t_in := fade_in_time if fade < 0.0 else fade
	if not _ensure_players(tree):
		return
	var cur := _players[_active]
	if track == null or track.stream == null:
		return
	if track == _current and (cur.playing or not cur.is_inside_tree()):
		_fade(cur, track.volume_db, t_in, false)
		return
	if cur.playing:
		_fade(cur, SILENCE_DB, t_out, true)
	_active = 1 - _active
	var nxt := _players[_active]
	_kill(nxt)
	_current = track
	nxt.stream = track.prepared_stream()
	nxt.volume_db = SILENCE_DB if t_in > 0.0 else track.volume_db
	if nxt.is_inside_tree():
		nxt.play()
	else:
		nxt.play.call_deferred()   # tras el add_child diferido de _ensure_players
	_fade(nxt, track.volume_db, t_in, false)


## La música que suena ahora (o null).
static func current() -> RpgMusicTrack:
	if _players.is_empty() or not is_instance_valid(_players[_active]):
		return null
	return _current if _players[_active].playing or not _players[_active].is_inside_tree() else null


## El reproductor de la música actual (o null).
static func active_player() -> AudioStreamPlayer:
	return _players[_active] if not _players.is_empty() and is_instance_valid(_players[_active]) else null


## El que se está fundiendo (la música anterior), o null.
static func fading_player() -> AudioStreamPlayer:
	if _players.size() < 2:
		return null
	var p := _players[1 - _active]
	return p if is_instance_valid(p) and p.playing else null


## Funde la música a silencio en `seconds` y la para. Devuelve el Tween (o null).
static func fade_out(seconds: float = -1.0) -> Tween:
	var p := active_player()
	if p == null or not p.playing:
		return null
	_current = null
	return _fade(p, SILENCE_DB, fade_out_time if seconds < 0.0 else seconds, true)


static func stop() -> void:
	_current = null
	for p in _players:
		if is_instance_valid(p):
			_kill(p)
			p.stop()


static func is_playing() -> bool:
	return current() != null


static func _fade(p: AudioStreamPlayer, db: float, seconds: float, stop_after: bool) -> Tween:
	_kill(p)
	if not p.is_inside_tree() and seconds > 0.0:
		# Aún no está en el árbol (primer uso): el fundido empieza cuando entre.
		p.ready.connect(func() -> void: _fade(p, db, seconds, stop_after), CONNECT_ONE_SHOT)
		return null
	if seconds <= 0.0:
		p.volume_db = db
		if stop_after:
			p.stop()
		return null
	var tw := p.create_tween()
	tw.tween_property(p, "volume_db", db, seconds)
	if stop_after:
		tw.tween_callback(p.stop)
	_tweens[p.get_instance_id()] = tw
	return tw


static func _kill(p: AudioStreamPlayer) -> void:
	var tw: Tween = _tweens.get(p.get_instance_id())
	if tw != null and tw.is_valid():
		tw.kill()
	_tweens.erase(p.get_instance_id())


static func _ensure_players(tree: SceneTree) -> bool:
	if _players.size() == 2 and is_instance_valid(_players[0]) and is_instance_valid(_players[1]):
		return true
	if tree == null:
		tree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	_players.clear()
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.name = "RpgMusic%d" % i
		p.bus = &"Music"
		tree.root.add_child.call_deferred(p)
		_players.append(p)
	_active = 0
	return true
