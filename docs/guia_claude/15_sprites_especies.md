# Sprites de las especies de B2W2: cómo se hornean

Uso: `docs/EXTRACTOR_BW2.md` (categoría `pokemon`) y `docs/BATTLE_STAGE.md` (cómo se ven en Nova).
Aquí, cómo funciona `tools/extract/bw2_pokemon.py` y lo que no es obvio.

## Comandos

```bash
python3 tools/rpg/build_bw2_pokemon_sprites.py            # las de la plantilla (SPECIES: charizard, lucario, eevee, pikachu)
python3 tools/extract/extract_bw2.py pokemon              # las 732 especies y formas, ~1,5 min, ~63 MB
python3 tools/extract/extract_bw2.py pokemon --sprites rotomwash,snivy --destino RUTA_DEL_PROYECTO
```

`build_bw2_pokemon_sprites.py` **borra** `graphics/pokemon/{animated,icons,front,back}/` de la plantilla
antes de hornear (los de PokemonGodotPersonal y Essentials ya no se usan); `overworld/` no se toca.
Para añadir una especie a la plantilla, súmala a `SPECIES`, vuelve a lanzarlo y regenera la plantilla.

## De dónde sale

`../pokebw2/res/pokemon/<especie>/` (y `form_N/` para las formas):

| Archivo | Qué es | Cómo se lee |
|---|---|---|
| `front.png`, `back.png` | 256×128 indexado, las piezas; su paleta es la normal; el 0 transparente | `bw2_trainers.read_indexed_png` |
| `front_female.png`… | Las piezas de la hembra (mismas celdas) | ídem |
| `shiny.pal` | Paleta variocolor, JASC-PAL de texto | `read_jasc` |
| `*_multi_animations.nmar`, `*_multi_cells.nmcr` | Poses y su línea de tiempo | `read_file` de `pokebw2/tools/data/nitro_cells.py` |
| `*_animations.nanr.lz11` | Movimiento de cada pieza, **comprimido LZ11** | `read_file` lo descomprime |
| `*_info.bin` | `MCSSBin` **con cola** (nodos «idle») | `bw2_trainers.read_mcss` (lee las celdas e ignora la cola) |
| `icon.png` | 32×64 indexado: dos fotogramas uno encima de otro | → 128×64 en fila, ×2 |

Las celdas, quads y unidades son las de los entrenadores (`06_sprites_entrenadores.md`: una unidad de
`MCSS_DrawQuad` son 16 píxeles, el nodo 0 delante…). El simulador se reutiliza tal cual.

## Formas

`entries()` recorre `form_1`, `form_2`… y les pone el sufijo de Showdown con `FORM_SUFFIXES` (el orden
de `forms.json` y de los `FORM_*` de B2W2): Deoxys attack/defense/speed, Rotom heat/wash/frost/fan/mow,
Kyurem **white (1)** y **black (2)**, Genesect douse/shock/burn/chill, Arceus por tipo (lucha…siniestro,
sin Normal, que es la base), Unown b…z, exclamation, question, etc. Una forma sin sufijo conocido sale como
`<especie>form<N>`.

Arceus solo trae `normal.pal` y `shiny.pal` en sus formas: lo que falta se toma de la especie (`_pick`,
`_geometry_dir`) y la paleta normal de la forma sustituye a la del PNG.

Se saltan `bad_egg` y `none`. El huevo (`egg`) sí sale.

## Del MCSS a la hoja

1. **Línea de tiempo** (`_bake_timeline`): cada secuencia de `*_multi_animations` se simula tick a tick
   (60 por segundo) una vuelta (tope `TICKS_CAP` = 1800); cada estado distinto (pose + celda y SRT de cada
   nodo) se guarda una vez.
2. **Pintado en índices** (`_paint_indices`): cada estado se pinta con la paleta «identidad», así se
   pinta una vez y luego se colorea con la normal y con la variocolor.
3. **Fotogramas únicos**: dos estados que se ven igual (con las piezas normales y las de hembra) son un
   fotograma.
4. **Caja común**: la unión de lo opaco de todos los fotogramas, respecto al origen de MCSS. Todas las
   celdas miden eso y el Pokémon está en el mismo sitio en todas: no hace falta un offset por fotograma.
5. **Cuadrícula**: `columns` ≈ raíz del número de fotogramas (y nunca más de 16384 px). La más grande
   (Yanmega de espaldas) es de 1880×1890.
6. **JSON** por lado (`front.json`, `back.json`): `frame_size`, `columns`, `frame_count`, `origin` (el
   origen de MCSS en la celda) y `sequences` con `[fotograma, ticks]`.

Casi todas las especies tienen una sola secuencia (361 de 395 en las primeras); algunas dos o tres. La 0
es la que se usa.

## En Godot

`SpeciesSprites.sheet_info` lee el `.json` del lado (`front_shiny.png` → `front.json`) con `sheet_meta`;
con él `hframes = columns`, `size = frame_size` y guarda `timeline`, `loop_start` y `fps`.
`frame_at(info, t)` da el fotograma a los `t` segundos (sumando un poco para que `0,1 × 60` no se quede en
5,9999). `AnimatedSpeciesSprite` y `AnimatedSpeciesRect` acumulan el tiempo y preguntan a `frame_at`; sin
`.json` siguen como antes (uno cada `frame_time`).

`AnimatedSpeciesSprite.loops` (vueltas desde `restart()`) sustituye al truco de «el fotograma bajó»
de la presentación: en las hojas de B2W2 el orden de los fotogramas no es creciente.

## Lo que no se porta (todavía)

- **Nodos «idle»** (cola de `*_info.bin`, `MCSS_GetIdleNode`): en B2W2, mientras el Pokémon espera,
  solo se mueven esos nodos. Aquí se ve siempre la animación entera.
- **Las secuencias 1 y 2** de las especies que las tienen.
- Los sprites estáticos de 96×96 (`front_single.png`) y los del musical (`musical/`).
- El grito (`cry.wav`) y la huella (`footprint.png`).

## Cómo comprobarlo

Abrir `extraido/bw2/pokemon/animated/<id>/front.png`: las piezas tienen que encajar en todos los
fotogramas. En Nova, DEBUG (F6) > combate con la especie; la prueba `tests/test_battle_stage.gd`
comprueba que Pikachu se anima con la línea de tiempo del `.json`.
