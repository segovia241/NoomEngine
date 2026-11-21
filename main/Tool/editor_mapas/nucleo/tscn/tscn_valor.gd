class_name TscnValor
extends RefCounted
## Traduce los valores de las propiedades de un .tscn / .tres (el texto que va tras «clave = »).
##
## Lista cerrada de tipos (cada uno con su prueba de ida y vuelta en
## tests/test_editor_mapas_tscn.gd): null, bool, int, float, String (con saltos reales, comillas
## y barras), StringName (&"x"), NodePath, Vector2/2i/3/3i/4/4i, Rect2/2i, Color, Transform2D,
## los Packed*Array (PackedByteArray en base64, como tile_map_data), Array y Dictionary de lo
## anterior, ExtResource/SubResource (TscnRef) y Array[...]( [...] ) (TscnArrayTipado).
## Lo demás vuelve como TscnCrudo y se escribe tal cual. No usa str_to_var para leer: un texto
## que no se entiende no debe imprimir errores.

## Constructores con números: nombre → [tipo de Godot, cuántos números].
const _CONSTRUCTORES := {
	"Vector2": [TYPE_VECTOR2, 2], "Vector2i": [TYPE_VECTOR2I, 2],
	"Vector3": [TYPE_VECTOR3, 3], "Vector3i": [TYPE_VECTOR3I, 3],
	"Vector4": [TYPE_VECTOR4, 4], "Vector4i": [TYPE_VECTOR4I, 4],
	"Rect2": [TYPE_RECT2, 4], "Rect2i": [TYPE_RECT2I, 4],
	"Color": [TYPE_COLOR, 4], "Transform2D": [TYPE_TRANSFORM2D, 6],
}
const _PACKED_NUMEROS := ["PackedInt32Array", "PackedInt64Array", "PackedFloat32Array",
	"PackedFloat64Array", "PackedVector2Array", "PackedVector3Array", "PackedColorArray",
	"PackedVector4Array"]


## Texto crudo de una propiedad → valor. Lo que no se entiende vuelve como TscnCrudo.
static func leer(texto: String) -> Variant:
	var l := _Lector.new(texto)
	l.saltar_blancos()
	var v: Variant = l.valor()
	l.saltar_blancos()
	if l.fallo or l.pos != texto.length():
		return TscnCrudo.de(texto)
	return v


static func escribir(valor: Variant) -> String:
	if valor is TscnCrudo:
		return valor.texto
	if valor is TscnRef:
		return '%s("%s")' % [valor.clase, valor.id]
	if valor is TscnArrayTipado:
		var partes := PackedStringArray()
		for e in valor.elementos:
			partes.append(escribir(e))
		return "Array[%s]([%s])" % [valor.tipo, ", ".join(partes)]
	match typeof(valor):
		TYPE_NIL:
			return "null"
		TYPE_BOOL:
			return "true" if valor else "false"
		TYPE_INT:
			return str(valor)
		TYPE_STRING:
			return _cadena(valor)
		TYPE_STRING_NAME:
			return "&" + _cadena(String(valor))
		TYPE_NODE_PATH:
			return "NodePath(%s)" % _cadena(String(valor))
		TYPE_PACKED_BYTE_ARRAY:
			if (valor as PackedByteArray).is_empty():
				return "PackedByteArray()"
			return 'PackedByteArray("%s")' % Marshalls.raw_to_base64(valor)
		TYPE_ARRAY:
			var a: Array = valor
			if a.is_typed():
				return var_to_str(a)
			var partes := PackedStringArray()
			for e in a:
				partes.append(escribir(e))
			return "[" + ", ".join(partes) + "]"
		TYPE_DICTIONARY:
			var d: Dictionary = valor
			if d.is_typed():
				return var_to_str(d)
			if d.is_empty():
				return "{}"
			var partes := PackedStringArray()
			for k in d:
				partes.append(escribir(k) + ": " + escribir(d[k]))
			return "{\n" + ",\n".join(partes) + "\n}"
		TYPE_OBJECT:
			push_error("TscnValor.escribir: no se puede escribir el objeto %s" % valor)
			return "null"
	return var_to_str(valor)


## false si leer() daría un TscnCrudo.
static func es_editable(texto: String) -> bool:
	return not (leer(texto) is TscnCrudo)


