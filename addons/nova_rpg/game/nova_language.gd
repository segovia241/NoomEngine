class_name NovaLanguage
extends RefCounted
## Idioma del juego. Los textos están en res://translations/nova.csv (columnas keys, es, en: se
## añaden idiomas con más columnas) y se usan con tr("CLAVE"); Godot importa el CSV solo y
## ensure() carga los .translation que salen (todos los de res://translations/).
## El idioma se guarda con la partida (PlayerData.flags["setting:language"]); si no, el de la
## propiedad del proyecto nova_rpg/language (por defecto, español).
##   NovaLanguage.set_language("en")
##   NovaLanguage.current()   # "es"

const SETTING := "nova_rpg/language"
const FLAG := "setting:language"
## Idiomas con columna en el CSV, con su nombre para los menús.
const LOCALES := {"es": "Español", "en": "English"}
const DIR := "res://translations"

static var _applied := false
static var _loaded := false


## Carga las traducciones de res://translations/ (las que genera Godot al importar el CSV).
static func load_translations() -> void:
	if _loaded:
		return
	_loaded = true
	if not DirAccess.dir_exists_absolute(DIR):
		return
	for f in DirAccess.get_files_at(DIR):
		var file := f.trim_suffix(".remap")
		if file.ends_with(".translation"):
			var t: Variant = load(DIR.path_join(file))
			if t is Translation and not TranslationServer.get_loaded_locales().has((t as Translation).locale):
				TranslationServer.add_translation(t)


## El de Opciones (GameSettings «language») si se eligió; si no, el de la partida o el del proyecto.
static func current() -> String:
	var chosen := String(GameSettings.value("language"))
	if chosen != "":
		return chosen
	var pd := PlayerData.current
	if pd != null and pd.flags.has(FLAG):
		return String(pd.flags[FLAG])
	return String(ProjectSettings.get_setting(SETTING, "es"))


## Pone el idioma de la partida (o el del proyecto).
static func apply() -> void:
	load_translations()
	_applied = true
	TranslationServer.set_locale(current())


## Lo pone la primera vez que se llama.
static func ensure() -> void:
	if not _applied:
		apply()


static func set_language(code: String) -> void:
	load_translations()
	if PlayerData.current != null:
		PlayerData.current.flags[FLAG] = code
	GameSettings.set_value("language", code, false)
	TranslationServer.set_locale(code)
	_applied = true
