extends Node
## «Jugar en Nova» (docs/JUGAR_EN_NOVA.md), lado del juego. Autoload `NovaEmbed` de cada proyecto.
##
## Solo actúa si el juego se lanza con `-- --nova-embed=<puerto>:<token>` (lo hace la pestaña «Jugar»
## de Nova). Sin ese argumento se quita en _ready y no cuesta nada.
##
## Con él:
##   - se conecta por TCP a 127.0.0.1:<puerto> (Nova) y se presenta con el token;
##   - tras cada fotograma dibujado (RenderingServer.frame_post_draw) lee el viewport raíz, a la
##     resolución base del juego, y lo manda (RGBA8 sin comprimir por defecto, lo más rápido; no manda los repetidos y como
##     mucho deja MAX_IN_FLIGHT sin confirmar, para no acumular retraso);
##   - inyecta la entrada que llega de Nova con Input.parse_input_event (las posiciones del ratón y
##     táctiles llegan en píxeles del juego y se pasan a coordenadas de la ventana);
##   - obedece las órdenes de control: pausa, recargar la escena, salir, silenciar, velocidad;
##   - esconde su ventana: sin bordes, sin foco, sin ratón y minimizada; como una ventana minimizada
##     no dibuja (window_can_draw() es false), fuerza el dibujado con RenderingServer.force_draw;
##   - si Nova se cierra o corta la conexión, el juego se cierra.
## El audio sigue saliendo del propio juego.

const Protocol := preload("nova_embed_protocol.gd")

## Fotogramas enviados que Nova aún no ha confirmado (con más, se espera: así el retraso no crece).
const MAX_IN_FLIGHT := 2
## Cada cuánto se manda el estado (fps, pausa...).
const INFO_INTERVAL_MSEC := 500
## Segundos para conectar con Nova antes de rendirse y cerrar.
const CONNECT_TIMEOUT_MSEC := 10000

## ¿Lanzado por Nova en modo embebido?
var active := false
var port := 0
var token := ""
## Formato de los píxeles (Image.FORMAT_RGB8 o FORMAT_RGBA8) y compresión (Protocol.COMPRESSION_NONE
## o FileAccess.COMPRESSION_*): --nova-embed-format=rgb8|rgba8, --nova-embed-compress=none|fastlz|zstd|deflate
var pixel_format := Image.FORMAT_RGBA8
var compression := Protocol.COMPRESSION_NONE
## Esconder la ventana real (--nova-embed-window=show para verla, útil al depurar).
var hide_window := true

var _peer: StreamPeerTCP
var _reader := Protocol.Reader.new()
var _connected := false
var _start_msec := 0
var _in_flight := 0
var _frame_number := 0
var _last_data := PackedByteArray()
var _last_info_msec := 0
var _muted := false
## Coste medio de la captura (get_image + conversión + envío), en microsegundos.
var _capture_us := 0.0
var _sent_frames := 0
var _skipped_same := 0
var _skipped_busy := 0
var _forced_draws := 0


func _ready() -> void:
	if not _parse_args():
		set_process(false)
		queue_free()
		return
	active = true
	Engine.set_meta("nova_embed", true)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Minimizada no hay vsync que frene el bucle: sin límite, giraría a cientos de fps.
	if Engine.max_fps == 0:
		Engine.max_fps = 60
	_start_msec = Time.get_ticks_msec()
	_peer = StreamPeerTCP.new()
	var err := _peer.connect_to_host("127.0.0.1", port)
	if err != OK:
		printerr("NovaEmbed: no se pudo conectar con Nova en el puerto %d (%s)" % [port, error_string(err)])
		get_tree().quit(1)
		return
	_hide_window()   # cuanto antes: la ventana ya existe y se ve hasta que se minimiza
	RenderingServer.frame_post_draw.connect(_capture)
	print("NovaEmbed: jugando dentro de Nova (puerto %d)" % port)


