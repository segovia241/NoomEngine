# Convertir tilesets y mapas de Pokémon Esmeralda

`tools/emerald/convert_emerald_tileset.py` lee la decompilación de Pokémon Esmeralda
(`pokeemerald`) y escribe tilesets y mapas en el formato con el que trabaja Nova: PNG en color
(sin `.pal`), un `TileSet` de Godot con los comportamientos de pokeemerald y escenas `RpgMap` con
sus capas, colisión, elevación, borde, warps y conexiones. Python 3 sin dependencias.

El proceso por dentro, el formato de pokeemerald y las trampas: [guia_claude/10_tilesets_emerald.md](guia_claude/10_tilesets_emerald.md).

## Uso

La ruta de pokeemerald va siempre después del modo. Por defecto se escribe en la plantilla
(`_templates/project_base`); con `--proyecto RUTA` se escribe en otro proyecto de Godot (las rutas
`res://` son de ese proyecto).

```sh
# Ver qué layouts hay y con qué par de tilesets
python3 tools/emerald/convert_emerald_tileset.py lista ../pokeemerald petalburg

# Un par de tilesets (primario + secundario)
python3 tools/emerald/convert_emerald_tileset.py tileset ../pokeemerald general petalburg

# Un layout (solo el dibujo: map.bin + border.bin) -> res://scenes/maps/emerald_<layout>.tscn
python3 tools/emerald/convert_emerald_tileset.py layout ../pokeemerald LAYOUT_OLDALE_TOWN

# Un mapa entero (data/maps/<Mapa>/map.json): layout + warps + carteles + conexiones
python3 tools/emerald/convert_emerald_tileset.py mapa ../pokeemerald OldaleTown --proyecto ~/MiJuego
```

Opciones de `layout` y `mapa`: `--escena res://...tscn`, `--script res://...gd` (el del nodo raíz;
por defecto `RpgMap`; para tener combates y menú usa `res://scripts/maps/map_test.gd`),
`--sin-jugador`, `--margen N` (casillas de borde alrededor, 8). `tileset` y `layout` aceptan
`--nombre` para el tileset convertido.

Después de convertir dentro de la plantilla, regenera `nova_template.novatpl`:
`godot --headless --editor --path . --script res://tools/battle/build_template.gd`.

## Qué sale

Para el par `general` + `petalburg`:

| Archivo | Qué es |
|---|---|
| `graphics/tilesets/pokeemerald/general_petalburg/bottom.png` | Capa de abajo de cada metatile, opaca, 8 metatiles por fila: el metatile `N` está en la columna `N % 8`, fila `N / 8` (los secundarios empiezan en la fila 64, como en Porymap) |
| `.../top.png` | Capa de arriba (transparente donde no pinta) |
| `.../anim_bottom.png`, `anim_top.png` | Metatiles animados (agua, flores, cascadas, orillas): uno por fila, fotogramas en horizontal |
| `.../doors/door_XXX.png` | Animación de cada puerta del par (`field_door.c`), lista para `RpgWarp.door_frames` |
| `.../tileset.json` | Manifiesto: dónde está cada metatile en el TileSet, su comportamiento, tipo de capa, colisión y elevación sugeridas, animaciones y puertas |
| `data/tilesets/pokeemerald_general_petalburg.tres` | El `TileSet` |

El `TileSet` tiene 4 fuentes (0 `bottom`, 1 `top`, 2 `anim_bottom`, 3 `anim_top`) y 5 capas de
custom data: **`behavior`** (el `MB_*` de pokeemerald, lo que lee `RpgMap`), `metatile` (id),
`layer_type`, `collision` y `elevation` (las dos últimas son el valor más usado de ese metatile en
los mapas de Esmeralda: una sugerencia para pintar mapas nuevos; la colisión de verdad va en la capa
`Permissions`).

Una escena de mapa convertida tiene:

