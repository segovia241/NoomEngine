# RPG base de Nova

Cada proyecto que crea Nova trae un RPG de mapa jugable: personajes que se mueven por casillas,
NPC con distintos tipos de movimiento, colisiones con elevación, salientes, Surf y las dos bicis.
Todo es un **port del código de Pokémon Esmeralda** (`../pokeemerald`), fotograma a fotograma.
La escena de ejemplo nace del `MapTest` de PokeDestiny (`../PokeDestiny/Pkm_Framework/mockup/map_test.tscn`),
con sus gráficos.

- Al pulsar Start en la pantalla de título se abre el menú de inicio de B2W2 (CONTINUAR, NUEVA
  PARTIDA, OPCIONES; ver `docs/START_MENU.md`), y NUEVA PARTIDA entra en
  `res://scenes/maps/map_test.tscn`. El nombre del jugador (y los motes) se escriben con la
  pantalla de nombres de B2W2 (`docs/NAME_INPUT.md`).
- Controles: flechas (o WASD) para andar, **B** (X) para correr, **A** (Z o Espacio) para hablar
  o usar Surf frente al agua, **Select** (Shift) para subir o bajar de la bici y **Start**
  (Enter) para abrir el menú. El NPC «Bicicletero»
  cambia entre la bici de carreras y la acrobática.
- **NPC con scripts `.pks`** (`scripts/maps/map_test.pks`, ver `docs/SCRIPTING.md`): los de
  combate, la Profesora (regalo de Pokémon), la Meteoróloga (clima), el Contador (vars) y la Criadora (un Charmander
  de nivel 34 al que le falta 1 punto para el 35, para probar la subida de nivel). Los de
  combate:
  - **Joven Teo** (`trainerbattle_single(TRAINER_JOVEN_TEO, ...)`, `data/trainers/joven_teo.tres`):
    al hablarle dice su frase. Su música (`SEQ_BGM_VS_TRAINER`, `data/music/battle_trainer.tres`)
    empieza de golpe y lucha, con la transición de entrenador del terreno. Si le ganas, queda
    vencido en la partida (`defeated(TRAINER_JOVEN_TEO)`) y ya solo dice su frase de después.
  - **Lucario** (`setwildbattle` + `dowildbattle`; su gráfico de mapa sale del metadato
    `overworld_species`): grita y empieza un combate salvaje. Si lo vences o lo capturas, se va
    (`removeobject` y su `event_flag`).
  - Contra salvajes se pueden lanzar Poké Balls desde la mochila; contra entrenadores, no.

## Menú de Start y simulación de batalla
Start abre el menú del mapa (`RpgStartMenu`, arriba a la derecha, como en Esmeralda):
- Mientras está abierto, los NPC se congelan y el jugador no se mueve.
- Las opciones salen de `RpgMap.start_menu_items`, y la elegida se emite con
  `start_menu_selected`.
- En la escena base el menú ofrece **MOCHILA**, **SIMULACIÓN DE BATALLA**, **OPCIONES**
  (`docs/START_MENU.md`), **DEBUG** y **SALIR** (ver `docs/BAG.md`). Mientras la mochila o el debug están abiertos, el mapa se para.

La simulación (`scenes/battle/battle_scene.tscn`) es un combate individual con equipos
aleatorios (`gen9randombattle`) contra la IA, jugado con el motor nativo de Showdown
(`PSBattleRunner`):
- **Pantalla:** paneles con nivel y PS, y una caja de mensajes en español que narra el log del
  combate.
- **Menús:** LUCHAR, POKéMON y HUIR; arriba y abajo eligen, A confirma, B vuelve atrás.
- **Al terminar:** sin pulsar nada, salen los mensajes del final de B2W2 y la pantalla se funde a
  negro (`docs/BATTLE_STAGE.md`, *Final del combate*). `GameState` devuelve al jugador al mapa en la
  misma casilla y dirección, también si iba en bici o haciendo Surf.

## Dónde está cada cosa

| Ruta | Qué es |
|---|---|
| `addons/nova_rpg/` | El sistema (va en la plantilla con los mismos `.gd` y `.gd.uid` que en Nova) |
| `addons/nova_rpg/object_event.gd` | `ObjectEvent`: port de `event_object_movement.c` (acciones, tipos de movimiento, colisión, elevación) |
| `addons/nova_rpg/player_avatar.gd` | `PlayerAvatar`: port de `field_player_avatar.c` y `bike.c`, más el Surf |
| `addons/nova_rpg/rpg_map.gd` | `RpgMap`: la rejilla (`fieldmap.c`) y el bucle de cada fotograma (`overworld.c`) |
| `addons/nova_rpg/rpg_sprite.gd` | El motor de animación de sprites del GBA (`sprite.c`) |
| `addons/nova_rpg/rpg_start_menu.gd` | `RpgStartMenu`: el menú de Start |
| `_templates/project_base/scripts/battle/battle_scene.gd` | La simulación de batalla del proyecto |
| `addons/nova_rpg/game/` | Datos de partida (PlayerData, PartyPokemon), mochila y objetos (ver `docs/BAG.md`) |
| `addons/nova_battle/stage/` | Escenario de combate: fondo, suelos, música y cámara (ver `docs/BATTLE_STAGE.md`) |
| `_templates/project_base/scripts/system/game_state.gd` | `GameState`: volver al mapa tras el combate |
| `addons/nova_rpg/rpg_field_effects.gd` | Sombra al saltar, polvo y salpicaduras al aterrizar, Pokémon de Surf |
| `addons/nova_rpg/rpg_object_graphics.gd` | `RpgObjectGraphics`: la hoja de un personaje (formato de pokeemerald o 3×4 de PokeDestiny) |
| `addons/nova_rpg/rpg_const.gd`, `rpg_metatile_behavior.gd`, `rpg_anims.gd`, `rpg_movement_tables.gd` | **Generados** desde pokeemerald (no se editan a mano) |
| `_templates/project_base/` | Escena base, tilesets, personajes y gráficos que se copian a cada proyecto |
| `tools/rpg/` | Generadores: constantes, comportamientos, gráficos y escena base |
| `main/Tool/layout/` | Editor de layouts de Nova, con el modo **Collision** |

