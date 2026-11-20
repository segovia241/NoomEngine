extends RefCounted
## Protocolo de «Jugar en Nova» (docs/JUGAR_EN_NOVA.md): el juego se conecta por TCP local a Nova,
## le manda los fotogramas de su viewport raíz y recibe la entrada y las órdenes de control.
## Lo usan los dos lados: el autoload del juego (nova_embed.gd) y la pestaña «Jugar» de Nova
## (main/Tool/play/), con preload (no depende del caché de clases del proyecto).
##
## Cada paquete: [u8 tipo][u32 tamaño (little endian)][datos].
##   HELLO  (juego -> Nova)  var_to_bytes(Dictionary): {"token", "version", "width", "height", "pid", "scene"}
##   FRAME  (juego -> Nova)  [u16 ancho][u16 alto][u8 formato de Image][u8 compresión][u32 tamaño sin
##                           comprimir][f64 hora unix de la captura][u32 número][píxeles]
##   INFO   (juego -> Nova)  var_to_bytes(Dictionary): {"fps", "paused", "muted", "speed", "scene", "pong", "capture_us"...}
##   EVENT  (Nova -> juego)  var_to_bytes(Dictionary): un evento de entrada (event_to_dict / dict_to_event)
##   CONTROL(Nova -> juego)  var_to_bytes(Dictionary): {"cmd": "pause"|"restart"|"quit"|"mute"|"speed"|"ping"|"ack"|"show_window"|"release_all", ...}
## Los Dictionary van con var_to_bytes (sin objetos): nunca se instancian objetos ni scripts del otro lado.

const VERSION := 1
## Argumento con el que Nova lanza el juego: --nova-embed=<puerto>:<token>
const ARG := "--nova-embed="

const HELLO := 1
const FRAME := 2
const INFO := 3
const EVENT := 10
const CONTROL := 11

const HEADER_SIZE := 5
const FRAME_HEADER_SIZE := 22
## Paquete máximo aceptado (protege de basura en el socket): 64 MB.
const MAX_PACKET := 64 * 1024 * 1024

const COMPRESSION_NONE := 255