## Largo del valor que empieza en `desde`: hasta el salto de línea que no está dentro de una
## cadena, unos paréntesis, corchetes o llaves (cadenas de varias líneas incluidas).
static func largo_valor(texto: String, desde: int) -> int:
	return _largo(texto, desde, false)


## Igual que largo_valor; en_cabecera = el valor de un atributo de [cabecera ...]: acaba también
## en un espacio o en el «]» que cierra la cabecera.
static func _largo(texto: String, desde: int, en_cabecera: bool) -> int:
	var n := texto.length()
	var i := desde
	var nivel := 0
	while i < n:
		var c := texto[i]
		if c == '"':
			i += 1
			while i < n and texto[i] != '"':
				if texto[i] == "\\":
					i += 1
				i += 1
			i += 1
			continue
		if c == "\n" and nivel == 0:
			break
		if c == "(" or c == "[" or c == "{":
			nivel += 1
		elif c == ")" or c == "]" or c == "}":
			if nivel == 0:
				break
			nivel -= 1
		elif nivel == 0 and en_cabecera and (c == " " or c == "\t"):
			break
		i += 1
	if i > n:
		i = n
	# Sin el \r de un final de línea de Windows ni los espacios del final.
	var fin := i
	if not en_cabecera:
		while fin > desde and (texto[fin - 1] == "\r" or texto[fin - 1] == " " or texto[fin - 1] == "\t"):
			fin -= 1
	return fin - desde


## Cadena entre comillas como la escribe Godot (c_escape_multiline: solo \ y ").
static func _cadena(s: String) -> String:
	return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


static func iguales(a: Variant, b: Variant) -> bool:
	if a is TscnCrudo or b is TscnCrudo:
		return a is TscnCrudo and b is TscnCrudo and a.texto == b.texto
	if a is TscnRef or b is TscnRef:
		return a is TscnRef and b is TscnRef and a.clase == b.clase and a.id == b.id
	if a is TscnArrayTipado or b is TscnArrayTipado:
		return a is TscnArrayTipado and b is TscnArrayTipado and a.tipo == b.tipo and iguales(a.elementos, b.elementos)
	if typeof(a) != typeof(b):
		return false
	if typeof(a) == TYPE_ARRAY:
		if a.size() != b.size():
			return false
		for i in a.size():
			if not iguales(a[i], b[i]):
				return false
		return true
	if typeof(a) == TYPE_DICTIONARY:
		if a.size() != b.size():
			return false
		var ka: Array = a.keys()
		var kb: Array = b.keys()
		for i in ka.size():
			if not iguales(ka[i], kb[i]) or not iguales(a[ka[i]], b[kb[i]]):
				return false
		return true
	if typeof(a) == TYPE_FLOAT and is_nan(a) and is_nan(b):
		return true
	return a == b


