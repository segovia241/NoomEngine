# Tilesets y mapas de pokeemerald en Nova

Cómo funciona `tools/emerald/convert_emerald_tileset.py` (uso: [`docs/CONVERTIR_EMERALD.md`](../CONVERTIR_EMERALD.md)),
el formato de pokeemerald del que lee, cómo lo traduce al de Nova y las trampas encontradas.

## Archivos de pokeemerald que se leen

| Archivo | Formato |
|---|---|
| `data/tilesets/<primary\|secondary>/<n>/tiles.png` | Tiles de 8x8 en PNG **indexado** (4 bpp casi siempre). El PNG trae una paleta propia que **no** es la del juego: solo valen los índices 0..15 |
| `.../palettes/00.pal … 15.pal` | JASC-PAL (`JASC-PAL`, `0100`, `16`, 16 líneas `r g b` de 8 bits) |
| `.../metatiles.bin` | 16 bytes por metatile: 8 entradas u16 LE. Las 4 primeras son la capa de abajo y las 4 últimas la de arriba, en orden arriba-izq., arriba-der., abajo-izq., abajo-der. Entrada: bits 0-9 tile, 10 volteo H, 11 volteo V, 12-15 paleta |
| `.../metatile_attributes.bin` | u16 por metatile: bits 0-7 comportamiento (`MB_*`), bits 12-15 tipo de capa (0 NORMAL, 1 COVERED, 2 SPLIT) (`include/global.fieldmap.h`) |
| `src/tileset_anims.c` + `.../anim/<x>/<n>.png` | Animaciones de tiles: cada pocos ticks se copian los tiles de un fotograma encima de unos tiles de VRAM |
| `src/data/tilesets/headers.h` | Qué callback de animación (`InitTilesetAnim_*`) tiene cada tileset |
| `src/field_door.c`, `graphics/door_anims/*.png` | Animaciones de puerta (`sDoorAnimGraphicsTable`: metatile, sonido, tamaño, tiles, paletas por tile) |
| `include/constants/metatile_labels.h` | Nombres de metatiles (`METATILE_General_Door_PokeCenter 0x061`) |
| `data/layouts/layouts.json` | Cada layout: tamaño, par de tilesets, rutas de `map.bin` y `border.bin` |
| `data/layouts/<L>/map.bin` | u16 LE por bloque, por filas: bits 0-9 metatile, 10-11 colisión, 12-15 elevación |
| `data/layouts/<L>/border.bin` | Siempre 2x2 bloques en Esmeralda |
| `data/maps/<M>/map.json` | Eventos: `warp_events`, `bg_events`, `object_events`, `connections` |

## Primario y secundario

El juego carga el primario en los tiles 0..511 de VRAM y el secundario en 512..1023; las paletas
0..5 son del primario y 6..12 del secundario (cada tileset trae 16 `.pal`, pero solo se usan esas);
los metatiles 0..511 son del primario y 512.. del secundario (`include/fieldmap.h`:
`NUM_TILES_IN_PRIMARY`, `NUM_PALS_IN_PRIMARY`, `NUM_METATILES_IN_PRIMARY`). Por eso **se convierte
siempre un par**: un metatile primario puede usar paletas del secundario y al revés, y el mismo
primario se ve distinto con otro secundario. El nombre del par es `<primario>_<secundario>`.

## Del GBA a las capas de Nova

`DrawMetatile` (`src/field_camera.c`) reparte las dos capas de cada metatile entre los tres fondos:

| Tipo | BG3 (abajo) | BG2 (medio) | BG1 (arriba, tapa a los personajes) |
|---|---|---|---|
| NORMAL | tile 0x3014 («basura») | capa de abajo | capa de arriba |
| COVERED | capa de abajo | capa de arriba | — |
| SPLIT | capa de abajo | — | capa de arriba |

`RpgMap` tiene las mismas tres capas con las prioridades del GBA (`DEFAULT_LAYER_PRIORITIES =
[3, 2, 1]`): `Bottom` = BG3, `Middle` = BG2, `Top` = BG1, y los personajes (prioridad 2) se dibujan
sobre `Middle` y bajo `Top`. El convertidor hace dos imágenes por metatile (`bottom.png` con la capa
de abajo y `top.png` con la de arriba) y al pintar un mapa pone cada una en la capa que dice la tabla
(`cells_for_blocks`). La imagen de abajo es **opaca**: la capa 0 sobre lo que el GBA tendría debajo
(en las NORMAL, el tile 0x3014; y en todas, el color de fondo = paleta 0, color 0 del primario).

Comportamiento: va solo en el tile de abajo (`custom_data` «behavior»). `RpgMap.get_metatile_behavior_at`
mira las capas de arriba abajo y se queda con el primer valor distinto de 0, así que los tiles de
arriba (sin comportamiento) no estorban.