static func packet(type: int, payload: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(HEADER_SIZE)
	out.encode_u8(0, type)
	out.encode_u32(1, payload.size())
	out.append_array(payload)
	return out


static func dict_packet(type: int, data: Dictionary) -> PackedByteArray:
	return packet(type, var_to_bytes(data))


## Cabecera de un FRAME (los píxeles van detrás, en el mismo paquete).
static func frame_header(width: int, height: int, format: int, compression: int, raw_size: int,
		unix_time: float, number: int, data_size: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(HEADER_SIZE + FRAME_HEADER_SIZE)
	out.encode_u8(0, FRAME)
	out.encode_u32(1, FRAME_HEADER_SIZE + data_size)
	out.encode_u16(5, width)
	out.encode_u16(7, height)
	out.encode_u8(9, format)
	out.encode_u8(10, compression)
	out.encode_u32(11, raw_size)
	out.encode_double(15, unix_time)
	out.encode_u32(23, number)
	return out


## Lector de paquetes de un flujo: se le van añadiendo bytes y devuelve los paquetes completos.
class Reader:
	var buffer := PackedByteArray()
	var error := false

	func feed(bytes: PackedByteArray) -> void:
		buffer.append_array(bytes)

	## Siguiente paquete completo: [tipo, datos], o [] si aún no ha llegado entero.
	func next() -> Array:
		if buffer.size() < HEADER_SIZE:
			return []
		var size := buffer.decode_u32(1)
		if size > MAX_PACKET:
			error = true
			buffer = PackedByteArray()
			return []
		if buffer.size() < HEADER_SIZE + size:
			return []
		var type := buffer.decode_u8(0)
		var payload := buffer.slice(HEADER_SIZE, HEADER_SIZE + size)
		buffer = buffer.slice(HEADER_SIZE + size)
		return [type, payload]


## Diccionario de un paquete HELLO/INFO/EVENT/CONTROL ({} si no lo es).
static func to_dict(payload: PackedByteArray) -> Dictionary:
	var v: Variant = bytes_to_var(payload)
	return v if v is Dictionary else {}


## Datos de un FRAME: {"width", "height", "format", "time", "number", "data"} (descomprimido), o {}.
static func decode_frame(payload: PackedByteArray) -> Dictionary:
	if payload.size() < FRAME_HEADER_SIZE:
		return {}
	var w := payload.decode_u16(0)
	var h := payload.decode_u16(2)
	var fmt := payload.decode_u8(4)
	var comp := payload.decode_u8(5)
	var raw := payload.decode_u32(6)
	var data := payload.slice(FRAME_HEADER_SIZE)
	if comp != COMPRESSION_NONE:
		data = data.decompress(raw, comp)
	if data.size() != raw or w == 0 or h == 0:
		return {}
	return {"width": w, "height": h, "format": fmt, "time": payload.decode_double(10),
		"number": payload.decode_u32(18), "data": data}


# ---------------------------------------------------------------------------
# Eventos de entrada <-> Dictionary (posiciones del ratón y táctiles en píxeles del juego)
# ---------------------------------------------------------------------------

static func _mods(e: InputEventWithModifiers, d: Dictionary) -> void:
	d["mods"] = int(e.shift_pressed) | int(e.ctrl_pressed) << 1 | int(e.alt_pressed) << 2 | int(e.meta_pressed) << 3


static func _set_mods(e: InputEventWithModifiers, d: Dictionary) -> void:
	var m := int(d.get("mods", 0))
	e.shift_pressed = m & 1 != 0
	e.ctrl_pressed = m & 2 != 0
	e.alt_pressed = m & 4 != 0
	e.meta_pressed = m & 8 != 0


## Evento -> Dictionary. `pos` es la posición ya pasada a píxeles del juego (ratón/táctil).
static func event_to_dict(e: InputEvent, pos := Vector2.ZERO, rel := Vector2.ZERO) -> Dictionary:
	var d := {}
	if e is InputEventKey:
		d = {"t": "key", "keycode": e.keycode, "physical": e.physical_keycode, "label": e.key_label,
			"unicode": e.unicode, "pressed": e.pressed, "echo": e.echo, "location": e.location}
		_mods(e, d)
	elif e is InputEventMouseButton:
		d = {"t": "mb", "pos": pos, "button": e.button_index, "pressed": e.pressed,
			"double": e.double_click, "mask": e.button_mask, "factor": e.factor}
		_mods(e, d)
	elif e is InputEventMouseMotion:
		d = {"t": "mm", "pos": pos, "rel": rel, "mask": e.button_mask, "pressure": e.pressure}
		_mods(e, d)
	elif e is InputEventScreenTouch:
		d = {"t": "touch", "pos": pos, "index": e.index, "pressed": e.pressed, "double": e.double_tap}
	elif e is InputEventScreenDrag:
		d = {"t": "drag", "pos": pos, "rel": rel, "index": e.index}
	elif e is InputEventJoypadButton:
		d = {"t": "jb", "device": e.device, "button": e.button_index, "pressed": e.pressed, "pressure": e.pressure}
	elif e is InputEventJoypadMotion:
		d = {"t": "jm", "device": e.device, "axis": e.axis, "value": e.axis_value}
	return d


## Dictionary -> evento. `to_window` pasa de píxeles del juego a coordenadas de la ventana
## (las que espera Input.parse_input_event; con la ventana a la resolución base, la identidad).
static func dict_to_event(d: Dictionary, to_window := Transform2D.IDENTITY) -> InputEvent:
	match String(d.get("t", "")):
		"key":
			var k := InputEventKey.new()
			k.keycode = int(d.get("keycode", 0))
			k.physical_keycode = int(d.get("physical", 0))
			k.key_label = int(d.get("label", 0))
			k.unicode = int(d.get("unicode", 0))
			k.pressed = bool(d.get("pressed", false))
			k.echo = bool(d.get("echo", false))
			k.location = int(d.get("location", 0))
			_set_mods(k, d)
			return k
		"mb":
			var b := InputEventMouseButton.new()
			b.position = to_window * Vector2(d.get("pos", Vector2.ZERO))
			b.global_position = b.position
			b.button_index = int(d.get("button", 1))
			b.pressed = bool(d.get("pressed", false))
			b.double_click = bool(d.get("double", false))
			b.button_mask = int(d.get("mask", 0))
			b.factor = float(d.get("factor", 1.0))
			_set_mods(b, d)
			return b
		"mm":
			var m := InputEventMouseMotion.new()
			m.position = to_window * Vector2(d.get("pos", Vector2.ZERO))
			m.global_position = m.position
			m.relative = to_window.basis_xform(Vector2(d.get("rel", Vector2.ZERO)))
			m.button_mask = int(d.get("mask", 0))
			m.pressure = float(d.get("pressure", 0.0))
			_set_mods(m, d)
			return m
		"touch":
			var t := InputEventScreenTouch.new()
			t.position = to_window * Vector2(d.get("pos", Vector2.ZERO))
			t.index = int(d.get("index", 0))
			t.pressed = bool(d.get("pressed", false))
			t.double_tap = bool(d.get("double", false))
			return t
		"drag":
			var g := InputEventScreenDrag.new()
			g.position = to_window * Vector2(d.get("pos", Vector2.ZERO))
			g.relative = to_window.basis_xform(Vector2(d.get("rel", Vector2.ZERO)))
			g.index = int(d.get("index", 0))
			return g
		"jb":
			var jb := InputEventJoypadButton.new()
			jb.device = int(d.get("device", 0))
			jb.button_index = int(d.get("button", 0))
			jb.pressed = bool(d.get("pressed", false))
			jb.pressure = float(d.get("pressure", 0.0))
			return jb
		"jm":
			var jm := InputEventJoypadMotion.new()
			jm.device = int(d.get("device", 0))
			jm.axis = int(d.get("axis", 0))
			jm.axis_value = float(d.get("value", 0.0))
			return jm
	return null