## Cómo funciona

### El ritmo: 60 fotogramas por segundo
Toda la lógica corre en `_physics_process` (el `project.godot` generado fija 60 ticks/s, como el
GBA). Cada fotograma `RpgMap.step()` hace lo mismo y en el mismo orden que el juego:

1. `CB1_Overworld`: estado de transición del jugador, lectura de botones y `PlayerStep`
   (o hablar con A, Surf, Select).
2. `CB2_Overworld`: caja de mensajes, tareas (`RpgTask`), el callback de cada objeto (su tipo de
   movimiento o el jugador) y su animación, efectos de campo.

Las posiciones son píxeles enteros. Andar es 1 px × 16 fotogramas, correr y surf 2 px × 8, la
acrobática 6 fotogramas por casilla, y la de carreras acelera 16 → 8 → 4.

### Casillas: colisión, elevación y comportamiento
Como en pokeemerald (y en Porymap), cada casilla del mapa tiene:

- **Colisión y elevación**: capa `Permissions`, un `TileMapLayer` con `res://data/tilesets/permissions.tres`.
  En el juego no se ve. Columna 0 del atlas = pasable, columna 1 = bloqueado; la fila es la
  elevación (0 = transición, 1 = agua, 3 = suelo, 15 = multinivel/puente).
- **Comportamiento** (`MB_*`): custom data `behavior` del tile en el TileSet. Se usa el de la capa
  gráfica más alta que lo tenga. Con él funcionan los salientes, el agua, los bloqueos por
  dirección, el hielo, la hierba, los carriles...

`ObjectEvent.get_collision_at_coords()` es `GetCollisionAtCoords`, con las mismas comprobaciones
y en el mismo orden:
1. fuera del rango del NPC;
2. impasable o fuera del mapa, o bloqueado por dirección;
3. elevación distinta;
4. otro objeto en esa casilla.

Un objeto que está a mitad de paso ocupa **dos casillas**, la de destino y la que acaba de dejar.

### Personajes
- `ObjectEvent` (NPC, carteles): elige gráfico, **tipo de movimiento** (los de pokeemerald:
  mirar alrededor, deambular dentro de un rango, ir y volver, girar, las 24 secuencias, copiar al
  jugador, andar en el sitio, invisible...), rango, elevación y el **mensaje** que dice al
  hablarle. Al hablar se ejecuta el script estándar: `lock`, `faceplayer`, `msgbox`, `release`.
  `RpgMap` emite `object_interacted` para scripts propios.
- `PlayerAvatar`: gráficos por estado (a pie, bicis, surf, pose de movimiento), bici registrada
  y si puede correr o hacer Surf.

### Gráficos de personaje
`RpgObjectGraphics` acepta dos formatos:
- **Tiras de pokeemerald** (Brendan): `frame_map` traduce las imágenes de la animación a
  fotogramas de la hoja.
- **Hojas 3×4 de Nova/PokeDestiny** (96×128, fotogramas de 32×32), con este orden de
  izquierda a derecha y de arriba abajo:

  | | 0 (quieto) | 1 (paso) | 2 (paso) |
  |---|---|---|---|
  | fila 0 | walk_up_0 | walk_up_1 | walk_up_2 |
  | fila 1 | walk_down_0 | walk_down_1 | walk_down_2 |
  | fila 2 | walk_left_0 | walk_left_1 | walk_left_2 |
  | fila 3 | walk_right_0 | walk_right_1 | walk_right_2 |

  `RpgObjectGraphics.from_sheet_3x4(textura)` la convierte para los NPC, y
  `from_sheet_3x4(textura, true)` para el jugador: al correr usa los mismos fotogramas.
  Para mirar al este usa la fila de la derecha en vez de voltear la izquierda.
  El jugador a pie usa `test_player_ow` de PokeDestiny; para la bici, el surf y la pose de
  movimiento no hay hojas en PokeDestiny, así que esos estados usan los gráficos de Brendan.

