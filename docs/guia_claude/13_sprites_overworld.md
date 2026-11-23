# Sprites del mapa (overworld) de B2W2: de pokebw2 al orden de Nova

Uso y salida: [`docs/EXTRACTOR_BW2.md`](../EXTRACTOR_BW2.md) (categoría `overworld`). Aquí, el formato
de cada lado, la tabla de conversión y lo que no es obvio. Código: `tools/extract/bw2_overworld.py`
(extractor) y `tools/rpg/build_bw2_overworld.py` (lo que va a la plantilla). Prueba:
`tests/test_bw2_overworld.tscn`.

## Cómo los espera Nova

`RpgObjectGraphics` (`addons/nova_rpg/rpg_object_graphics.gd`) es una hoja de fotogramas de
`frame_size` que se recorre de izquierda a derecha y de arriba abajo, más `frame_map` (imagen de la
tabla de animaciones de pokeemerald → fotograma de la hoja) y `east_frame_map` (lo mismo para el
este, para no voltear). Las tablas de animación son las de pokeemerald (`RpgAnims`): imágenes
`0` mira S, `1` N, `2` O, `3-4` anda S, `5-6` N, `7-8` O; el este es el oeste volteado salvo que
`east_frame_map` diga otra cosa. El sprite se dibuja centrado en la casilla y con los pies en su
borde de abajo (`object_event.gd`: `8 - ancho/2`, `16 - alto`).

La hoja de personaje de Nova (PokeDestiny, `from_sheet_3x4`) es **3 columnas × 4 filas** de 32×32:

| fila | dirección | col 0 | col 1 | col 2 |
|---|---|---|---|---|
| 0 | arriba | quieto | paso 1 | paso 2 |
| 1 | abajo | quieto | paso 1 | paso 2 |
| 2 | izquierda | quieto | paso 1 | paso 2 |
| 3 | derecha | quieto | paso 1 | paso 2 |

Andar es «paso 1, quieto, paso 2, quieto» (`sAnim_GoSouth`: imágenes 3, 0, 4, 0). Mapas:
`frame_map = [3, 0, 6, 4, 5, 1, 2, 7, 8]`, `east_frame_map = {2: 9, 7: 10, 8: 11}`.

El jugador usa la tabla `BRENDAN_MAY_NORMAL` (imágenes 9-17: correr). Antes reutilizaba las de
andar; ahora, si la hoja tiene **8 filas** (3×8), las 4 de abajo son las de correr en el mismo orden
(`from_sheet_3x4(hoja, true)`; `frame_map` de correr = andar + 12, este `{11: 21, 16: 22, 17: 23}`).
Bici y surf son otros `RpgObjectGraphics` (`PlayerAvatar.graphics_mach_bike`, `graphics_acro_bike`,
`graphics_surfing`). La pesca usa una hoja fija de pokeemerald (`rpg_fishing.gd`,
`brendan/fishing.png`) y no admite otra.

Los Pokémon que pasean (`OverworldSprites`) son otra cosa: 6 fotogramas cuadrados en fila, abajo 0,
abajo 1, arriba 0, arriba 1, izquierda 0, izquierda 1 (`FRAME_MAP = [0, 2, 4, 1, 1, 3, 3, 5, 5]`).

## Cómo están en pokebw2

`res/field/actors/<código>/` (lo escribe `tools/data/field_actor_data.py` de pokebw2 desde a/0/4/7 y
a/0/4/8), una carpeta por código de objeto de `generated/obj_codes.txt` (los Pokémon en `pokemon/`,
los modelos 3D en `models/`):

| Archivo | Qué es |
|---|---|
| `data.json` | `type` (`sprite`, `model`, `none`), `billboard_size` (0: 32×32, 2: 64×64), `sprite_controller_type` (el **juego de animaciones**), `gender`, colisión, desplazamiento |
| `sprite.png` | los fotogramas **en una fila**, cuadrados; indexado, índice 0 transparente |
| `sprite.pal` | la paleta JASC de 16 colores; **es la que manda**: si un editor reordenó la del PNG, `palette_indices` de `nitro_2d.py` lo deshace (se usa tal cual, solo lectura) |

El orden de la fila no está en la imagen: lo da el juego de animaciones
(`FIELD_BILLBOARD_ANIM_SETS`, `src/ov036/field_actor_drawdata.c`; cada paso es
`{fotograma, volteo horizontal, volteo vertical, ticks}` o un comando `GOTO`/`END`). En todos los de
personas, la animación `d` (0..3) es «mirar» y la `4 + d` «andar» con las direcciones de la DS en el
orden **arriba, abajo, izquierda, derecha** (el mismo que las filas de Nova, comprobado con las
imágenes); las 8-39 son lo mismo a otras velocidades.