```
EmeraldOldaleTown (RpgMap, map_size = tamaño del layout)
├─ Bottom / Middle / Top   las capas del GBA (BG3, BG2, BG1); el jugador va entre Middle y Top
├─ Permissions             colisión (columna) y elevación (fila) de cada bloque de map.bin
├─ Border                  el border.bin (2x2) repetido alrededor; no cuenta para la colisión
├─ Objects/Player          el PlayerAvatar (cada mapa de Nova lleva el suyo)
└─ Warps                   (modo mapa) un RpgWarp por warp_event, con id «warp_N»
```

En el modo `mapa`: los warps apuntan a `res://scenes/maps/emerald_<mapa>.tscn` y a `warp_<n>` del
destino (convierte también esos mapas para que funcionen); su tipo sale del metatile (puerta →
`DOOR` con su animación y su sonido; felpudo con flecha → `ARROW`; el resto `STEP`). Los carteles
(`bg_events` de tipo `sign`) son ObjectEvent invisibles con el nombre de su script como texto, y las
conexiones son `RpgMapConnection` a las escenas `emerald_*` vecinas.

## Comportamientos (MB_*)

Nova usa los mismos números de comportamiento que pokeemerald (`RpgConst.MB_*` se genera de sus
cabeceras y `RpgMetatileBehavior` es el port de `metatile_behavior.c`), así que el convertidor los
copia tal cual. Lo que hace Nova con cada uno: tabla completa en la guía
([10_tilesets_emerald.md](guia_claude/10_tilesets_emerald.md#tabla-de-comportamientos)).

## Pueblo Esmeralda (el pueblo de prueba)

`tools/emerald/build_emerald_town.py [pokeemerald]` convierte `general+petalburg`,
`building+pokemon_center` y `building+shop` y genera:

- `scenes/maps/emerald_town.tscn`: un pueblo de 30x26 de diseño propio (no es ningún mapa de
  Esmeralda: se compone con trozos de Pueblo Escaso, Ciudad Petalia y la Ruta 102). Tiene Centro
  Pokémon y tienda con puerta animada, un estanque para hacer Surf, hierba alta con encuentros
  (`pueblo_prueba.tres`), salientes, flores animadas, un cartel, dos PNJ con `msgbox`, una
  entrenadora (`trainerbattle_single`, `trainer_type` 1 y rango 4), una Poké Ball en el suelo y un
  objeto oculto, y la música del pueblo. Está conectado al **sur de `map_test.tscn`**: desde el
  pueblo de prueba se baja por su borde sur (x 33-36).
- `scenes/maps/emerald_pokecenter.tscn` y `emerald_mart.tscn`: el Centro Pokémon y la tienda de
  Esmeralda convertidos tal cual (layout), con la enfermera (`special(HealPlayerParty)`) y el
  dependiente (`pokemart`).

Sus scripts están en `scripts/maps/emerald_town.pks` (a mano). Prueba: `tests/test_emerald_tileset.tscn`.

## Lo que no se convierte (todavía)

- Animaciones de tiles que no siguen el patrón simple (`QueueAnimTiles_X(timer)` con un solo
  destino): el agua con viento de Ferrica, las flores de Malvalona y Arrecípolis, el vapor de
  Lavacalda, los troncos de Pacifidlog, las algas, y las de paleta (`BlendAnimPalette_*`). Salen
  quietas (el fotograma de `tiles.png`); el manifiesto las lista en `skipped_anims`.
- Puertas de dos metatiles de ancho (`size 2` en `sDoorAnimGraphicsTable`).
- Objetos de los mapas (`object_events`), scripts y coord_events: solo warps, carteles y conexiones.
- Mientras se abre una puerta, Esmeralda borra la capa de arriba de esos dos metatiles; en Nova el
  dibujo de la puerta queda por debajo de `Top`.
- Los entrenadores que te ven al pasar aún no existen en Nova (`docs/MVP.md`, punto 8): la
  entrenadora del pueblo ya tiene `trainer_type` y `trainer_range`, y de momento combate al hablarle.