## Lee --nova-embed=<puerto>:<token> (y las opciones) de los argumentos. false si no está.
func _parse_args() -> bool:
	var found := false
	var args := OS.get_cmdline_user_args()
	args.append_array(OS.get_cmdline_args())
	for a in args:
		if a.begins_with(Protocol.ARG):
			var v := a.trim_prefix(Protocol.ARG)
			port = int(v.get_slice(":", 0))
			token = v.get_slice(":", 1) if v.contains(":") else ""
			found = port > 0
		elif a.begins_with("--nova-embed-format="):
			pixel_format = Image.FORMAT_RGB8 if a.ends_with("rgb8") else Image.FORMAT_RGBA8
		elif a.begins_with("--nova-embed-compress="):
			match a.get_slice("=", 1):
				"fastlz": compression = FileAccess.COMPRESSION_FASTLZ
				"zstd": compression = FileAccess.COMPRESSION_ZSTD
				"deflate": compression = FileAccess.COMPRESSION_DEFLATE
				_: compression = Protocol.COMPRESSION_NONE
		elif a == "--nova-embed-window=show":
			hide_window = false
	return found


func _hide_window() -> void:
	if not hide_window or DisplayServer.get_name() == "headless":
		return
	var w := get_window()
	w.mode = Window.MODE_MINIMIZED
	w.unfocusable = true
	w.borderless = true
	w.mouse_passthrough = true
	# Nova la lanza pequeña (--resolution 64x64). Con el estirado «viewport» (el de la plantilla) da
	# igual: el viewport raíz se dibuja a la resolución base. Con otros modos el viewport mide lo que
	# la ventana, así que se pone a la resolución base.
	var base := Vector2i(w.content_scale_size)
	if w.content_scale_mode != Window.CONTENT_SCALE_MODE_VIEWPORT and base.x > 0 and base.y > 0:
		w.size = base
	# Minimizada, la ventana no se considera visible y su viewport no se dibujaría ni forzándolo.
	RenderingServer.viewport_set_update_mode(get_viewport().get_viewport_rid(), RenderingServer.VIEWPORT_UPDATE_ALWAYS)


func _process(_delta: float) -> void:
	if not active:
		return
	_peer.poll()
	var status := _peer.get_status()
	if status == StreamPeerTCP.STATUS_CONNECTING:
		if Time.get_ticks_msec() - _start_msec > CONNECT_TIMEOUT_MSEC:
			printerr("NovaEmbed: Nova no responde; se cierra el juego.")
			get_tree().quit(1)
		return
	if status != StreamPeerTCP.STATUS_CONNECTED:
		if _connected:
			print("NovaEmbed: Nova ha cerrado la conexión; se cierra el juego.")
		else:
			printerr("NovaEmbed: no se pudo conectar con Nova.")
		active = false
		get_tree().quit(0 if _connected else 1)
		return
	if not _connected:
		_connected = true
		# Sin Nagle (solo se puede una vez conectado): si no, los paquetes pequeños esperan al ACK.
		_peer.set_no_delay(true)
		var scene := get_tree().current_scene
		_send(Protocol.dict_packet(Protocol.HELLO, {"token": token, "version": Protocol.VERSION,
			"width": _base_size().x, "height": _base_size().y, "pid": OS.get_process_id(),
			"scene": scene.scene_file_path if scene != null else ""}))
	_read_packets()
	if not active:
		return
	# Que nada (p. ej. la opción de pantalla completa del juego) vuelva a sacar la ventana.
	if hide_window and DisplayServer.get_name() != "headless" and get_window().mode != Window.MODE_MINIMIZED:
		get_window().mode = Window.MODE_MINIMIZED
	var now := Time.get_ticks_msec()
	if now - _last_info_msec >= INFO_INTERVAL_MSEC:
		_last_info_msec = now
		_send_info({})
	# Minimizada, la ventana no dibuja sola: se fuerza (frame_post_draw captura el resultado).
	if not DisplayServer.window_can_draw() and DisplayServer.get_name() != "headless":
		_forced_draws += 1
		RenderingServer.force_draw(false)


