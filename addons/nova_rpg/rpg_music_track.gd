@tool
class_name RpgMusicTrack
extends Resource
## Una música de mapa (RpgMap.music): el audio y dónde vuelve al acabar. Las de pokebw2 las crea
## tools/rpg/nds_sseq.py (introducción + bucle) con su loop_offset.

## El audio (.ogg).
@export var stream: AudioStream
## Segundo al que vuelve al acabar (el principio del bucle). Negativo = no se repite.
@export var loop_offset := 0.0
## Volumen propio (dB), sobre el del bus Music.
@export var volume_db := 0.0
## Nombre para mostrar (créditos, depuración).
@export var title := ""


## El stream preparado para repetirse desde loop_offset.
func prepared_stream() -> AudioStream:
	if stream == null:
		return null
	var s := stream
	if loop_offset >= 0.0:
		if s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
			(s as AudioStreamOggVorbis).loop_offset = loop_offset
		elif s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = true
			(s as AudioStreamMP3).loop_offset = loop_offset
		elif s is AudioStreamWAV:
			(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	return s
