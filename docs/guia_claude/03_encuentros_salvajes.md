# Encuentros salvajes: cómo se hicieron y cómo modificarlos

Commit `6fd0a808` («Encuentros salvajes de Black 2 / White 2: hierba, hierba oscura, fenómenos,
surf y pesca»), rama `claude-wild-encounters`. Documentación funcional: `docs/WILD_ENCOUNTERS.md`.

## 1. Qué se portó de pokebw2 (lógica)

| C de pokebw2 | GDScript de Nova | Qué hace |
|---|---|---|
| `src/ov036/field_encount.c` (`EncSys_UpdateEncountRate`, `EncSys_CheckRNGEncounter`, `ENCOUNT_RATE_CONFIGS`) | `addons/nova_rpg/encounters/rpg_encounters.gd` (`on_step`, `_update_rate`, `_check_rng`, `RATE_CONFIGS`) | Probabilidad que sube al andar y vuelve a 0 al cambiar de terreno o tras un combate |
| `src/ov036/enc_pokeset.c` | `encounter_table.gd` (`pick`, `ODDS_12`, `ODDS_SURF`, `ODDS_FISHING`) y `rpg_encounters.gd` (`_encounter`, repelente, `DOUBLE_CHANCE = 40`) | Qué especie y nivel sale; dobles en hierba oscura |
| `src/ov036/effect_encount.c` | `rpg_encounters.gd` (`_update_phenomenon`, `PHENOMENON_STEPS = 20`, `PHENOMENON_CHANCE = 10`, `SEARCH_AREAS`, `place_spot`) | Hierba que se mueve / agua que burbujea |
| `src/ov033/event_fishing.c` | `addons/nova_rpg/encounters/rpg_fishing.gd` (una `RpgTask`) | Caña, espera, «!», 30 fotogramas para pulsar A |
| `src/ov036/enceff.c` | ya existía `EncounterEffects` (`tools/rpg/build_encounter_effects.py`) | Transición por zona + música `SEQ_BGM_VS_NORAPOKE` |

Regla seguida: **los números salen del C** (tablas, porcentajes, fotogramas). Si cambias algo,
cita en el comentario de qué función/constante de pokebw2 viene.

## 2. Qué se extrajo (recursos) — `tools/rpg/build_encounters.py`

```
pokebw2/res/field/encounters/route_20.json ─┐
pokebw2/res/field/encounters/route_19.json ─┼─► data/encounters/route_1.tres, pueblo_prueba.tres (EncounterTable)
pokebw2/res/field/encounters/aspertia_city.json ┘
pokebw2/res/sound/sequences/bgm/vs_norapoke ─► audio/bgm/battle/wild_b2w2.ogg + data/music/battle_wild.tres
pokebw2/res/sound/sequences/se/fld_19 ──────► audio/sfx/field/fishing_cast.ogg
pokeemerald/graphics/object_events/pics/people/brendan/fishing.png ─► graphics/characters/brendan/fishing.png
pokeemerald/graphics/field_effects/pics/emotion_exclamation.png ───► graphics/field_effects/emotion_exclamation.png
especies de las tablas:
  PokemonGodotPersonal animatedPokemonSprites ─► graphics/pokemon/animated/<id>/   (import_animated_sprites.py --species)
  (mismo + pokebw2 hembras) ───────────────────► graphics/pokemon/overworld/<id>/  (import_overworld_sprites.py)
  LA BASE DE SKY/Audio/SE/Cries ───────────────► audio/cries/<id>[_faint].ogg
```

Detalles del paso de JSON a `.tres`:
- Cada zona tiene estaciones (`spring`, `summer`…); **se toma la primera**. Las claves `$…` se ignoran.
- Si un tipo es un diccionario `{"black2": [...], "white2": [...]}` se toma **Black 2**.
- Hueco: `["SPECIES_PIDOVE", min, max(, forma)]` → `{"species": "pidove", "min", "max"}`. El id
  es el de Showdown (minúscula, sin `_`). Formas con id propio en `FORMS`
  (`("basculin", 1) → "basculinbluestriped"`).
