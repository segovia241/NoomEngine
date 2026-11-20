# Estaciones del año

Las estaciones de Black 2 / White 2 en el mapa: el mundo tiene una estación (primavera, verano,
otoño o invierno), los mapas exteriores cambian sus tiles con ella y, al cambiar, sale el cartel de
B2W2 («Spring», «Summer»…). Código en `addons/nova_rpg/season/` (`RpgSeason`, `RpgSeasonBanner`);
recursos de `tools/rpg/build_seasons.py` (de dónde salen: `docs/guia_claude/09_estaciones.md`).

## Cómo funciona en B2W2

| Qué | B2W2 (pokebw2) | Nova |
|---|---|---|
| Estación del reloj | `Season_GetRealTime` (`src/system/season.c`): `(mes - 1) % 4`. **Cambia cada mes**: enero, mayo y septiembre primavera; febrero, junio y octubre verano; marzo, julio y noviembre otoño; abril, agosto y diciembre invierno | `RpgSeason.real_time()` (modo por defecto) |
| Estación del mundo | `GameData_GetSeason`, guardada con la partida (`PlayerSave_SaveSeason`); una partida nueva empieza con la del reloj | `RpgSeason.current()`, en `PlayerData.flags["season"]` |
| Cuándo cambia | Solo al llegar **por un warp a un exterior** (`EventMapChange_LoadSeasons`, `AreaData_IsExterior`); andando por conexiones, en interiores o en un Centro no cambia. También con Cuerda Huida, Excavar y Teletransporte (`canChangeSeason`) | `RpgMap._season_on_warp_arrival()` (warps de puerta, felpudo y de script); mapas con `seasonal` y sin `environment = "indoor"` |
| Al cambiar | `CORE_RUN_CHECKS`: `Season_Set`, `TransformVsPokePartyBySeason` (Deerling y Sawsbuck) y `ShayminForm_CheckNight`; se carga el mapa ya con la estación nueva | `RpgSeason.set_current()`: guarda, cambia las formas y avisa (`RpgSeason.events().changed`); los mapas cambian sus tiles |
| Cartel | `EventSeasonBanner` (`src/ov035/event_season_banner.c`) en lugar del fundido de entrada (`EntranceEffect_ChainArrivalTransition`, `FIELD_TRANSITION_SEASON`); la salida es un fundido a negro | `RpgSeasonBanner` (abajo) |
| Varias estaciones pasadas | Enseña cada una por orden, desde la siguiente a la guardada (`Season_GetNext(prevSeason)`) hasta la nueva | Igual (`RpgSeason.chain`) |
| Al empezar el juego | `EventGameOpening`: pone la del reloj y enseña su cartel STANDALONE | Tipo `STANDALONE` disponible; la plantilla aún no lo enseña al empezar |
| Texturas del mapa | Cada zona exterior con estaciones (`AreaData_HasSeasons`: áreas 2..0x119) tiene 4 registros de área seguidos (`AreaData_Create(área + estación)`), cada uno con su juego de texturas 3D | Variantes de las texturas de los tilesets (`outside_autumn.png`…) |
| Encuentros | `EventData_LoadEncData(zona, estación)`: algunas zonas tienen tablas por estación (`res/field/encounters/route_6.json`…) | `RpgMap.season_encounter_tables` |
| Hierba que se mueve | `fldeff_grass.c`: `GRASS_TEXTURES[tipo][estación]` | No (Nova usa la hierba de pokeemerald) |
| Luz y horas del día | `rtc.c`: `LIGHT_CHANGE_HOURS` y `day_part` por estación (en invierno amanece a las 7, en verano a las 4); `field_light.c` | No (el día y noche de Nova va por shaders: `SHADERS.md`) |
| Música | `DecideZoneHeaderBGMID`: cada zona tiene una música por estación (casi siempre la misma) | No |
| Clima | `zone_weather.c`: el clima del calendario solo si la estación del mundo es la del reloj | No |
| Scripts | `Scrcmd_GameState_RTCGetSeason`, `Scrcmd_Fade_CallSeasonBanner`, entrenadores por estación (`sSeasonTrainers`) | `getseason`, `seasonbanner`, `setseason`, `resetseason` |
| Otros | Pokédex (hábitat por estación), Pokéwood, PWT, Avenida Unión, intercambios… | No |

## El cartel (RpgSeasonBanner)

Pantalla negra con el nombre de la estación (`graphics/ui/season_banner/<estación>.png`, 256×192,
el cartel de B2W2 compuesto desde sus tiles, paleta y pantalla). Estados del original: `INIT`,
`LOAD`, `FADE_IN`, `STAY`, `FADE_OUT`, `END`. Cada estado dura su tiempo **+ 1 fotograma** (el
original pasa de estado cuando `duration < timer`).

