# Puertas, warps, conexiones, música y cartel del lugar

Cómo se va de un mapa a otro. Es un port de pokeemerald (`field_door.c`, `field_screen_effect.c`,
`field_control_avatar.c`, las `connections` de los mapas) con la música, los sonidos y el cartel
del lugar de Black 2 / White 2 (pokebw2).

La plantilla trae un ejemplo completo:
- **Pueblo de Prueba** (`map_test.tscn`): un Centro Pokémon con puerta animada y la salida norte
  conectada a la Ruta 1.
- **Centro Pokémon** (`pokecenter.tscn`): el interior, con el felpudo de salida.
- **Ruta 1** (`route_1.tscn`): pegada al norte del pueblo.

## Warps: a dónde lleva una puerta

Un warp es un nodo **`RpgWarp`** que se pone en la escena del mapa (en cualquier nodo; la
plantilla los agrupa en `Warps`) sobre su casilla. En el editor se ve como un recuadro con su
destino. Sus propiedades son:

| Propiedad | Qué es |
|---|---|
| `id` | Su nombre, para que otros warps lleguen aquí |
| `target_map` | Escena del mapa de destino |
| `target_warp` | `id` del warp de llegada en ese mapa: el jugador aparece en su casilla |
| `kind` | `DOOR` puerta animada, `ARROW` felpudo con flecha, `STEP` al pisarlo, `NONE` solo de llegada |
| `enter_direction` | Qué hay que pulsar para entrar (puertas: norte; felpudos de salida: sur) |
| `exit_direction` | Hacia dónde sale el jugador al llegar por aquí |
| `door_frames`, `door_column`, `door_size`, `door_offset`, `door_frame_ticks` | La animación de la puerta: hoja con un estilo por columna y un fotograma por fila (0 cerrada) |
| `sound_open`, `sound_close`, `fade_time` | Sonidos y fundido |

Ejemplo de ida y vuelta:
- **Pueblo:** `pokecenter_door` (DOOR) lleva a `pokecenter.tscn : exit`.
- **Centro:** `exit` y `exit_2` (ARROW, los dos tiles del felpudo) llevan a `map_test.tscn : pokecenter_door`.

**Cómo se entra:** como en pokeemerald, con la dirección pulsada hacia donde mira el jugador:
- en un `ARROW`, estando encima;
- en una `DOOR`, desde la casilla de al lado;
- en un `STEP`, al pisarlo.

La casilla de la puerta se marca como bloqueada en los permisos, así que andando no se entra.

**Animaciones:**
- **Entrar por una puerta** (`Task_DoDoorWarp`): se congelan los NPC, suena la puerta y se abre.
  El jugador da un paso, desaparece y la puerta se cierra. Después se funden la música y la
  pantalla, y se cambia de mapa.
- **Llegar por una puerta** (`Task_ExitDoor`): el jugador está dentro con la puerta abierta. Al
  quitarse el fundido, sale un paso hacia `exit_direction` y la puerta se cierra.
- **Felpudos y escaleras** (`DoWarp`): solo fundido.

**Señales de `RpgMap`:**
- `warp_started(warp)`: antes de cambiar de escena.
- `arrival_finished`: el jugador ya se puede mover.

`doors_b.png` (en `graphics/tilesets/unova/`) trae 4 estilos de puerta con 4 fotogramas de 16 px.
La del Centro usa el estilo 0 (cristal) con el sonido de puerta automática de B2W2.

## Conexiones: mapas pegados

`RpgMap.connections` es una lista de **`RpgMapConnection`**:
- `direction`: el lado de este mapa;
- `map`: la escena del otro;
- `offset`: el desplazamiento en casillas a lo largo del borde.

El otro mapa necesita la conexión de vuelta, con la dirección contraria y el desplazamiento cambiado
de signo, como en pokeemerald. Por ejemplo, el pueblo tiene `NORTH, route_1, 24` y la ruta
`SOUTH, map_test, -24`.