- `rates[tipo]` se copia de la zona; si el tipo no tiene ninguna especie, se pone a 0.
- Los PNG de pokeemerald son indexados: el índice 0 es el fondo → `index0_transparent()`. Para
  leerlos hubo que ampliar `png_rgba.py` a PNG con paleta de 1/2/4 bits.

Por qué Ruta 20: es **la primera ruta de B2W2** (niveles 2–4, hierba oscura 9–11), así que encaja
con la Ruta 1 de la plantilla. El pueblo usa la hierba de la Ruta 19 y el agua de Aspertia porque
su zona de pruebas tiene hierba y un estanque.

## 3. Integración en el motor

- `RpgMap` (`addons/nova_rpg/rpg_map.gd`):
  - `@export var encounter_table: EncounterTable`, `@export var wild_encounters := true`;
  - `var encounters: RpgEncounters` (se crea en `_finish_setup` si hay jugador);
  - `signal wild_encounter(info)`;
  - `step()` llama a `try_wild_encounter(input)` después de `try_warp`;
  - `begin_wild_encounter(info)` congela mapa y jugador y emite la señal (**sin oyentes, no pasa nada**);
  - `start_fishing()` comprueba agua delante (`MetatileBehavior_IsSurfableWaterOrUnderwater`) y
    añade `RpgFishing`.
- `RpgTask.keeps_controls`: nuevo; mientras la pesca muestra mensajes, cerrarlos no devuelve el
  control al jugador.
- `RpgMusic.play(track, tree, fade)`: nuevo `fade` (0 = de golpe).
- Plantilla `scripts/maps/map_test.gd`:
  - `_on_wild_encounter(info)`: guarda jugador, fija `GameState.battle_stage_id`, pone
    `battle_wild.tres` de golpe, instancia `battle_scene`, crea los sets con
    `PartyPokemon.create(...).to_showdown_set()`, dobles → `gen9randomdoublesbattle`,
    `battle.use_encounter_music()`, `begin_loading()` y `EncounterTransition.play_into_scene`.
  - `_on_field_item`: `field_hook` con `oldrod/goodrod/superrod` → `start_fishing()`.
- `scripts/battle/battle_scene.gd`: `use_encounter_music()` apaga el `autoplay_music` del escenario.
- Textos nuevos (`FISHING_*`) en `translations/nova.csv`.

## 4. El mapa: hierba alta y hierba oscura

`Outside.png` (tileset de la Ruta 1) **no trae hierba alta**. Solución en `tools/rpg/town_builder.gd`:
- una capa nueva `Grass` de 16 px con el tileset de pokeemerald `data/tilesets/emerald.tres`,
  tile `TALL_GRASS = (1, 1)` (comportamiento `MB_TALL_GRASS`);
- la hierba oscura es el **mismo tile como alternativa 1**, con `modulate` más oscuro y
  `custom_data "behavior" = MB_LONG_GRASS` (`_emerald_with_dark_grass`);
- `layer_priorities` pasa a `[3, 3, 2, 1]`;
- `emerald.tres` se añadió a `OUTPUTS` de `build_town_maps.gd` para copiarlo a la plantilla.

`RpgEncounters.kind_at(casilla)` decide el tipo por ese comportamiento: `MB_TALL_GRASS` → `grass`,
`MB_LONG_GRASS` → `dark_grass`, agua surfeable y el jugador surfeando → `surf`.

## 5. Pruebas

`tests/test_wild_encounters.tscn` (añadida a `tests/run_all.sh`) crea un proyecto desde la
plantilla y ejecuta `tests/data/wild_encounters_probe.gd.txt` dentro: probabilidades, hierba,
hierba oscura con dobles, repelente, fenómenos, surf, pesca (a tiempo, pronto, burbujeante) y un
combate real con música y transición.