| Juego | Quién (cuántos) | Fotogramas | Disposición |
|---|---|---|---|
| 1 | jugador (hero, heroine, y los de B/N 1 y 4) | 24 | 0-11 andar (3 por dirección: quieto, paso, paso), 12-23 correr (animaciones 40-43) |
| 3 | PNJ (161) | 12 | 3 por dirección |
| 2 | PNJ (99) | 7 | arriba 0-1, abajo 2-3 (el otro paso es el 1/3 **volteado**), izquierda 4-6, derecha = izquierda volteada |
| 15-21, 27-32 | PNJ con animación especial (≈20) | 9-22 | los de 2 o 3 y más fotogramas para la animación 40+ |
| 6 | bici del jugador (232, 241) | 16 | 0-11 pedaleando (como el 3), 12-15 parado (animaciones 0-3) |
| 5 | surf del jugador (233, 242) | 4 | uno por dirección |
| 10 | pescar (239, 248; 64×64) | 12 | 4 por dirección, derecha = izquierda volteada |
| 12 | brazos abiertos del jugador (238, 247) | 16 | 4 por dirección |
| 7, 8, 9, 11 | otras formas del jugador | 2-5 | sin direcciones |
| 13 / 14 | Pokémon (473 / 147) | 6 / 8 | arriba ×2, abajo ×2, izquierda ×2 (y derecha ×2 en el 14) |
| 4, 22-26, 33 | objetos y escenas | 1-20 | sin direcciones |

El jugador: `PLAYER_SPRITE_MAP` (`src/ov036/field_player.c`), por sexo, la forma → código:
normal `HERO`/`HEROINE`, bici `232`/`241`, surf y buceo `233`/`242`, y las formas 4-9 en el orden
de la tabla: `234` alzar el objeto (`objeto`), `235`, `236` el mostrador del Centro (`mostrador`), `238`
brazos abiertos, `239` pescar y `237` sacar la Poké Ball de una MO (`mo`) (`243-248` la chica). Qué es
cada una sale de `PlayerSetSpecialSequence N` en los scripts (el bit i es la forma del índice i de
`PLAYER_EXSTATE_CHANGE_VTABLES`); antes los nombres de 7, 8 y 9 estaban corridos. La mayoría de códigos no tiene nombre (`OBJ_CODE_10`…); se
reconocieron por la imagen: `10` el rival (Matís/Hugh), `249` Bel, `223` Cheren, `7` el Cheren de B/N.

## La tabla de conversión

`layout()` sale de las animaciones, no de números fijos: para cada dirección `d`, el ciclo de andar
(animación `4 + d`, «a, b, c, b») da la fila `[b, a, c]` = [quieto, paso 1, paso 2], con su volteo.

| Hoja de Nova | Celda (fila, col) | Fotograma de pokebw2 (juego 3 / juego 2 / juego 1) |
|---|---|---|
| `andar.png` | (0, 0..2) arriba | 0, 1, 2 / 0, 1, **1 volteado** / 0, 1, 2 |
| | (1, 0..2) abajo | 3, 4, 5 / 2, 3, **3 volteado** / 3, 4, 5 |
| | (2, 0..2) izquierda | 6, 7, 8 / 4, 5, 6 / 6, 7, 8 |
| | (3, 0..2) derecha | 9, 10, 11 / **4, 5, 6 volteados** / 9, 10, 11 |
| `correr.png` (jugador) | igual | 12-23 en el mismo orden |
| `andar_correr.png` | filas 0-3 / 4-7 | andar / correr |
| `quieto.png` (1×4) | fila d | la de «mirar» si no es la de andar (bici: 12-15) |
| `direcciones.png` (n×4) | fila d | los fotogramas distintos de la animación d (surf, pescar, juego 12) |
| `ow.png` (Pokémon) | en fila | abajo 2, 3; arriba 0, 1; izquierda 4, 5; (derecha 6, 7) |

Los volteos se aplican al escribir el PNG: las hojas de Nova no voltean nada salvo el este que no
tenga `east_frame_map`.

## Colores y transparencia

Índice 0 → (0, 0, 0, 0); el resto, el color de la `.pal` (de 5 bits a 8 como hace pokebw2,
`v * 255 // 31`) con alfa 255. La prueba comprueba celda a celda, contra el `sprite.png` de pokebw2,
que lo opaco tiene el mismo color y lo transparente era el índice 0, y que no hay alfas intermedios.

## Trampas

- **Los pasos de los PNJ de 7 fotogramas**: el segundo paso de arriba y abajo no existe, es el
  primero volteado (`1h`), y la derecha entera es la izquierda volteada. Si se copia la tira sin las
  animaciones salen PNJ de 7 columnas que Nova no sabe leer.
- **La bici parada** es otra pose (12-15). Nova usa la misma imagen para «mirar» y para el medio del
  ciclo de andar, así que `nate_bici.tres` usa el pedal 0 al estar parado; `bici_quieto.png` está por
  si se quiere.
- **El surf de B2W2** es solo el jugador sentado (el Pokémon es otro actor); en Nova va encima del
  `surf_blob` de pokeemerald y la altura puede no cuadrar (no comprobado).
- `extract_bw2.py` busca `pokebw2` subiendo de carpeta: desde una copia de trabajo
  (`.claude/worktrees/…`) el de al lado de NoomEngine no está en `../`.
- Se importa `field_actor_data.py` de pokebw2 para leer la tabla de códigos: necesita
  `pokebw2/tools/data` en `sys.path` (sus módulos se importan sin paquete) y se pone
  `sys.dont_write_bytecode` para no dejar `.pyc` en pokebw2.

## Cómo comprobarlo

```bash
python3 tools/extract/extract_bw2.py overworld --sprites hero,10,232,pokemon/linoone
godot --headless --path . res://tests/test_bw2_overworld.tscn
BW2_OVERWORLD_CAPTURE=/tmp/capturas godot --path . res://tests/test_bw2_overworld.tscn   # con ventana
```
