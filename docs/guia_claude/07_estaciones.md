# Estaciones del año: de dónde sale cada cosa

Uso y configuración: [`docs/SEASONS.md`](../SEASONS.md). Aquí, el proceso: qué se leyó en pokebw2,
cómo se sacan los recursos y las trampas.

## El código de B2W2 que se portó

| Archivo de pokebw2 | Qué | En Nova |
|---|---|---|
| `src/system/season.c`, `include/system/season.h` | `Season_GetRealTime` = `(mes - 1) % 4`, `Season_GetNext/Previous`, `GameData_GetSeasons` (estación guardada frente a la del reloj; `forceSeasonSync` la congela al jugar en red) | `RpgSeason` |
| `src/system/game_data.c` | `gameData->season`: al crear la partida, la del reloj; se guarda (`PlayerSave_SaveSeason`) | `PlayerData.flags["season"]` |
| `src/ov035/event_mapchange.c` | `EventMapChange_LoadSeasons` (solo si el área de destino `AreaData_IsExterior`), `CORE_RUN_CHECKS` (`Season_Set`, `TransformVsPokePartyBySeason`, `ShayminForm_CheckNight`), `canChangeSeason` (warps, Cuerda Huida, Excavar: sí; Teletransporte de placas, Entralink: no), `EventGameOpening` (cartel STANDALONE al empezar) | `RpgMap._season_on_warp_arrival` |
| `src/ov036/event_entrance_effect.c`, `entrance_camera.c` | Con cambio de estación, la salida es un fundido a negro y la llegada el cartel (`FIELD_TRANSITION_SEASON`) | `show_season_banner` + las tareas de llegada esperan |
| `src/ov036/field_transition.c` | `EventGameTransition_SeasonBanner_Create`; `FIELD_TRANSITION_SEASON` solo funde la pantalla de abajo | — |
| `src/ov036/scrcmd_fade.c` | `Scrcmd_Fade_CallSeasonBanner`: el cartel de la estación actual (start = end) | `seasonbanner` |
| `src/ov035/event_season_banner.c` | El cartel: estados, tiempos, fundidos, salto con A | `RpgSeasonBanner` |
| `src/ov036/fieldmap.c`, `src/system/game_system.c` | 30 fps del mapa: `GameData_Set30FPSMode(TRUE)` al acabar de abrir el mapa; `GSYS_Update` no corre los eventos en los fotogramas de salto. `GCTX_HIDChangeFPS(30)` solo cambia la lectura de botones | El cartel de mapa avanza cada 2 ticks |
| `src/ov012/season_form.c` | `TransformVsPokePartyBySeason`: forma 0..3 de Deerling y Sawsbuck | `RpgSeason.transform_party` |
| `src/system/area_data.c` | `AreaData_HasSeasons` (áreas 2..0x119), `AreaData_Create(área + estación)` | `RpgMap.seasonal` |
| `src/ov036/field_encount.c`, `fieldmap.c` | `EventData_LoadEncData(zona, estación)` | `season_encounter_tables` |
| `src/ov012/scrcmd_game_state.c` | `Scrcmd_GameState_RTCGetSeason` | `getseason` |

**30 o 60 fps.** El cartel de mapa (`SEASON_BANNER_TYPE_FIELD`) se crea desde el evento de llegada,
con el mapa ya abierto (el `FieldRoutine` que pone `GameData_Set30FPSMode(TRUE)` ya ha corrido), así
que va a 30 fps. El STANDALONE de `EventGameOpening` corre antes de abrir el mapa: 60 fps.

**Tiempos exactos.** `EventSeasonBanner_Callback` hace `timer++` y luego mira `duration < timer`,
así que cada estado dura `duration + 1` fotogramas; `INIT`, `LOAD` y `END` duran 1. El aviso de A
(`cancelled`) se pone en cualquier estado del tipo FIELD y no se borra.

**Lo que no se portó** (y por qué): luz por estación (`rtc.c` `LIGHT_CHANGE_HOURS`, `field_light.c`:
Nova hace el día y noche con shaders, `SHADERS.md`), música por estación (`DecideZoneHeaderBGMID`:
las zonas de la plantilla tienen una sola), hierba que se mueve por estación (`fldeff_grass.c`:
Nova usa la de pokeemerald), clima del calendario (`zone_weather.c`), Shaymin, Pokédex, Pokéwood,
PWT, Avenida Unión, el sincronizado en red (`forceSeasonSync`), Cuerda Huida/Excavar (Nova aún no
los tiene como warp) y el cartel STANDALONE al empezar una partida (existe el tipo; falta llamarlo
desde la pantalla de título o la partida nueva).

## Los recursos: `tools/rpg/build_seasons.py`

```bash
python3 tools/rpg/build_seasons.py            # ../pokebw2 por defecto (o la ruta como argumento)
godot --headless --editor --path . --script res://tools/battle/build_template.gd
```

### Carteles

`res/graphics/season_banner/` (`ARCID_SEASON_BANNER`; `EventSeasonBanner_LoadGraphics`): por
estación, paleta + hoja de tiles + pantalla (`00.pal 01.png 02.nscr` primavera, `03-05` verano,
`06-08` otoño, `09-11` invierno). Se pintan con `nitro_screen.render(..., opaque_index0=True)` y se
recorta a 256×192 (la pantalla 256×256 de la DS enseña las 24 primeras filas de tiles). El fondo es
el color 1 de la paleta (negro opaco), no el 0: el cartel tapa el mapa. Salen en
`graphics/ui/season_banner/{spring,summer,autumn,winter}.png`.