## El editor de layouts: modo Collision
En la pestaña de layouts de Nova, el botón **Collision** activa el modo colisión:
- crea la capa `Permissions` si falta y la selecciona;
- la muestra semitransparente sobre el mapa (con un deslizador para la opacidad);
- la paleta pasa a ser la de permisos: elige pasable o bloqueado y la elevación, y pinta con las
  herramientas de siempre (pincel, rectángulo, relleno, deshacer).

Al salir del modo, vuelve a la capa que estaba activa y la capa de permisos deja de verse. Los
layouts nuevos se crean con raíz `RpgMap`, así que ya son mapas jugables.

## Comportamientos de los tilesets de PokeDestiny
`tools/rpg/tag_behaviors.py` compara cada casilla de 16×16 de `Outside.png`, `Inside.png` y
`Special.png` con los metatiles reales de pokeemerald (tiles 4bpp, paletas, `metatiles.bin`),
renderizados con sus capas juntas, solo la de abajo y solo la de arriba:
- Si coincide, la casilla toma el `MB_*` de `metatile_attributes.bin`.
- Una casilla que solo coincide con la capa de arriba (copas de árbol, tejados) se queda sin
  comportamiento.

Identifica de forma exacta el 86 % de `Outside.png`. El resto, y las casillas que estaban mal en
la compilación de PokeDestiny (el bloque del estanque), se corrigen en
`tools/rpg/map_builder.gd`. En Godot también se puede pintar el custom data `behavior` desde el
editor de TileSet.

En la compilación de PokeDestiny no hay salientes de hierba. Por eso la zona de pruebas usa
además el **tileset general de pokeemerald**, renderizado por capas, con sus comportamientos
exactos: `graphics/tilesets/emerald_general/`.

## Regenerar
```
python3 tools/rpg/gen_constants.py          # rpg_const.gd
python3 tools/rpg/gen_metatile_behavior.py  # rpg_metatile_behavior.gd
python3 tools/rpg/gen_anims.py              # rpg_anims.gd
python3 tools/rpg/gen_movement_tables.py    # rpg_movement_tables.gd
python3 tools/rpg/build_assets.py           # gráficos y comportamientos (necesita ../pokeemerald, ../PokeDestiny, ../porymap)
godot --headless --editor --path . --script res://tools/rpg/build_map_test.gd   # tilesets, personajes y escena base
```
`build_map_test.gd` crea un proyecto temporal con Nova, construye allí los recursos con Godot
(rutas `res://` del proyecto), los copia a `_templates/project_base/` y regenera la plantilla.

## Pruebas
- `tests/test_rpg_movement.gd`: 382 comprobaciones fotograma a fotograma, con los valores
  sacados de las tablas de C:
  - andar, girar en el sitio (8 fotogramas), correr, chocar (32 fotogramas y sonido);
  - todos los casos de `GetCollisionAtCoords`, elevación (transición y multinivel), objetos que
    bloquean su casilla anterior;
  - salientes (curva `sJumpY_High`, 32 fotogramas), bloqueos por dirección, hielo;
  - NPC (ir y volver, deambular con el `Random()` del juego);
  - bici de carreras (16 → 8 → 4), acrobática (caballito, saltos), Surf (subir, 2 px/fotograma, bajar);
  - hablar con A, alternancia de pasos de la animación.
- `tests/test_layout_collision.gd`: el modo Collision del editor pinta, deshace, guarda, y el
  `RpgMap` del proyecto lee esas colisiones.
- `tests/test_start_menu_battle.gd`: en un proyecto nuevo, Start abre el menú, se juega un
  combate entero y se vuelve al mapa en la misma casilla.
- `tests/test_project_template.gd`:
  - el addon es idéntico byte a byte y registra las mismas clases que en Nova;
  - la pantalla de título lleva al mapa;
  - en el mapa, el jugador anda y choca sin pisar nunca una casilla bloqueada.

## Puertas, warps y conexiones
Los warps (`RpgWarp`: puertas animadas, felpudos y escaleras), las conexiones entre mapas, la
música de cada mapa y el cartel con el nombre del lugar están en `docs/MAPS_TRAVEL.md`. El pueblo
tiene un Centro Pokémon con puerta y la salida norte lleva a la Ruta 1.

## Estaciones
Primavera, verano, otoño e invierno como en Black 2 / White 2 (cambian cada mes; tiles por estación
y el cartel al cambiar): ver `docs/SEASONS.md`.

## Encuentros salvajes
Hierba, hierba oscura, hierba que se mueve, surf y pesca, como en Black 2 / White 2: ver
`docs/WILD_ENCOUNTERS.md`.

## Lo que no está portado
- Hierba que tapa al personaje y huellas.
- Reflejos en el agua.
- Buceo.
- Bases secretas, alfombras de salto, compuertas giratorias y rocas de Fuerza.
- La secuencia del Pokémon al usar Surf.

Los efectos de sonido se piden por nombre (`wall_hit`, `ledge`, `bike_hop`): suenan si el mapa
les asigna un `AudioStream` en `sound_effects`, y además se emiten con la señal
`PlayerAvatar.sound_requested`.