Colisión y elevación: en Esmeralda son **del bloque del mapa**, no del metatile. En Nova van en la
capa `Permissions` (tileset `permissions.tres`: columna 0 pasable / 1 bloqueado, fila = elevación,
como `collisions.png` de Porymap). Al convertir un layout se copian bloque a bloque. Para pintar
mapas nuevos, el TileSet lleva en `collision` y `elevation` el valor más frecuente de cada metatile
en los layouts de Esmeralda (`usage_stats`).

Borde: `border.bin` se repite alrededor (`GetBorderBlockAt`: bloque `(x & 1) + 2 * (y & 1)`) en un
nodo `Border` con sus propias `TileMapLayer`. **No** puede ir en las capas del mapa: `RpgMap` toma
como capas gráficas todas las `TileMapLayer` hijas directas, y cuando otro mapa lo enseña como
conexión se lleva esas capas (el borde taparía al vecino). En los lados con conexión no se dibuja.

## Animaciones

Godot anima tiles en un `TileSetAtlasSource` con los fotogramas en horizontal a partir del tile, así
que los metatiles animados van aparte (`anim_bottom.png` / `anim_top.png`, fuentes 2 y 3): una fila
por metatile, un fotograma por columna. `parse_tileset_anims` entiende el patrón simple de
`tileset_anims.c`:

```c
static void TilesetAnim_General(u16 timer) { if (timer % 16 == 1) QueueAnimTiles_General_Water(timer / 16); ... }
static void QueueAnimTiles_General_Water(u16 timer) {
    u8 i = timer % ARRAY_COUNT(gTilesetAnims_General_Water);
    AppendTilesetAnimToBuffer(gTilesetAnims_General_Water[i], (u16 *)(BG_VRAM + TILE_OFFSET_4BPP(432)), 30 * TILE_SIZE_4BPP); }
```

Es decir: cada `P` ticks (60 por segundo) los tiles `432..461` pasan al fotograma `(timer / P) %
nº`. Para cada metatile que usa tiles animados se hornea un fotograma cada `mcd(P)` ticks durante
`mcm(P · nº)` (si mezcla varias animaciones), con la duración de Godot `P / 60` s. Ojo con las
**secuencias**: las flores son `{0, 1, 0, 2}` (4 pasos, 3 dibujos). La fase (`== 1`) y el contador
que da la vuelta en 256 no se reproducen. Las que tienen varios destinos o argumentos extra
(`QueueAnimTiles_Rustboro_WindyWater(timer, i)`) y las de paleta (`BlendAnimPalette_*`) se saltan y
quedan en `skipped_anims` del manifiesto.

## Puertas

`sDoorOpenAnimFrames` = `{4, -1}, {4, 0}, {4, 0x100}, {4, 0x200}`: 4 ticks el metatile del mapa y 3
fotogramas de la animación (8 tiles cada uno: 16x32, el metatile de encima de la puerta y la
puerta). Se dibujan como COVERED con los tiles de la animación en la capa de abajo y la paleta de
`sDoorAnimPalettes_*` **por tile**. La hoja para `RpgWarp.door_frames` es de 16x128: fotograma 0
vacío (así se ve el mapa) y los tres de la animación; `door_size = (16, 32)`. Sonido:
`DOOR_SOUND_SLIDING` → `door_auto.ogg`; `DOOR_SOUND_NORMAL` → `door_open.ogg` / `door_close.ogg`.

## Trampas

- **PNG de 8 bpp**: algunos (`graphics/door_anims/poke_mart.png`) tienen índices > 15. gbagfx se
  queda con el índice módulo 16 (`ConvertBitDepth`); el convertidor también.
- **Colores**: se usan los del `.pal` tal cual (8 bits), que es lo que ven Porymap y los artistas.
  El GBA solo tiene 5 bits por canal (`>> 3`); no se redondea.
- Un metatile que apunta a un tile que no existe (más allá del `tiles.png`) se deja transparente.
- Los tiles de VRAM 1016..1023 los pisan las puertas al animarse (`DOOR_TILE_START_SIZE1`); no
  afecta a la conversión.
- `RpgMapConnection.Direction` es `SOUTH = 1, NORTH = 2, WEST = 3, EAST = 4` (como `DIR_*`), no
  0..3; las de `map.json` son `up / down / left / right`.
- La escena se escribe como texto (`Tscn`), sin `uid`: cada proyecto pone los suyos al importar
  (igual que `tools/rpg/build_map_test.gd` quita los de las plantillas).
- `tile_map_data`: u16 versión 0 y, por celda, `x, y` (s16) y fuente, atlas x, atlas y,
  alternativa (u16), en Base64 dentro de `PackedByteArray("...")`.

## Tabla de comportamientos

