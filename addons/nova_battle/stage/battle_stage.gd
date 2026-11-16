@tool
class_name BattleStage
extends Resource
## Escenario de combate: plantilla visual y sonora de un combate (individual, doble o triple).
## Reúne el fondo y los suelos (BattleBackdrop), la música y la cámara. Lo dibuja
## BattleStageView.
##
## Los escenarios del proyecto están en res://data/battle_stages/ (un .tres cada uno). Para
## crear uno: en el FileSystem, clic derecho > Create New > Resource > BattleStage, y en el
## inspector darle un Backdrop (nuevo o uno de res://data/battle_backdrops/) y una música. Se
## usa por su id (el nombre del archivo): BattleStage.load_id("mi_escenario").

const DIR := "res://data/battle_stages"

## Nombre visible (en el editor y en la vista previa).
@export var display_name := ""
## Fondo y suelos.
@export var backdrop: BattleBackdrop:
	set(v):
		if backdrop != null and backdrop.changed.is_connected(emit_changed):
			backdrop.changed.disconnect(emit_changed)
		backdrop = v
		if backdrop != null and not backdrop.changed.is_connected(emit_changed):
			backdrop.changed.connect(emit_changed)
		emit_changed()
## Música del combate (se repite en bucle).
@export var music: AudioStream
## Volumen de la música en dB.
@export_range(-40.0, 12.0, 0.5) var music_volume_db := 0.0

@export_group("Cámara")
## Cámara dinámica en este escenario. También se puede apagar en todo el proyecto con
## el ajuste nova_battle/camera/enabled (Project Settings) o BattleStageView.camera_enabled.
@export var camera_enabled := true
## Ajustes de la cámara (vacío = valores por defecto).
@export var camera: BattleCameraSettings


## Id del escenario: el nombre de su archivo sin extensión.
func get_id() -> String:
	return resource_path.get_file().get_basename()


## Ids de los escenarios del proyecto (res://data/battle_stages/*.tres), ordenados.
static func list_ids() -> PackedStringArray:
	var ids := PackedStringArray()
	for f in DirAccess.get_files_at(DIR):
		f = f.trim_suffix(".remap")   # en el juego exportado los .tres van como .tres.remap
		if (f.ends_with(".tres") or f.ends_with(".res")) and not ids.has(f.get_basename()):
			ids.append(f.get_basename())
	ids.sort()
	return ids


## Carga un escenario por id (null si no existe).
static func load_id(id: String) -> BattleStage:
	for ext in [".tres", ".res"]:
		var path: String = DIR.path_join(id + ext)
		if ResourceLoader.exists(path):
			return load(path) as BattleStage
	return null
