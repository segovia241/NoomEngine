class_name PksLexer
extends RefCounted
## Lexer del lenguaje .pks: port de poryscript/lexer/lexer.go. Solo guarda los números de línea
## de los tokens (los de columna de Go son para el servidor de lenguaje del editor).
##
## Cadenas: varias "..." seguidas se juntan con "\n"; una cadena que ocupa varias líneas es una
## AUTOSTRING y cada salto se convierte en \n, \l o \p (línea en blanco = párrafo).

var _input: String
var _pos := 0          # índice del carácter actual
var _read_pos := 0     # índice del siguiente
var _ch := ""          # carácter actual ("" = fin)
var _line := 1
var _queued: Array = []   # tokens leídos por adelantado


func _init(input: String) -> void:
	_input = input
	_read_char()


func _read_char() -> void:
	var prev := _ch
	_ch = _input[_read_pos] if _read_pos < _input.length() else ""
	_pos = _read_pos
	if _read_pos < _input.length():
		_read_pos += 1
	else:
		_read_pos = _input.length() + 1
	if prev == "\n":
		_line += 1


func _peek_char() -> String:
	return _input[_read_pos] if _read_pos < _input.length() else ""


func next_token() -> Dictionary:
	if not _queued.is_empty():
		return _queued.pop_front()
	_skip_whitespace_and_comments()
	var tok: Dictionary
	match _ch:
		"*":
			tok = PksToken.make(PksToken.MUL, _ch, _line)
		"=":
			tok = _maybe_two("=", PksToken.EQ, PksToken.ASSIGN)
		"!":
			tok = _maybe_two("=", PksToken.NEQ, PksToken.NOT)
		"<":
			tok = _maybe_two("=", PksToken.LTE, PksToken.LT)
		">":
			tok = _maybe_two("=", PksToken.GTE, PksToken.GT)
		"&":
			tok = _maybe_two("&", PksToken.AND, PksToken.ILLEGAL)
		"|":
			tok = _maybe_two("|", PksToken.OR, PksToken.ILLEGAL)
		"(":
			tok = PksToken.make(PksToken.LPAREN, _ch, _line)
		")":
			tok = PksToken.make(PksToken.RPAREN, _ch, _line)
		"[":
			tok = PksToken.make(PksToken.LBRACKET, _ch, _line)
		"]":
			tok = PksToken.make(PksToken.RBRACKET, _ch, _line)
		",":
			tok = PksToken.make(PksToken.COMMA, _ch, _line)
		":":
			tok = PksToken.make(PksToken.COLON, _ch, _line)
		"\"":
			return _read_string_token()
		"`":
			var line := _line
			var raw := _read_raw()
			return PksToken.make(PksToken.RAWSTRING, raw, line, _line)
		"{":
			tok = PksToken.make(PksToken.LBRACE, _ch, _line)
		"}":
			tok = PksToken.make(PksToken.RBRACE, _ch, _line)
		"0":
			var line := _line
			if _peek_char() == "x":
				_read_char()
				_read_char()
				return PksToken.make(PksToken.INT, "0x" + _read_hex_number(), line, _line)
			return PksToken.make(PksToken.INT, _read_number(), line, _line)
		"":
			return PksToken.make(PksToken.EOF, "", _line)
		_:
			if _is_letter(_ch):
				var line := _line
				var literal := _read_identifier()
				tok = PksToken.make(PksToken.ident_type(literal), literal, line, _line)
				# Un identificador pegado a una cadena es su tipo (ascii"...").
				if _ch == "\"":
					_queued.append(_read_string_token())
					tok["type"] = PksToken.STRINGTYPE
				return tok
			elif _is_digit(_ch) or (_ch == "-" and _is_digit(_peek_char())):
				var line := _line
				var literal := ""
				if _ch == "-":
					_read_char()
					literal = "-" + _read_number()
				else:
					literal = _read_number()
				return PksToken.make(PksToken.INT, literal, line, _line)
			tok = PksToken.make(PksToken.ILLEGAL, _ch, _line)
	_read_char()
	return tok


func _maybe_two(second: String, two_type: String, one_type: String) -> Dictionary:
	if _peek_char() == second:
		var first := _ch
		_read_char()
		return PksToken.make(two_type, first + _ch, _line)
	return PksToken.make(one_type, _ch, _line)


func _read_string_token() -> Dictionary:
	var line := _line
	var r := _read_string()
	return PksToken.make(PksToken.AUTOSTRING if r[1] else PksToken.STRING, r[0], line, r[2])


func _skip_whitespace() -> void:
	while _ch == " " or _ch == "\t" or _ch == "\n" or _ch == "\r":
		_read_char()


## Espacios y comentarios (# o //).
func _skip_whitespace_and_comments() -> void:
	_skip_whitespace()
	while _ch == "#" or (_ch == "/" and _peek_char() == "/"):
		_skip_to_next_line()
		_skip_whitespace()


func _skip_to_next_line() -> void:
	while _ch != "\n" and _ch != "":
		_read_char()
	_read_char()


func _read_identifier() -> String:
	var start := _pos
	while _is_letter(_ch) or (start != _pos and _is_digit(_ch)):
		_read_char()
	return _input.substr(start, _pos - start)


## [texto, es_autostring, línea final]
func _read_string() -> Array:
	var sb := ""
	var is_auto := false
	var new_paragraph := true
	var end_line := _line
	while _ch == "\"":
		if not sb.is_empty():
			sb += "\n"
		_read_char()
		while _ch != "\"" and _ch != "":
			if _ch == "\n" or _ch == "\r":
				# Cadena de varias líneas: \n, \l o \p según los saltos (línea en blanco = párrafo).
				var newlines := 0
				while true:
					while _ch == "\n" or _ch == "\r":
						if _ch == "\n":
							newlines += 1
						_read_char()
					while _ch == " " or _ch == "\t":
						_read_char()
					if _ch == "\n" or _ch == "\r":
						continue
					break
				if _ch == "\"" or _ch == "":
					break
				is_auto = true
				if newlines >= 2:
					sb += "\\p\n"
					new_paragraph = true
				elif new_paragraph:
					sb += "\\n\n"
					new_paragraph = false
				else:
					sb += "\\l\n"
				continue
			sb += _ch
			_read_char()
		_read_char()
		end_line = _line
		_skip_whitespace_and_comments()
	return [sb, is_auto, end_line]


func _read_raw() -> String:
	var sb := ""
	_read_char()
	while _ch != "`" and _ch != "":
		sb += _ch
		_read_char()
	_read_char()
	return sb.rstrip(" \t\n\r\v\f")


func _read_number() -> String:
	var start := _pos
	while _is_digit(_ch):
		_read_char()
	return _input.substr(start, _pos - start)


func _read_hex_number() -> String:
	var start := _pos
	while _ch != "" and "0123456789abcdefABCDEF".contains(_ch):
		_read_char()
	return _input.substr(start, _pos - start)


## unicode.IsLetter de Go o «_».
static func _is_letter(c: String) -> bool:
	if c.is_empty():
		return false
	if c == "_":
		return true
	var u := c.unicode_at(0)
	if (u >= 65 and u <= 90) or (u >= 97 and u <= 122):
		return true
	return u > 127 and (c.to_upper() != c.to_lower() or u >= 0x3040)


static func _is_digit(c: String) -> bool:
	return not c.is_empty() and c.unicode_at(0) >= 48 and c.unicode_at(0) <= 57