### Tilesets por estación

Los mapas de B2W2 son 3D: no hay tilesets 2D por estación en pokebw2. Los tilesets 2D de la
plantilla son de fans al estilo de BW: `graphics/tilesets/unova/outside.png` (el `Outside.png` que
dejó el usuario en la carpeta de arriba; `build_town_assets.py`) y
`graphics/tilesets/emerald/Outside.png` (el Outside de PokeDestiny). Ninguno tiene versiones por
estación en ninguna de las fuentes (se buscó en `LA BASE DE SKY`, `PokemonGodotPersonal-main`,
`PokeDestiny`).

Lo que sí tiene pokebw2 son las texturas de cada estación: `res/field/maps/textures/<juego>/`, con
los mismos nombres de textura en los cuatro juegos de un sitio (`grass01ax.png`, `ki02ax.png`,
`kisetu_hana.png`, `kisetu_yuki.png`…). El script aprende de ahí cómo cambia cada color de verano a
cada estación (píxel a píxel entre texturas del mismo nombre y tamaño; solo los de vegetación:
tono de 61° a 191° con algo de saturación) y lo aplica a los píxeles de vegetación del tileset:
1. Para cada color del tileset, los 6 colores de verano más cercanos del corpus, con su cambio medio
   ponderado por cercanía y por cuántas veces sale.
2. Si no hay ninguno cerca (más de 40 de distancia RGB, del todo a partir de 90), el cambio medio
   por franja de tono (giro de tono, factor de saturación y de brillo; `hue_bins`).
3. Caminos, arena (tono 45°-55°), agua, tejados y paredes no se tocan.

Juegos de texturas usados (`TEXTURE_GROUPS`): Ruta 1 (`shared_dansa01a_2..5`) y Ciudad Virbank
(`aspertia_city`, `shared_dansa01a_180..182`), en orden primavera, verano, otoño, invierno.

**Trampa: qué juego es cada estación.** Los JSON de `res/field/areas/` (p. ej. `route_1.json`,
`route_1_summer.json`…) asignan los juegos de forma que no cuadra con su contenido: `route_1.json`
(primavera) nombra `SHARED_DANSA01A_3`, que tiene la hierba turquesa del verano, y
`route_1_summer.json` nombra `_5`, que es el único con nieve (`kisetu_yuki.png`). Se comprobó con
las texturas de la hierba que se mueve, que el código elige por estación (`fldeff_grass.c`,
`GRASS_TEXTURES[0] = {1, 2, 3, 4}`: `res/field/effects/field_effect/001..004/kusaeff.*.png`
primavera verde, verano turquesa, otoño amarillo, invierno apagado): el orden bueno es el de los
identificadores consecutivos de los juegos (`_2` primavera con flores rosas, `_3` verano turquesa,
`_4` otoño naranja, `_5` invierno con nieve). Para Virbank, `aspertia_city` (flores rosas) es la
primavera y `_180`, `_181`, `_182` verano, otoño e invierno. Si se añaden grupos, comprobarlo así
(montaje de `kisetu_hana`, `kisetu_yuki`, `grass01ax` de los cuatro).

**La estación del dibujo.** Los dos tilesets tienen la hierba turquesa (tono ~150°, saturación ~0,4)
de la textura del suelo de verano de B2W2 (`grass01ax` de verano: 150°, 0,37; la de primavera es
verde, ~100°; la de otoño amarilla, ~60°; la de invierno, verde apagado ~90°, 0,30). Por eso son
`summer` en `TILESETS` y no se escribe `_summer.png` (RpgSeason usa la original). El script también
la adivina (`guess_season`) e imprime la comparación; con el Outside de PokeDestiny la adivinanza
falla (sus colores más usados son de árboles oscuros), por eso va fijada a mano.

**Resultado** (comprobado componiendo las capas de tiles del pueblo y de la Ruta 1 en cada
estación): el suelo de hierba pasa de turquesa (verano, el dibujo) a verde amarillento en primavera,
amarillo en otoño y verde grisáceo pálido en invierno; los árboles de la Ruta 1 (tileset de Unova)
pasan a verde en primavera, oliva en otoño y verde menta claro en invierno; los árboles del pueblo
(tileset de PokeDestiny, verdes oscuros) apenas cambian salvo un tono oliva en otoño. Caminos,
casas, agua y vallas quedan igual. No hay nieve dibujada (B2W2 la pone con texturas aparte,
`kisetu_yuki`, en sitios concretos) ni árboles naranjas del todo (los verdes de los árboles de los
tilesets de fans no se parecen a los turquesa de B2W2 y usan el cambio por tono).

### Otros juegos

Un fangame pone sus variantes dejando `mi_tileset_spring.png`, `_summer`, `_autumn`, `_winter` al
lado de `mi_tileset.png` (las que falten usan la original), o con `RpgMap.season_textures` /
`RpgSeason.texture_variants`. Para generar variantes de otro tileset con este método: añadirlo a
`TILESETS` con la estación de su dibujo.

## Prueba

```bash
godot --headless --path . res://tests/test_seasons.tscn 2>&1 | grep -E "FAIL|RESULTADO"
```
