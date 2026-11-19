class_name PksToken
extends RefCounted
## Tipos de token del lenguaje .pks (port de poryscript/token/token.go). Un token es un
## Dictionary {type, literal, line, end_line}: los parsers lo copian con duplicate() antes de
## cambiarlo (en Go es un struct que se copia por valor).
## Los tipos son los mismos textos que en Go, porque salen en los mensajes de error.

const ILLEGAL := "ILLEGAL"
const EOF := "EOF"

# Identificadores y literales
const IDENT := "IDENT"
const INT := "INT"
const STRING := "STRING"
const AUTOSTRING := "AUTOSTRING"
const RAWSTRING := "RAWSTRING"
const STRINGTYPE := "STRINGTYPE"

# Operadores
const ASSIGN := "="
const EQ := "=="
const NEQ := "!="
const LT := "<"
const GT := ">"
const LTE := "<="
const GTE := ">="
const AND := "&&"
const OR := "||"
const NOT := "!"
const MUL := "*"

# Delimitadores
const COMMA := ","
const COLON := ":"
const LPAREN := "("
const RPAREN := ")"
const LBRACE := "{"
const RBRACE := "}"
const LBRACKET := "["
const RBRACKET := "]"

# Palabras clave
const SCRIPT := "SCRIPT"
const RAW := "RAW"
const TEXT := "TEXT"
const MOVEMENT := "MOVEMENT"
const MART := "MART"
const MAPSCRIPTS := "MAPSCRIPTS"
const FORMAT := "FORMAT"
const VAR := "VAR"
const FLAG := "FLAG"
const DEFEATED := "DEFEATED"
const TRUE := "TRUE"
const FALSE := "FALSE"
const IF := "IF"
const ELSE := "ELSE"
const ELSEIF := "ELSEIF"
const DO := "DO"
const WHILE := "WHILE"
const BREAK := "BREAK"
const CONTINUE := "CONTINUE"
const SWITCH := "SWITCH"
const CASE := "CASE"
const DEFAULT := "DEFAULT"
const GLOBAL := "GLOBAL"
const LOCAL := "LOCAL"
const PORYSWITCH := "PORYSWITCH"
const CONST := "CONST"
const VALUE := "VALUE"
const MOVES := "MOVES"

const KEYWORDS := {
	"script": SCRIPT, "raw": RAW, "text": TEXT, "movement": MOVEMENT, "mart": MART,
	"mapscripts": MAPSCRIPTS, "format": FORMAT, "var": VAR, "flag": FLAG, "defeated": DEFEATED,
	"TRUE": TRUE, "FALSE": FALSE, "true": TRUE, "false": FALSE, "if": IF, "else": ELSE,
	"elif": ELSEIF, "do": DO, "while": WHILE, "break": BREAK, "continue": CONTINUE,
	"switch": SWITCH, "case": CASE, "default": DEFAULT, "global": GLOBAL, "local": LOCAL,
	"poryswitch": PORYSWITCH, "const": CONST, "value": VALUE, "moves": MOVES,
}


static func ident_type(ident: String) -> String:
	return KEYWORDS.get(ident, IDENT)


static func is_string_like(type: String) -> bool:
	return type == STRING or type == AUTOSTRING


static func make(type: String, literal: String, line: int, end_line: int = -1) -> Dictionary:
	return {"type": type, "literal": literal, "line": line, "end_line": line if end_line < 0 else end_line}
