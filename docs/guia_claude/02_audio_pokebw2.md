# Audio de pokebw2: música y efectos de la DS a `.ogg`

pokebw2 no trae `.ogg`/`.mp3`: trae el audio **como lo tiene la DS**, en texto y WAV:

```
pokebw2/res/sound/
  sequences/bgm/<nombre>/sequence.s   la partitura (formato de texto de pokebw2: track_NN:, note, rest, call, jump…)
  sequences/bgm/<nombre>/data.json    {"bank": "BANK_MUS_WB_<NOMBRE>", "volume": 94, ...}
  sequences/se/<nombre>/…             igual para efectos (data.json puede ser un alias: "file": "SEQ_SE_OTRO")
  banks/mus/wb_<nombre>/data.json     instrumentos: "split" (región por tramo de notas) y "drums" (por tecla)
  wave_archives/<grupo>/wb_*/NNN.wav  las muestras (IMA ADPCM, que Godot no importa) con base_key y loop_start
```

Por eso hay **un sintetizador en Python** que toca la secuencia como el reproductor de la DS y lo
pasa a `.ogg` con ffmpeg. No hace falta ROM ni emulador.

## Herramientas

| Script | Para | Uso suelto |
|---|---|---|
| `tools/rpg/nds_sseq.py` | **Música (BGM)**: pistas, call/return/jump, tempo, volumen/expression en dB², pan, pitch bend, vibrato, envolvente ADSR a 192 Hz | `python3 tools/rpg/nds_sseq.py ../pokebw2/res/sound vs_norapoke salida.ogg` → imprime `loop_offset` |
| `tools/rpg/nds_sequence.py` | **Efectos (SE)**: notas con su muestra; sigue alias | `python3 tools/rpg/nds_sequence.py ../pokebw2/res/sound fld_19 salida.ogg` |
| `tools/rpg/build_weather_sounds.py` | Caso simple: convertir una muestra suelta a la nota de la secuencia (lluvia, truenos) | — |

Desde otro script se importan como en `build_encounters.py`:

```python
from nds_sseq import render as render_bgm
from nds_sequence import render as render_se
loop = render_bgm(snd, "vs_norapoke", ".../audio/bgm/battle/wild_b2w2.ogg")
render_se(snd, "fld_19", ".../audio/sfx/field/fishing_cast.ogg")
```

Tarda unos segundos por canción (Python puro). Necesita `ffmpeg` en el PATH.

**Fanfarrias (ME) y efectos con varias notas o pitch bend:** `nds_sseq.render(snd, nombre, salida,
"me" o "se", one_shot=True)` los toca enteros, sin buscar bucle. Saca el banco y las muestras del
propio nombre del banco (`BANK_ME_WB_LVUP` = `banks/me/wb_lvup`).

## El bucle de la música

`nds_sseq.render` saca **la introducción + una vuelta del bucle** (con las colas de las notas, así
empalma limpio) y devuelve en segundos dónde empieza el bucle. Ese número va al `RpgMusicTrack`:

```
[gd_resource type="Resource" script_class="RpgMusicTrack" format=3]
[ext_resource type="Script" path="res://addons/nova_rpg/rpg_music_track.gd" id="1"]
[ext_resource type="AudioStream" path="res://audio/bgm/battle/wild_b2w2.ogg" id="2"]
[resource]
script = ExtResource("1")
stream = ExtResource("2")
loop_offset = 12.3456
title = "Combate salvaje (pokebw2 SEQ_BGM_VS_NORAPOKE)"
```

`RpgMusicTrack.prepared_stream()` aplica el `loop_offset` al `AudioStreamOggVorbis`. **No pongas
`loop_offset` a mano**: sale del script.

`RpgMusic.play(track, tree, fade)` hace el fundido cruzado entre dos reproductores. En el commit
de encuentros se añadió el parámetro `fade` (`0.0` = de golpe), porque en B2W2 la música de
combate salvaje **entra de golpe al detectar el encuentro**, antes de la transición, y no al abrir
la escena de combate.

## Cómo encontrar el nombre correcto

1. Buscar qué constante usa el juego en el sitio que imitas:
   `grep -rn "SEQ_BGM_\|SEQ_SE_" ../pokebw2/src/ov036/enceff.c`