## Analizador de valores. Sin errores impresos: al primer fallo, fallo = true.
class _Lector:
	var t: String
	var pos := 0
	var fallo := false

	func _init(texto: String) -> void:
		t = texto

	func saltar_blancos() -> void:
		while pos < t.length() and t[pos] in [" ", "\t", "\n", "\r"]:
			pos += 1

	func mirar() -> String:
		return t[pos] if pos < t.length() else ""

	func esperar(c: String) -> bool:
		saltar_blancos()
		if mirar() == c:
			pos += 1
			return true
		fallo = true
		return false

	func valor() -> Variant:
		saltar_blancos()
		var c := mirar()
		if c == "":
			fallo = true
			return null
		if c == '"':
			return cadena()
		if c == "&":
			pos += 1
			if mirar() != '"':
				fallo = true
				return null
			return StringName(cadena())
		if c == "^":
			pos += 1
			if mirar() != '"':
				fallo = true
				return null
			return NodePath(cadena())
		if c == "[":
			pos += 1
			return lista("]")
		if c == "{":
			return diccionario()
		if c == "-" or c == "+" or c == "." or (c >= "0" and c <= "9"):
			return numero()
		var nombre := identificador()
		if nombre.is_empty():
			fallo = true
			return null
		match nombre:
			"true":
				return true
			"false":
				return false
			"null":
				return null
			"inf":
				return INF
			"inf_neg":
				return -INF
			"nan":
				return NAN
		saltar_blancos()
		if nombre == "Array" and mirar() == "[":
			return array_tipado()
		if not esperar("("):
			return null
		return constructor(nombre)

	func identificador() -> String:
		var ini := pos
		while pos < t.length():
			var c := t[pos]
			if (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9") or c == "_":
				pos += 1
			else:
				break
		return t.substr(ini, pos - ini)

	func numero() -> Variant:
		var ini := pos
		if mirar() == "-" or mirar() == "+":
			pos += 1
			if t.substr(pos, 3) == "inf":
				pos += 3
				return -INF if t[ini] == "-" else INF
		var es_float := false
		while pos < t.length():
			var c := t[pos]
			if c >= "0" and c <= "9":
				pos += 1
			elif c == "." or c == "e" or c == "E":
				es_float = true
				pos += 1
				if (c == "e" or c == "E") and (mirar() == "-" or mirar() == "+"):
					pos += 1
			else:
				break
		var s := t.substr(ini, pos - ini)
		if es_float:
			if not s.is_valid_float():
				fallo = true
				return 0.0
			return s.to_float()
		if not s.is_valid_int():
			fallo = true
			return 0
		return s.to_int()

	func cadena() -> String:
		# En la comilla de apertura.
		pos += 1
		var partes := PackedStringArray()
		var ini := pos
		while pos < t.length():
			var c := t[pos]
			if c == '"':
				partes.append(t.substr(ini, pos - ini))
				pos += 1
				return "".join(partes)
			if c == "\\":
				partes.append(t.substr(ini, pos - ini))
				pos += 1
				if pos >= t.length():
					break
				var e := t[pos]
				pos += 1
				match e:
					"n": partes.append("\n")
					"t": partes.append("\t")
					"r": partes.append("\r")
					"b": partes.append(char(8))
					"f": partes.append(char(12))
					"a": partes.append(char(7))
					"v": partes.append(char(11))
					"u", "U":
						var largo := 4 if e == "u" else 6
						var hex := t.substr(pos, largo)
						if hex.length() != largo or not hex.is_valid_hex_number():
							fallo = true
							return ""
						partes.append(char(hex.hex_to_int()))
						pos += largo
					_:
						partes.append(e)
				ini = pos
				continue
			pos += 1
		fallo = true
		return ""

	func lista(cierre: String) -> Array:
		var a: Array = []
		saltar_blancos()
		if mirar() == cierre:
			pos += 1
			return a
		while not fallo:
			a.append(valor())
			saltar_blancos()
			if mirar() == ",":
				pos += 1
				saltar_blancos()
				if mirar() == cierre:  # coma final
					pos += 1
					return a
				continue
			if mirar() == cierre:
				pos += 1
				return a
			fallo = true
		return a

	func diccionario() -> Dictionary:
		pos += 1
		var d := {}
		saltar_blancos()
		if mirar() == "}":
			pos += 1
			return d
		while not fallo:
			var k: Variant = valor()
			if fallo or not esperar(":"):
				return d
			var v: Variant = valor()
			if fallo:
				return d
			d[k] = v
			saltar_blancos()
			if mirar() == ",":
				pos += 1
				saltar_blancos()
				if mirar() == "}":
					pos += 1
					return d
				continue
			if mirar() == "}":
				pos += 1
				return d
			fallo = true
		return d

	func array_tipado() -> Variant:
		# En el «[» de Array[...]: el tipo va crudo, con sus corchetes y paréntesis.
		var ini := pos + 1
		var nivel := 0
		while pos < t.length():
			var c := t[pos]
			if c == '"':
				pos += 1
				while pos < t.length() and t[pos] != '"':
					if t[pos] == "\\":
						pos += 1
					pos += 1
			elif c == "[" or c == "(":
				nivel += 1
			elif c == "]" or c == ")":
				nivel -= 1
				if nivel == 0:
					break
			pos += 1
		if pos >= t.length():
			fallo = true
			return null
		var tipo := t.substr(ini, pos - ini)
		pos += 1
		if not esperar("(") or not esperar("["):
			return null
		var elementos := lista("]")
		if fallo or not esperar(")"):
			return null
		return TscnArrayTipado.de(tipo, elementos)

	func constructor(nombre: String) -> Variant:
		if nombre == "ExtResource" or nombre == "SubResource":
			saltar_blancos()
			if mirar() != '"':
				fallo = true
				return null
			var id := cadena()
			if not esperar(")"):
				return null
			return TscnRef.ext(id) if nombre == "ExtResource" else TscnRef.sub(id)
		if nombre == "NodePath" or nombre == "StringName":
			saltar_blancos()
			if mirar() != '"':
				fallo = true
				return null
			var s := cadena()
			if not esperar(")"):
				return null
			return NodePath(s) if nombre == "NodePath" else StringName(s)
		if nombre == "PackedByteArray":
			saltar_blancos()
			if mirar() == '"':
				var b64 := cadena()
				if not esperar(")"):
					return null
				if b64.is_empty():
					return PackedByteArray()
				# Solo si es base64 de verdad (si no, no se toca; y sin que Godot imprima errores).
				if b64.length() % 4 != 0 or not RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$").search(b64):
					fallo = true
					return null
				var bytes := Marshalls.base64_to_raw(b64)
				if Marshalls.raw_to_base64(bytes) != b64:
					fallo = true
					return null
				return bytes
			var nums := lista(")")
			for x in nums:
				if typeof(x) != TYPE_INT:
					fallo = true
			return PackedByteArray(nums)
		if nombre == "PackedStringArray":
			var cadenas := lista(")")
			for x in cadenas:
				if typeof(x) != TYPE_STRING:
					fallo = true
			return PackedStringArray(cadenas)
		var args := lista(")")
		if fallo:
			return null
		for x in args:
			if typeof(x) != TYPE_INT and typeof(x) != TYPE_FLOAT:
				fallo = true
				return null
		if nombre in TscnValor._CONSTRUCTORES:
			var info: Array = TscnValor._CONSTRUCTORES[nombre]
			if args.size() != info[1]:
				fallo = true
				return null
			match info[0]:
				TYPE_VECTOR2: return Vector2(args[0], args[1])
				TYPE_VECTOR2I: return Vector2i(args[0], args[1])
				TYPE_VECTOR3: return Vector3(args[0], args[1], args[2])
				TYPE_VECTOR3I: return Vector3i(args[0], args[1], args[2])
				TYPE_VECTOR4: return Vector4(args[0], args[1], args[2], args[3])
				TYPE_VECTOR4I: return Vector4i(args[0], args[1], args[2], args[3])
				TYPE_RECT2: return Rect2(args[0], args[1], args[2], args[3])
				TYPE_RECT2I: return Rect2i(args[0], args[1], args[2], args[3])
				TYPE_COLOR: return Color(args[0], args[1], args[2], args[3])
				TYPE_TRANSFORM2D:
					return Transform2D(Vector2(args[0], args[1]), Vector2(args[2], args[3]), Vector2(args[4], args[5]))
		if nombre in TscnValor._PACKED_NUMEROS:
			match nombre:
				"PackedInt32Array", "PackedInt64Array":
					for x in args:
						if typeof(x) != TYPE_INT:
							fallo = true
							return null
					return PackedInt32Array(args) if nombre == "PackedInt32Array" else PackedInt64Array(args)
				"PackedFloat32Array":
					return PackedFloat32Array(args)
				"PackedFloat64Array":
					return PackedFloat64Array(args)
				"PackedVector2Array":
					if args.size() % 2 != 0:
						fallo = true
						return null
					var v2 := PackedVector2Array()
					for i in range(0, args.size(), 2):
						v2.append(Vector2(args[i], args[i + 1]))
					return v2
				"PackedVector3Array":
					if args.size() % 3 != 0:
						fallo = true
						return null
					var v3 := PackedVector3Array()
					for i in range(0, args.size(), 3):
						v3.append(Vector3(args[i], args[i + 1], args[i + 2]))
					return v3
				"PackedVector4Array":
					if args.size() % 4 != 0:
						fallo = true
						return null
					var v4 := PackedVector4Array()
					for i in range(0, args.size(), 4):
						v4.append(Vector4(args[i], args[i + 1], args[i + 2], args[i + 3]))
					return v4
				"PackedColorArray":
					if args.size() % 4 != 0:
						fallo = true
						return null
					var col := PackedColorArray()
					for i in range(0, args.size(), 4):
						col.append(Color(args[i], args[i + 1], args[i + 2], args[i + 3]))
					return col
		fallo = true
		return null
