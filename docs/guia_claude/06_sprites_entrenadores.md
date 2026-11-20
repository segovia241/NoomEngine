# Sprites de entrenador de B2W2: cómo se hornean

Uso y formato de salida: [`docs/EXTRACTOR_BW2.md`](../EXTRACTOR_BW2.md). Aquí, cómo funciona
`tools/extract/bw2_trainers.py` y lo que no es obvio.

## De dónde sale

`../pokebw2/res/trainers/sprites/{front,back}/<sprite>/` (lo escribe `tools/data/trainer_graphics.py`
de pokebw2 desde los archivos a/0/7/1 y a/0/7/2):

| Archivo | Qué es | Cómo se lee |
|---|---|---|
| `sheet.png` | 256×128 indexado, las piezas; el índice 0 es transparente | `read_indexed_png` (propio, sin dependencias) |
| `normal.pal` | La paleta (la misma que lleva el PNG) | no hace falta |
| `multi_animations.nmar` | Secuencias de poses, con un SRT de la figura | `read_nitro` de `pokebw2/tools/data/nitro_cells.py` (solo lectura) |
| `multi_cells.nmcr` | Cada pose: sus nodos (pieza, posición, secuencia de `animations.nanr`) | ídem |
| `animations.nanr` | Movimiento de cada pieza: celda, traslación, giro, escala | ídem |
| `mcss.bin` | Cada celda: el quad de `sheet.png` que dibuja | `read_mcss` (propio) |
| `cells.ncer` | Las mismas celdas como OAM | no se usa: MCSS dibuja con los quads |
| `single.png` | Retrato de 80×80 | → `portrait.png` |

`mcss.bin` de los entrenadores es `MCSSBin` (src/system/mcss.c) **sin la cola** de los Pokémon:
`u32 count; u16 ancho, alto; s16 offsetX, offsetY;` y `count` celdas de 48 bytes, cada una dos
`MCSSQuad` (`quad` y `quad2`) de seis `fx32`: `x, y, ancho, alto, s, t`. El `nitro_cells.py` de
pokebw2 dice expresamente que este layout no lo lee.

## La trampa de las unidades

En `MCSS_DrawQuad`:

```c
G3_Translate(x, y, 0);          // fx32
G3_Scale(width, height, FX32_ONE);
// vértices (0,0) (0,-0x100) (0x100,-0x100) (0x100,0): 0x100 = 1/16
```

Los vértices miden 1/16, así que el quad mide `ancho/16` unidades; como su ancho en píxeles es
`ancho/4096`, **una unidad son 16 píxeles**. Por eso `x` e `y` del quad se pasan a píxeles
multiplicando por 16 (`x * 16 / 4096`), mientras que `ancho`, `alto`, `s` y `t` ya están en
píxeles/texels (`/ 4096`). Con `x / 4096` sin más, las piezas se amontonan en el origen (se nota en
los sprites cuyos nodos están todos en el mismo punto, como el rival).

Los nodos (`multi_cells`) y las traslaciones de las animaciones están en píxeles (`<< 8` en el C,
que es 1/16 de unidad).

## Cómo se dibuja un estado

Por cada tick (1/60 s) de cada secuencia de `multi_animations` se calcula el estado: la pose, el SRT
de la figura y, por nodo, la celda y su SRT (`_state`). Los nodos `continue` siguen su propio tiempo;
los `reset`, desde que se muestra la pose. Los estados iguales se dibujan una vez.

En coordenadas de pantalla (y hacia abajo), cada quad es:

```
figura:  T(pose.x, pose.y) · R(pose.rot) · S(pose.sx, pose.sy)
pieza:   T(nodo + celda.xy) · R(celda.rot) · S(celda.sx, celda.sy) · T(quad.x, -quad.y) · [0..ancho]×[0..alto]
```

`G3_RotZ(-sin, cos)` del C es, con y hacia abajo, la rotación normal de ángulo `rot·2π/65536`. El
orden de dibujo: el **nodo 0 delante**, y en cada nodo `quad2` delante de `quad` (la `z` baja 0x100
por quad); se pinta al revés, de atrás adelante. Se muestrea el centro de cada píxel (vecino más
cercano) y solo se copian los índices distintos de 0.

Cada fotograma se recorta a lo opaco y se empaqueta en estantes; su `offset` es la esquina respecto
al origen (los pies).

## Cómo comprobarlo

```bash
python3 tools/extract/extract_bw2.py entrenadores --solo-graficos --sprites front/pkmn_trainer_rival,back/pkmn_trainer_nate
```

y abrir `extraido/bw2/entrenadores/.../frames.png`: las piezas tienen que encajar (cara, brazos, la
Ball en la mano al lanzar). En la escena de combate, un combate de entrenador del menú de depuración
(F6) usa `pkmn_trainer_rival`.

## Música

`nds_sseq.render` con cada `res/sound/sequences/bgm/{eye_*,vs_*,win*}` (sin las de Pokémon salvajes y
legendarios: `NOT_TRAINER_MUSIC`). Tres cosas que hubo que enseñarle a `nds_sseq.py`:

- un instrumento del banco puede servir a varios programas (`"program": [61, 63, …]`);
- hay entradas de banco sin programa (`{"unused": "…"}`), que se ignoran;
- una secuencia puede ser un alias de otra (`vs_elite_plasma/data.json` con `"file":
  "SEQ_BGM_VS_NEO_PLASMA"` y sin `sequence.s`).

## Música por clase

`read_classes` añade a cada clase su música de combate y de victoria, como el juego:

- **Combate** (`EventBattleCall_DecideEnvTrainer`, src/ov036/enceff.c): si la clase está en
  `SPECIAL_TRAINER_CLASSES` (tr_tool.c) y su grupo de música es menor que el tamaño de
  `SPECIAL_TRAINER_BGM`, la de ese grupo; si no, `vs_trainer`. Ojo: el grupo 14 (jefes del metro)
  se sale de la tabla y usa `vs_trainer`.
- **Victoria** (`BtlSetup_LoadTrainer`, src/system/btl_setup.c): un `switch` sobre el mismo grupo
  (0-1 → win3, 5 y 9 → win4, 8 y 14 → win5, 7 y 10 → win6, el resto win2). El `switch` está copiado
  como tabla (`WIN_BY_GROUP`); las otras dos tablas se leen del C con expresiones regulares.

`tools/battle/build_trainer_sprites.py` deja la tabla en `data/trainer_classes.json`, que lee
`TrainerData.class_by_id`.