## 6. Orden exacto para rehacerlo o cambiarlo

```bash
cd ~/Documents/GitHub/NoomEngine
python3 tools/rpg/build_encounters.py                                         # 1. datos y recursos
godot --headless --editor --path . --script res://tools/rpg/build_town_maps.gd  # 2. solo si cambian los mapas
godot --headless --editor --path . --script res://tools/battle/build_template.gd # 3. plantilla
godot --headless --path . res://tests/test_wild_encounters.tscn 2>&1 | grep -E "FAIL|RESULTADO"  # 4. prueba
```

`build_town_maps.gd` ya regenera la plantilla al final; si solo tocas código de `addons/` basta con
el paso 3.

## 7. Recetas de modificación

**Cambiar qué Pokémon salen en un mapa existente** → editar `TABLES` en
`tools/rpg/build_encounters.py` (qué zona de pokebw2 usa cada tipo), relanzar pasos 1, 3, 4.
`ls ../pokebw2/res/field/encounters` lista las zonas disponibles.

**Tabla para un mapa nuevo**:
1. Añadir una entrada a `TABLES` (`"mi_mapa": {"title": ..., "from": {tipo: zona}}`).
2. Paso 1 → genera `data/encounters/mi_mapa.tres` y trae sprites/gritos de sus especies.
3. Asignarla al mapa: si el mapa lo genera `town_builder.gd`, con
   `root.set("encounter_table", load("res://data/encounters/mi_mapa.tres"))`; si es un mapa del
   usuario, en el inspector (`RpgMap.encounter_table`).
4. El mapa necesita casillas con `MB_TALL_GRASS` / `MB_LONG_GRASS` / agua para que haya encuentros.

**Especie nueva con forma** (como Basculin) → añadir `(especie, n_forma): "id_showdown"` a `FORMS`.
Si falta un grito, el nombre en Essentials es distinto: revisar `species_assets()`.

**Cambiar la música de combate salvaje** → en `resources()` cambiar `"vs_norapoke"` por otra
secuencia (ver [02_audio_pokebw2.md](02_audio_pokebw2.md)); el `.tres` se reescribe con su
`loop_offset`. Las de líder/entrenador usarían otro `RpgMusicTrack` y otro oyente.

**Ajustar probabilidades** → no tocar los `.tres`: cambiar `RATE_CONFIGS`, `DOUBLE_CHANCE`,
`PHENOMENON_*` en `rpg_encounters.gd` o los `ODDS_*` en `encounter_table.gd`, y explicar en el
comentario por qué se separa de B2W2.

**Desactivar encuentros en un mapa** → `wild_encounters = false` (la pesca y los fenómenos siguen).
Fenómenos: `encounters.phenomena = false`.

**Combate distinto al encontrar** (otra escena, otro formato) → todo está en
`map_test.gd::_on_wild_encounter`; el motor solo emite `wild_encounter(info)`.

## 8. Cosas que costaron / trampas

- La música de combate **debe empezar en el encuentro**, no en la escena de combate: por eso
  `RpgMusic.play(..., 0.0)` + `battle.use_encounter_music()` antes de añadir la escena al árbol.
  Si se olvida, suenan dos músicas o la de combate se reinicia.
- Cerrar un mensaje devolvía el control al jugador en mitad de la pesca → `RpgTask.keeps_controls`.
- `ResourceLoader.load_threaded_get` falla si la escena no se pidió antes → `_battle_scene()`
  comprueba el estado y cae a `load()`.
- Los PNG de pokeemerald vienen con paleta de 4 bits → `png_rgba.py` solo leía 8 bits.
- `_templates/nova_template.novatpl` crece mucho (≈33 MB) con sprites animados; importa solo las
  especies que usan las tablas (`--species`), nunca `--all`.
- Los mapas son generados: si editas `route_1.tscn` a mano, `build_town_maps.gd` lo pisa.