| Tipo | Entrada | Quieto | Salida | Velocidad | Saltar |
|---|---|---|---|---|---|
| Mapa (`FIELD`), última estación | 10 | 60 | 20: se funde con el mapa (mezcla alfa) | 30 fps | A |
| Mapa, estación intermedia | 10 | 30 | 10: a negro | 30 fps | A |
| `STANDALONE` (al empezar el juego) | 30 | 120 | 60: a negro | 60 fps | No |

**Velocidad:** el mapa de B2W2 va a 30 fps: `fieldmap.c` pone `GameData_Set30FPSMode` al abrir el
mapa y `GSYS_Update` (`src/system/game_system.c`) solo procesa los eventos uno de cada dos
fotogramas (`GameData_Is30FPSSkipFrame`); el cartel de mapa es un evento, así que sus fotogramas son
de 30 fps (entrada 1/3 s, quieto 2 s, salida 2/3 s). El `STANDALONE` corre sin mapa (60 fps). En
Nova el cartel avanza con `_physics_process` (60 ticks): uno de sus fotogramas cada 2 ticks en el
de mapa.

Una estación sola: 96 fotogramas (3,2 s). De primavera a otoño (pasa verano): 150 (5 s).

Saltar: con A el `STAY` acaba ya; el aviso se queda puesto, así que las estaciones que falten
también pasan sin esperar (como `cancelled` en el original).

## Configurar

**Project Settings** (`nova_rpg/season/...`):

| Propiedad | Qué |
|---|---|
| `mode` | 0 = por mes como B2W2 (por defecto); 1 = meteorológicas del hemisferio norte (primavera de marzo a mayo, verano de junio a agosto…); 2 = fija |
| `fixed` | La estación del modo fijo (0 primavera … 3 invierno) |
| `banner_dir` | Carpeta de los carteles (`spring.png`, `summer.png`, `autumn.png`, `winter.png`) |
| `override` / `show_banner` | Por defecto de los flags `season_override` y `season_banner` |

**Flags** (`GameFlags`, se guardan con la partida; menú DEBUG > Estación): `season_override`
(-1 = la del reloj; 0..3 forzada) y `season_banner` (enseñar el cartel al cambiar).

**En código:**
```gdscript
RpgSeason.calculator = func() -> int: return mi_estacion()   # manda sobre el modo
RpgSeason.force(RpgSeason.Season.WINTER)                    # como el menú DEBUG (-1 = la del reloj)
map.refresh_season(true)                                    # la pone ya, con cartel
RpgSeason.events().changed.connect(func(antes, ahora): ...) # avisos
RpgSeason.current()                                          # la del mundo (0..3)
```

**Tiles por estación.** Cada `TileMapLayer` del mapa (y de los mapas conectados) recibe una copia
de su `TileSet` con la textura de cada atlas cambiada por la de la estación; los tiles, sus datos
(`behavior`) y colisiones no cambian. La textura de la estación se busca así:
1. `RpgMap.season_textures` del mapa: `{"res://.../mi_tileset.png": [primavera, verano, otoño, invierno]}`
   (Texture2D o ruta; vacío = la original).
2. `RpgSeason.texture_variants` (lo mismo, para todo el juego).
3. Por el nombre: `mi_tileset.png` → `mi_tileset_spring.png`, `_summer`, `_autumn`, `_winter`.
4. Si no hay, la original (por eso el verano de la plantilla no tiene archivo: su dibujo ya es de
   verano).

Así un juego pone sus propias variantes dejando los PNG al lado del tileset, sin tocar nada más.
Las variantes deben tener el mismo tamaño que la original.

**Por mapa** (`RpgMap`, grupo «Estación»): `seasonal` (si cambia con la estación; los `indoor` nunca),
`season_textures` y `season_encounter_tables` (una `EncounterTable` por estación; null = la del mapa).
Señal `season_changed(antes, ahora)`.

**Deerling y Sawsbuck:** `RpgSeason.set_current` les pone la forma de la estación
(`Deerling`, `Deerling-Summer`, `-Autumn`, `-Winter`, las formas cosméticas de Showdown), como
`TransformVsPokePartyBySeason`. No se registran en la Pokédex (el original sí).

## Scripts

| Comando | Qué hace |
|---|---|
| `getseason(VAR)` | La estación del mundo en la var (0 primavera … 3 invierno; `Scrcmd_GameState_RTCGetSeason`) |
| `setseason(SEASON_X)` | La fuerza y la pone ya, sin cartel (`SEASON_SPRING`, `SEASON_SUMMER`, `SEASON_AUTUMN`, `SEASON_WINTER`) |
| `resetseason` | Vuelve a la del reloj |
| `seasonbanner` | Enseña el cartel de la estación actual y espera (`Scrcmd_Fade_CallSeasonBanner`) |

## Prueba

`tests/test_seasons.gd` (sonda `tests/data/seasons_probe.gd.txt`): cálculo por mes y modos,
forzar, gráficos, tiles del pueblo, la Ruta 1 y el mapa conectado, el cartel con sus tiempos, la
cadena de intermedias, los fundidos y el salto, la llegada por un warp, interiores, formas,
encuentros, comandos, menú DEBUG y guardado.
