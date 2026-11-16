class_name GameState
extends RefCounted
## Estado que sobrevive al cambiar de escena (mapa -> combate -> mapa): dónde estaba el
## jugador para volver al mismo sitio, mirando a la misma dirección.

static var return_scene: String = ""
static var return_coords: Vector2i = Vector2i.ZERO
static var return_facing: int = 0
static var return_flags: int = 0
## Escenario del próximo combate (id en res://data/battle_stages/; "" = el de la escena).
static var battle_stage_id: String = ""


## Guarda la posición del jugador del mapa actual.
static func save_player(map: RpgMap) -> void:
	return_scene = map.scene_file_path
	return_coords = map.player.current_coords
	return_facing = map.player.facing_direction
	return_flags = map.player.flags


## Si se vuelve a este mapa, deja al jugador donde estaba. Devuelve true si lo hizo.
static func restore_player(map: RpgMap) -> bool:
	if return_scene.is_empty() or return_scene != map.scene_file_path:
		return false
	var p := map.player
	p.move_to_map_coords(return_coords.x, return_coords.y)
	p.object_event_turn(return_facing)
	p.trigger_ground_effects_on_move = true
	if return_flags & RpgConst.PLAYER_AVATAR_FLAG_SURFING:
		p.set_transition_flags(PlayerAvatar.TRANS_SURFING)
	elif return_flags & (RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE | RpgConst.PLAYER_AVATAR_FLAG_ACRO_BIKE):
		p.set_transition_flags(PlayerAvatar.TRANS_MACH_BIKE if return_flags & RpgConst.PLAYER_AVATAR_FLAG_MACH_BIKE else PlayerAvatar.TRANS_ACRO_BIKE)
	return_scene = ""
	return true


## Escena a la que vuelve un combate al terminar.
static func back_scene() -> String:
	return return_scene