**Cómo funciona:**
- **Dibujo:** al cargar el mapa, las capas del otro (gráficas y de permisos) se montan pegadas a
  su lado. Se ve y se puede pisar: la colisión, la elevación y el comportamiento salen de las
  capas del otro mapa.
- **Cámara:** puede enseñarlo (`RpgMap.camera_rect()`).
- **Precarga por cercanía:** cuando el jugador está a `warm_distance` casillas (6 por defecto) o
  menos del borde, el mapa conectado entra en el árbol **dormido**, en su sitio del mundo. Ya
  tiene sus capas montadas y sus personajes en su sitio (se ven, quietos), y se dibuja él mismo:
  la copia de sus capas en el mapa de ahora se oculta. Lo dormido no corre, ni tiene cámara,
  menús, clima ni música.
  - **Reparto del coste:** sus propias conexiones se montan un fotograma después.
  - **Al alejarse:** si el jugador se aleja (4 casillas más), el mapa sale del árbol y vuelve la
    copia.
- **Cruce sin cortes** (`RpgMapTravel.cross`), como pokeemerald, que cambia de mapa sin dejar de
  andar. En cuanto el jugador pisa el otro mapa, aunque esté a mitad de paso:
  - el jugador y sus seguidores pasan tal cual al mapa precargado (los mismos nodos, con su paso a
    medias, su cámara y su bici o Surf);
  - el mapa precargado se despierta (`activate`) y pasa a ser la escena actual;
  - el viejo se apaga (`deactivate`): deja de verse y de correr y sale del árbol unos fotogramas
    después;
  - lo que se ve encima del mapa tampoco se reinicia: el acabado de shaders (`RpgPostFX`), las
    partículas de luz y el clima pasan al mapa nuevo, que cambia de clima con un fundido
    (`weather_fade_time`; ver `docs/WEATHER.md`).

  En el fotograma del cruce no hay que montar nada (unos 3 ms): ni recarga, ni fundido, ni se
  para el jugador, ni salta nada en pantalla. El mapa nuevo ya no está en el origen del mundo,
  y por eso la cámara suma su posición a sus límites.
- **Scripts de mapa:** un mapa precargado pasa por `_ready` dormido y sin jugador. Lo que use al
  jugador va en `_on_map_ready()`, que se llama con el mapa ya en marcha (al cargarlo o al
  despertarlo), como hace `map_test.gd`.
- **Señal:** `connection_crossed(connection)`.

Los NPC del mapa precargado se ven desde que se precarga, pero no se mueven hasta que se cruza.
Los del mapa que se deja desaparecen al cruzar.

## Música

`RpgMap.music` es un **`RpgMusicTrack`**: el audio, `loop_offset` (dónde vuelve al acabar) y su
volumen. **`RpgMusic`** la toca en el bus Music, con dos reproductores colgados de la raíz del árbol
(sobreviven al cambio de escena):
- si el mapa nuevo tiene la misma música, sigue sin cortarse;
- si es otra, se funden: la vieja baja hasta el silencio (`RpgMusic.fade_out_time`, 0,8 s)
  mientras la nueva sube desde el silencio (`RpgMusic.fade_in_time`, 0,8 s);
- si el mapa no tiene, sigue la que suene.

Al cruzar una puerta, la música se funde a silencio con la pantalla y la del mapa nuevo entra con
su fundido.

Las de la plantilla salen de pokebw2 con `tools/rpg/nds_sseq.py`, un reproductor de secuencias
de la DS en Python (pistas, `call`/`jump`, instrumentos `split` y `drums`, ADSR de la DS,
volumen, expresión, panorama, `pitch_bend` y vibrato). Graba la introducción y una vuelta del
bucle, y apunta su `loop_offset`.

| Archivo | Secuencia | Mapa |
|---|---|---|
| `audio/bgm/field/nuvema_town.ogg` | `SEQ_BGM_T_01` (Pueblo Arcilla) | Pueblo de Prueba |
| `audio/bgm/field/route_1.ogg` | `SEQ_BGM_R_A` (Ruta 1) | Ruta 1 |
| `audio/bgm/field/pokemon_center.ogg` | `SEQ_BGM_POKECEN` | Centro Pokémon |

