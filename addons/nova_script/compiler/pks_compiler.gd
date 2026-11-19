class_name PksCompiler
extends RefCounted
## Compilador de scripts .pks (el lenguaje de Poryscript, con su misma sintaxis): .pks -> el
## ensamblador de scripts de pokeemerald (.inc), con el mismo texto que saca Poryscript. Lo une
## todo como su main.go: PksLexer -> PksParser -> PksEmitter.
##
##   var r := PksCompiler.compile(texto)                 # {"ok", "output", "error"}
##   var r := PksCompiler.compile(texto, {"optimize": false, "line_markers": true, "path": "x.pks"})
##
## Opciones (las de la línea de comandos de Poryscript):
##   optimize       true      (-optimize) ordena los trozos para ahorrar goto
##   line_markers   false     (-lm) añade # N "archivo" (hace falta "path")
##   path           ""        el archivo, para los marcadores de línea
##   command_config  {...}    (-cc) comandos autovar; por defecto, command_config.json del addon
##   font_config    PksFontConfig o ruta (-fc); por defecto, font_config.json del addon
##   font_id        ""        (-f) fuente por defecto de format()
##   max_line_length 0        (-l) ancho de línea por defecto de format()
##   switches       {}        (-s) los de poryswitch: {"GAME_VERSION": "B2"}

const ADDON_DIR := "res://addons/nova_script"
const COMMAND_CONFIG := ADDON_DIR + "/config/command_config.json"
const FONT_CONFIG := ADDON_DIR + "/config/font_config.json"

static var _default_command_config: Variant = null
static var _default_fonts: PksFontConfig


static func default_command_config() -> Dictionary:
	if _default_command_config == null:
		_default_command_config = {}
		if FileAccess.file_exists(COMMAND_CONFIG):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(COMMAND_CONFIG))
			if d is Dictionary:
				_default_command_config = d
	return _default_command_config


static func default_fonts() -> PksFontConfig:
	if _default_fonts == null:
		_default_fonts = PksFontConfig.load_file(FONT_CONFIG)
	return _default_fonts


static func compile(source: String, options: Dictionary = {}) -> Dictionary:
	var fonts: Variant = options.get("font_config", null)
	if fonts is String:
		fonts = PksFontConfig.load_file(fonts)
	elif fonts == null:
		fonts = default_fonts()
	var cc: Dictionary = options.get("command_config", default_command_config())
	var parser := PksParser.new(PksLexer.new(source), cc, fonts, String(options.get("font_id", "")),
		int(options.get("max_line_length", 0)), options.get("switches", {}))
	var program := parser.parse_program()
	if program == null:
		return {"ok": false, "output": "", "error": parser.error}
	var emitter := PksEmitter.new(program, bool(options.get("optimize", true)),
		bool(options.get("line_markers", false)), String(options.get("path", "")))
	var out := emitter.emit()
	if not emitter.error.is_empty():
		return {"ok": false, "output": "", "error": emitter.error}
	return {"ok": true, "output": out, "error": ""}