2. Pasar a carpeta: `SEQ_BGM_VS_NORAPOKE` → `sequences/bgm/vs_norapoke`; `SEQ_SE_FLD_19` →
   `sequences/se/fld_19`.
3. Escucharlo antes de integrarlo: generar a la scratchpad y abrirlo.

Músicas ya extraídas (para no repetirlas):

| Archivo en la plantilla | Secuencia | Script |
|---|---|---|
| `audio/bgm/field/nuvema_town.ogg` | `SEQ_BGM_T_01` | `build_town_assets.py` |
| `audio/bgm/field/route_1.ogg` | `SEQ_BGM_R_A` | `build_town_assets.py` |
| `audio/bgm/field/pokemon_center.ogg` | `SEQ_BGM_POKECEN` | `build_town_assets.py` |
| `audio/bgm/battle/wild_b2w2.ogg` | `SEQ_BGM_VS_NORAPOKE` | `build_encounters.py` |
| `audio/me/level_up.ogg` | `SEQ_ME_LVUP` (fanfarria) | `tools/battle/build_level_up_sounds.py` |
| `audio/sfx/battle/exp_gauge.ogg`, `exp_full.ogg` | `SEQ_SE_EXP`, `SEQ_SE_EXPMAX` | `tools/battle/build_level_up_sounds.py` |
| `audio/sfx/battle/effects/be_se_*.ogg` | `SEQ_SE_BE_SE_12/13` (características), `_017-020` (clima) | `tools/battle/build_bw2_effects.py` |
| `audio/bgm/battle/vs_trainer.ogg` | `SEQ_BGM_VS_TRAINER` | `build_battle_music.py` |
| `audio/bgm/battle/win_wild.ogg` | `SEQ_BGM_WIN1` | `build_battle_music.py` |
| `audio/bgm/battle/win_trainer.ogg` | `SEQ_BGM_WIN2` | `build_battle_music.py` |
| `audio/me/item.ogg`, `key_item.ogg` | `SEQ_ME_ITEM`, `SEQ_ME_KEYITEM` (fanfarria de objeto: `finditem`, `giveitem`) | `tools/rpg/build_shop_sounds.py` |
| `audio/sfx/ui/shop_buy.ogg` | `SEQ_SE_SYS_22` (pagar en la tienda; instrumento PSG) | `tools/rpg/build_shop_sounds.py` |
| `audio/sfx/ui/intro_open.ogg`, `intro_decide.ogg` | `SEQ_SE_OPEN2`, `SEQ_SE_DECIDE2` (elección de chico o chica) | `tools/rpg/build_gender_select.py` |
| `audio/sfx/field/door_*.ogg` | `SEQ_SE_FLD_20/21/22` | `build_town_assets.py` |
| `audio/sfx/field/fishing_cast.ogg` | `SEQ_SE_FLD_19` | `build_encounters.py` |
| `audio/sfx/weather/*.ogg` | `SEQ_SE_FLD_31/32/33/99` | `build_weather_sounds.py` |

Los **gritos** no salen de pokebw2: vienen de Essentials (`LA BASE DE SKY/Audio/SE/Cries`,
`<ESPECIE>.ogg` y `<ESPECIE>_faint.ogg`) y se copian a `audio/cries/<id>.ogg`.

## Instrumentos PSG

Algunos efectos (`BANK_SE_WB_SYS_22`…) usan instrumentos `"type": "psg"` (onda cuadrada con `duty`)
en vez de muestras. `nds_sseq.py` los toca con una onda cuadrada de 256 puntos y su ciclo de
trabajo (`psg_wave`); los de ruido (`"noise"`) aún no se tocan (la nota se salta).

## Problemas conocidos

- Si una nota suena desafinada, revisa `base_key` de la región del banco y el `bend_range`.
- Un SE con `data.json` → `"file": "SEQ_SE_X"` es un alias: se lee la secuencia de X con **su**
  banco (lo hace `nds_sequence.py`).
- Las muestras son IMA ADPCM: no se pueden importar directamente en Godot; siempre pasar por estos
  scripts o por ffmpeg.