Otra canción: `python3 tools/rpg/nds_sseq.py ../pokebw2 <secuencia> salida.ogg`, que imprime el
`loop_offset`. Después se crea un `RpgMusicTrack` con ese `.ogg` y ese valor.

## Cartel del lugar

Al entrar en un mapa cuyo `map_name` es distinto del último que se enseñó, sale el cartel de
B2W2 (`field_place_name.c`, `place_name_letter.c`): una placa oscura de puntos con el escudo del
tipo de lugar y el nombre.
- **Tiempos (de B2W2):** baja desde arriba en 10 fotogramas (el 60 % se desplaza y el 40 % se
  balancea), se queda hasta el fotograma 30, sube en 12 y se oculta a los 5.
- **Al llegar por una puerta:** sale al acabar la llegada.

**En el mapa (`RpgMap`):**
- `map_name` (puede ser una clave de traducción);
- `name_icon`: los escudos de `graphics/ui/place_name/`: `icon_city`, `icon_route_N`,
  `icon_bridge`, `icon_forest` e `icon_none`;
- `show_map_name`: apaga el cartel en ese mapa. El Centro Pokémon lo tiene apagado, como los
  interiores de B2W2. Como su nombre no cuenta como enseñado, al volver al pueblo tampoco se
  repite el del pueblo;
- `name_popup_scene`: otra escena de cartel. Por defecto, `res://scenes/ui/map_name_popup.tscn`.

**En la escena del cartel (`RpgMapNamePopup`):** tiempos y distancias, y sus nodos `%Sign`, `%Plate`
(`RpgNamePlate`), `%Icon` y `%Name`.

En B2W2 la placa de abajo enseña la estación. Aquí no, porque el motor no tiene estaciones.

## Tilesets de 8 px

El `Outside.png` de la Ruta 1 está dibujado en tiles de 8 px. Los edificios caen cada 8 px, no
cada 16. Por eso `RpgMap` acepta capas gráficas con tiles de 8:
- **Colisión y elevación:** siguen en casillas de 16, en la capa `Permissions`.
- **Comportamiento:** el de una casilla es el de cualquiera de sus 4 tiles.

El pueblo lleva el Centro Pokémon en su propia capa de 8 px (`Buildings`, prioridad 2).

`tools/rpg/build_town_assets.py` limpia las casillas marcadas con la X roja (cuadros de 8 px en
`Outside.png`, de 16 en `pokecenter.png`) y genera los tilesets en `graphics/tilesets/unova/`.

## Regenerar

```
python3 tools/rpg/build_town_assets.py [ruta de pokebw2] [carpeta de los PNG]
godot --headless --editor --path . --script res://tools/rpg/build_town_maps.gd
```

- **`build_town_assets.py`:** genera los tilesets, el cartel, la música (unos 80 s, en Python
  puro) y los sonidos de puertas (`SEQ_SE_FLD_20`, `21` y `22`).
- **`build_town_maps.gd`:** construye los tilesets de Godot, el Centro, la Ruta 1 y los retoques
  del pueblo (`tools/rpg/town_builder.gd`). Se puede relanzar.

## Prueba

`tests/test_town_travel.tscn` juega en un proyecto nuevo y comprueba:
- entrar al Centro por la puerta: animación, fundido, llegada al felpudo, música y cartel;
- salir por el felpudo: la puerta se abre, el jugador sale un paso y la puerta se cierra;
- cruzar andando a la Ruta 1 y volver sin cortes:
  - la ruta precargada al acercarse y despertada al cruzar, con un cruce de pocos ms;
  - el mismo jugador y los mismos seguidores;
  - sin pararse, sin saltos del jugador ni de la cámara y sin fotogramas lentos;
  - la música con fundido cruzado;
  - varias idas y vueltas, y la precarga descargada al alejarse;
- que un warp de llegada que no existe no deja la pantalla en negro.