Nova usa los mismos números que pokeemerald (`tools/rpg/gen_constants.py` genera `RpgConst.MB_*` de
`include/constants/metatile_behaviors.h` y `gen_metatile_behavior.py` porta
`src/metatile_behavior.c` a `RpgMetatileBehavior`), así que la traducción es la identidad: el
`behavior` del TileSet es el `MB_*` de `metatile_attributes.bin`. Lo que hace Nova con cada familia
(los que salen en los tilesets convertidos):

| MB_* (valor) | Qué hace en Nova |
|---|---|
| `MB_NORMAL` (0) | Nada |
| `MB_TALL_GRASS` (2) | Encuentros de hierba (`RpgEncounters`), efecto de hierba al pisar |
| `MB_LONG_GRASS` (3) | Hierba oscura de B2W2: encuentros dobles |
| `MB_DEEP_SAND` (6), `MB_SAND` (33) | Transición de combate de arena (`EncounterEffects.zone_for`); la arena profunda tiene encuentros |
| `MB_POND_WATER` (16), `MB_INTERIOR_DEEP_WATER` (17), `MB_DEEP_WATER` (18), `MB_OCEAN_WATER` (21) | Surf (`IsSurfableWaterOrUnderwater`), pesca, encuentros de agua, transición de agua; el agua de estanque refleja a los personajes (`IsReflective`) |
| `MB_WATERFALL` (19) | Surfeable (como en Esmeralda); Cascada no está |
| `MB_PUDDLE` (22), `MB_SHALLOW_WATER` (23) | Se anda por encima; el charco salpica al pisar (`RpgFieldEffects`). No se surfea |
| `MB_JUMP_EAST/WEST/SOUTH/SOUTHEAST/SOUTHWEST` (56, 57, 59, 62, 63) | Salientes: se saltan en esa dirección (con colisión 1 en el bloque) |
| `MB_NON_ANIMATED_DOOR` (96), `MB_ANIMATED_DOOR` (105) | Solo marcan la puerta; el viaje lo hace un `RpgWarp` `DOOR` en esa casilla (el modo `mapa` los crea) |
| `MB_SOUTH_ARROW_WARP` (101) y demás flechas | Felpudos de salida: `RpgWarp` `ARROW` |
| `MB_COUNTER` (128) | Mostrador: se habla con quien esté detrás |
| `MB_MUDDY_SLOPE`, `MB_BUMPY_SLOPE`, raíles (208-214) | Bici: pendiente de barro, saltos y raíles de la acrobática |
| `MB_PC`, `MB_TELEVISION`, `MB_REGION_MAP`, estanterías, `MB_QUESTIONNAIRE`, `MB_CABLE_BOX_*`… | Se conservan; Nova aún no les asocia nada (en Esmeralda abren scripts al pulsar A) |
| `MB_SECRET_BASE_*`, `MB_BERRY_TREE_SOIL`, `MB_UP/DOWN_ESCALATOR`, `MB_MOUNTAIN_TOP` | Se conservan; sin uso en Nova |

Las funciones que usa hoy el motor: `grep -rhoE "MetatileBehavior_\w+" addons/nova_rpg --exclude=rpg_metatile_behavior.gd | sort -u`.

## Pueblo Esmeralda

`tools/emerald/build_emerald_town.py` es el ejemplo de cómo **diseñar** un mapa con los tiles
convertidos: una rejilla de bloques (metatile + colisión + elevación, igual que `map.bin`) que se
rellena con hierba, árboles en patrón 2x2, caminos con sus bordes, agua a elevación 1 y «sellos»
(rectángulos copiados de layouts de Esmeralda: edificios, salientes), y se escribe con
`cv.map_scene(...)`. Los objetos (`ObjectEvent`, `RpgWarp`) se añaden como nodos al escritor.
`--proyecto` sirve para probarlo fuera de la plantilla. La conexión con `map_test.tscn` (sur, offset
21) y la de vuelta (norte, offset -21) se mantienen a mano en `map_test.tscn` y en el script.

## Pruebas

- `python3 tools/emerald/test_convert_emerald_tileset.py ../pokeemerald`: colores frente a los
  `.pal`/`tiles.png` leídos aparte, volteos, paletas del secundario, comportamientos, colisión
  sugerida, animaciones (agua: 8 fotogramas de 16 ticks; flores 0,1,0,2), puertas, `.tres`, capas
  por tipo, `tile_map_data`, layout y mapa con warps.
- `tests/test_emerald_tileset.tscn` (en `run_all.sh`): lanza lo anterior y, en un proyecto nuevo,
  carga el TileSet y el pueblo, anda, choca, habla, coge un objeto, hace Surf, entra y sale del
  Centro Pokémon (la enfermera cura) y cruza a `map_test`. Con `EMERALD_CAPTURE=/carpeta` (sin
  `--headless` en el proyecto) guarda capturas.