func _base_size() -> Vector2i:
	return get_viewport().get_texture().get_size()


func _read_packets() -> void:
	var available := _peer.get_available_bytes()
	if available <= 0:
		return
	var got := _peer.get_partial_data(available)
	if got[0] != OK:
		return
	_reader.feed(got[1])
	while true:
		var p := _reader.next()
		if p.is_empty():
			break
		var d := Protocol.to_dict(p[1])
		if p[0] == Protocol.EVENT:
			var ev := Protocol.dict_to_event(d, get_window().get_final_transform())
			if ev != null:
				Input.parse_input_event(ev)
		elif p[0] == Protocol.CONTROL:
			_control(d)


func _control(d: Dictionary) -> void:
	match String(d.get("cmd", "")):
		"ack":
			_in_flight = maxi(0, _in_flight - 1)
		"pause":
			get_tree().paused = bool(d.get("on", not get_tree().paused))
			_send_info({})
		"restart":
			get_tree().paused = false
			get_tree().reload_current_scene()
		"quit":
			active = false
			get_tree().quit()
		"mute":
			_muted = bool(d.get("on", not _muted))
			AudioServer.set_bus_mute(0, _muted)
			_send_info({})
		"speed":
			Engine.time_scale = clampf(float(d.get("value", 1.0)), 0.1, 8.0)
			_send_info({})
		"ping":
			_send_info({"pong": d.get("t", 0.0)})
		"release_all":
			for action in InputMap.get_actions():
				Input.action_release(action)
		"show_window":
			hide_window = not bool(d.get("on", true))
			if not hide_window:
				var w := get_window()
				w.mode = Window.MODE_WINDOWED
				if Vector2i(w.content_scale_size).x > 0:
					w.size = Vector2i(w.content_scale_size)
				w.borderless = false
				w.mouse_passthrough = false
			else:
				_hide_window()
		"refresh":
			_last_data = PackedByteArray()   # vuelve a mandar el fotograma aunque no cambie


func _send_info(extra: Dictionary) -> void:
	var scene := get_tree().current_scene
	var info := {"fps": Engine.get_frames_per_second(), "paused": get_tree().paused, "muted": _muted,
		"speed": Engine.time_scale, "scene": scene.scene_file_path if scene != null else "",
		"capture_us": int(_capture_us), "sent": _sent_frames, "same": _skipped_same,
		"busy": _skipped_busy, "forced": _forced_draws, "can_draw": DisplayServer.window_can_draw()}
	info.merge(extra, true)
	_send(Protocol.dict_packet(Protocol.INFO, info))


## Tras dibujar: lee el viewport raíz y lo manda a Nova.
func _capture() -> void:
	if not _connected or not active:
		return
	if _in_flight >= MAX_IN_FLIGHT:
		_skipped_busy += 1
		return
	var t0 := Time.get_ticks_usec()
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		return
	if img.get_format() != pixel_format:
		img.convert(pixel_format)
	var data := img.get_data()
	if data == _last_data:
		_skipped_same += 1
		return
	_last_data = data
	var raw_size := data.size()
	if compression != Protocol.COMPRESSION_NONE:
		data = data.compress(compression)
	_frame_number += 1
	var head := Protocol.frame_header(img.get_width(), img.get_height(), pixel_format, compression,
		raw_size, Time.get_unix_time_from_system(), _frame_number, data.size())
	head.append_array(data)
	_send(head)
	_in_flight += 1
	_sent_frames += 1
	var dt := float(Time.get_ticks_usec() - t0)
	_capture_us = dt if _capture_us == 0.0 else _capture_us * 0.95 + dt * 0.05


func _send(bytes: PackedByteArray) -> void:
	if _peer == null or _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	_peer.put_data(bytes)
