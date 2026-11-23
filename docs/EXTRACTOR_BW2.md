# Extractor de recursos de Black 2 / White 2

`tools/extract/extract_bw2.py` saca recursos de `../pokebw2` a archivos que Godot lee sin nada
especial (PNG, OGG y JSON) en **`extraido/bw2/`**. Esa carpeta no se versiona (`.gitignore`) y
lleva un `.gdignore` para que el editor de NoomEngine no la importe: es un almacén del que copiar a
un juego lo que haga falta.

De momento hay cuatro categorías: **pokemon** (sprites de combate animados e iconos de las especies), **objetos** (iconos de los objetos), **entrenadores** (sus sprites de combate animados y su música) y
**overworld** (los sprites del mapa: personas, el jugador en todas sus formas, objetos y Pokémon que
pasean, en el orden de fotogramas de Nova). El resto (gráficos de pantallas, efectos, sonidos…) irá
entrando por categorías con el mismo comando.

```bash
python3 tools/extract/extract_bw2.py entrenadores                 # todo (la música necesita ffmpeg)
python3 tools/extract/extract_bw2.py entrenadores --solo-graficos # ~1 min
python3 tools/extract/extract_bw2.py entrenadores --solo-musica -j 6
python3 tools/extract/extract_bw2.py entrenadores --sprites front/hiker,back/pkmn_trainer_nate
python3 tools/extract/extract_bw2.py entrenadores --solo-musica --pistas eye_01,vs_rival
python3 tools/extract/extract_bw2.py entrenadores --pokebw2 /otra/ruta/pokebw2
python3 tools/extract/extract_bw2.py overworld                    # los 968, ~10 s
python3 tools/extract/extract_bw2.py overworld --sprites hero,youngster,pokemon/axew
python3 tools/extract/extract_bw2.py pokemon                      # 732 especies y formas, ~1,5 min
python3 tools/extract/extract_bw2.py pokemon --sprites pikachu,rotomwash --destino RUTA_DEL_PROYECTO
python3 tools/extract/extract_bw2.py objetos                      # iconos de los 618 objetos (32 × 32)
python3 tools/extract/extract_bw2.py objetos --destino _templates/project_base   # los de la plantilla
```

## Qué sale

**pokemon** (sprites de combate e iconos de las especies; proceso en
`docs/guia_claude/15_sprites_especies.md`), con la forma de `res://graphics/pokemon/`:

```
extraido/bw2/pokemon/
  animated/<id>/front.png            fotogramas en cuadrícula de celdas iguales (normal)
  animated/<id>/front_shiny.png      con la paleta variocolor
  animated/<id>/front_female*.png    si la hembra es distinta
  animated/<id>/front.json           geometría y línea de tiempo (común a las variantes)
  animated/<id>/back*.png, back.json
  icons/<id>.png                     el icono a ×2: 128×64, dos fotogramas
```

`front.json`: `{"fps": 60, "frame_size": [w, h], "columns": c, "frame_count": n, "origin": [x, y],
"sequences": [{"loop", "loop_start", "frames": [[fotograma, ticks], ...]}]}`. Con `--destino` se escribe
directamente en `graphics/pokemon/` del proyecto; `SpeciesSprites` lo anima solo.

**objetos**: el icono de cada objeto en `extraido/bw2/objetos/<id>.png` (o `graphics/items/` del proyecto
con `--destino`), con el id de Nova / Showdown (`ALIASES` de `bw2_items.py` para los que B2W2 llama
distinto: `x_defend` → `xdefense`, `blk_apricorn` → `blackapricorn`…). El dibujo y la paleta de cada
objeto salen de `ITEM_GRAPHICS_CHARS_AND_PALETTES` (`pml_item.c`): varios comparten dibujo con otra
paleta (Despertar usa el de Antiquemar).

**entrenadores** y **overworld**:

```
extraido/bw2/
  entrenadores/
    front/<sprite>/frames.png   los rivales (188): los fotogramas, recortados y empaquetados
    front/<sprite>/anim.json    dónde está cada fotograma y las secuencias
    front/<sprite>/portrait.png el retrato de 80×80 fuera del combate (los que lo tienen)
    back/<sprite>/...           las espaldas (31): el jugador (pkmn_trainer_nate, _rosa) y otros
    classes.json                por clase: nombre, sexo, sprite de frente, de espalda y música
                                de «te ha visto», de combate y de victoria (tr_tool.c,
                                enceff.c, btl_setup.c)
  musica/entrenadores/
    eye_*.ogg                   «te ha visto un entrenador» (16)
    vs_*.ogg                    combates contra entrenadores, líderes, Alto Mando, campeones… (31)
    win*.ogg                    victorias (7)
    musica.json                 {pista: {"sequence": "SEQ_BGM_…", "loop_offset": segundos}}
```

La música es la introducción más una vuelta del bucle; `loop_offset` es dónde empieza el bucle
(lo que pide `RpgMusicTrack.loop_offset`).

### anim.json

```json
{
  "fps": 60,
  "frame_count": 27,
  "frames": [ { "rect": [x, y, ancho, alto], "offset": [dx, dy] }, ... ],
  "sequences": [
    { "loop": false, "loop_start": 0, "frames": [ [fotograma, ticks], ... ] }
  ]
}
```

- `rect`: el trozo de `frames.png`. `offset`: dónde va su esquina de arriba a la izquierda respecto
  al origen del sprite, que son **los pies** (el origen de MCSS).
- Cada secuencia es una lista de `[fotograma, ticks]`; un tick es 1/60 s. Con `loop`, al acabar se
  vuelve a `loop_start` (índice en esa lista).
- **Secuencia 0**: la de aparecer al empezar el combate (el rival). **Secuencia 1** en las espaldas
  del jugador (Nate, Rosa y las de varias piezas): **lanzar la Poké Ball**. En los rivales la 1 suele
  ser una pose quieta que el combate no usa.

Para dibujarlo en Godot basta un `Sprite2D` con `region_enabled`, `centered = false`,
`region_rect = rect` y `offset = offset`, cambiando de fotograma cada `ticks / 60` segundos. Es lo
que hace `BattleTrainerSprite` (`addons/nova_battle/stage/battle_trainer_sprite.gd`):

```gdscript
var s := BattleTrainerSprite.create("hiker")             # front/hiker
var me := BattleTrainerSprite.create("pkmn_trainer_nate", true)   # back/…
add_child(s)
s.scale = Vector2(2, 2)        # son de píxel ×1 de la DS
s.play(BattleTrainerSprite.SEQ_APPEAR)
await s.finished
```

`BattleTrainerSprite` busca los sprites en `res://graphics/battle/trainers/<front|back>/<sprite>/`:
para usar uno del extractor en un juego, copia su carpeta ahí.

## En la plantilla

`tools/battle/build_trainer_sprites.py` hornea con el mismo código los que usa la plantilla
(espaldas `pkmn_trainer_nate` y `pkmn_trainer_rosa`; rivales `youngster`, `lass`, `hiker`,
`pkmn_trainer_rival`, `pkmn_trainer_bianca`), la música `eye_01` / `eye_02` como
`data/music/trainer_eye_NN.tres` y la tabla de clases `data/trainer_classes.json`.

**Por clase** (`TrainerData.class_id`, p. ej. `"youngster"`, `"leader_cheren"`): lo que el
entrenador deje vacío (`sprite`, `encounter_music`, `battle_music`, `victory_music`) sale de su
clase. Cada música se busca como `data/music/trainer_<pista>.tres` o, si no, como
`audio/bgm/trainer/<pista>.ogg` con el bucle de `audio/bgm/trainer/musica.json`: para tener la de
los líderes, el rival, el Equipo Plasma… basta copiar ahí `extraido/bw2/musica/entrenadores/`
(con su `musica.json`). Si no está, la de siempre (`battle_trainer.tres`, `battle_win_trainer.tres`).

En el combate:

- **El rival** (`TrainerData.sprite` → `battle_scene.trainer_sprite`): aparece en negro mientras la
  cámara se abre, recupera el color y hace su animación (efecto `BTLV_EFFECT_FIRST + 6`); tras «¡X
  quiere luchar!» espera a que acabe (+ 7) y, al sacar a su Pokémon, se aparta y se desvanece en 20
  fotogramas (+ 8).
- **El jugador**: su espalda (`PlayerData.appearance`: Nate o Rosa; o `player_trainer_sprite`)
  lanza la Poké Ball (+ 1 y + 3: la Ball sale a los 34 fotogramas) y 30 después se oscurece y se
  desvanece en 16. También contra salvajes, como en B2W2.
- **Al vencerle** (`BattleClient_ExitTrainerBattle`, efecto + 63): tras «¡Has vencido a X!» el
  rival vuelve a entrar en su pose quieta, deslizándose y apareciendo en 16 fotogramas, y dice su
  frase. Con dos, el primero se aparta (+ 64) y entra el segundo con la suya.
- **Dos rivales** (`trainerbattle_two_trainers`, el multi de B2W2): uno detrás de cada Pokémon;
  con uno solo en un doble, entre los dos.
- **Sombra**: los entrenadores llevan la misma sombra que los Pokémon (`BattleStageView.add_shadow`,
  con los ajustes `shadow_*`), y se va con ellos.
- **«Te ha visto»**: suena desde el texto de `trainerbattle_*` hasta el combate (pokeemerald
  `PlayTrainerEncounterMusic`); con dos entrenadores, la de cada uno con su texto.

La entrada al vencerle es aproximada: en B2W2 el efecto + 63 también mueve la cámara y coloca al
entrenador con coordenadas del mundo 3D (`TrainerMove`, sin decompilar); aquí entra en el sitio de
la presentación, deslizándose `foe_trainer_win_slide` desde la izquierda.

Ajustes en la escena de combate (grupo *Presentación*): `trainer_sprite`, `player_trainer_sprite`,
`trainer_sprite_scale`, `player_trainer_offset`, `foe_trainer_offset`, `foe_trainer_leave`,
`trainer2_name`, `trainer2_sprite`, `trainer2_lose_text` y `foe_trainer_win_slide`.

Prueba: `tests/test_trainer_sprites.tscn`. Cómo está hecho el horneado (el formato MCSS y sus
trampas): `docs/guia_claude/06_sprites_entrenadores.md`.

## Sprites del mapa (overworld)

```
extraido/bw2/overworld/
  <carpeta>/            la de res/field/actors/ de pokebw2: youngster, hero, 232, pokemon/axew…
    andar.png           3×4 de 32×32: filas arriba, abajo, izquierda, derecha; columnas quieto,
                        paso 1, paso 2 (la hoja de personaje de Nova, RpgObjectGraphics.from_sheet_3x4)
    correr.png          3×4 (solo el jugador: hero, heroine y los de B/N)
    andar_correr.png    3×8: andar y correr debajo (la del jugador de Nova)
    quieto.png          1×4: la pose de parado cuando no es la de andar (la bici)
    direcciones.png     n×4: una fila por dirección con sus fotogramas (surf, pescar de 64×64…)
    ow.png              Pokémon: 6 (u 8) fotogramas en fila en el orden de OverworldSprites
    original.png        la tira de pokebw2 tal cual (para las animaciones especiales)
  overworld.json        el índice
  animaciones_bw2.json  los juegos de animaciones de B2W2 (FIELD_BILLBOARD_ANIM_SETS), por número
```

Salen **968 sprites**: 620 Pokémon (`ow.png`), 287 con `andar.png` (personas, el jugador, la bici;
4 de ellos con correr: Nate, Rosa y los protagonistas de B/N), 12 con `direcciones.png` (surf, pescar
y brazos abiertos del jugador, también los de B/N) y 49 solo
con `original.png` (objetos, Poké Balls, escenas, formas especiales). Los modelos 3D (`type: model`) y
los códigos sin gráfico no salen.

`overworld.json`:

```json
{
 "orden_direcciones": ["arriba", "abajo", "izquierda", "derecha"],
 "jugador": {"nate": {"normal": "hero", "bici": "232", "surf": "233", "pescar": "239", …},
             "rosa": {"normal": "heroine", "bici": "241", …}},
 "formas_jugador": {"normal": "andar y correr", "bici": "en bici", …},
 "sprites": {
  "youngster": {"codigo": "OBJ_CODE_YOUNGSTER", "valor": 11, "tipo": "persona_u_objeto",
                "celda": 32, "fotogramas": 7, "animacion_bw2": 2, "genero": "GENDER_MALE",
                "hojas": {"andar": {"archivo": "andar.png", "columnas": 3, "filas": 4,
                                    "celdas": [[[0, false], [1, false], [1, true]], …]},
                          "original": {…}}},
  "hero": {…, "tipo": "jugador", "jugador": [{"quien": "nate", "forma": "normal"}]}
 }
}
```

`celdas` dice de qué fotograma de `sprite.png` de pokebw2 sale cada celda y si va volteado. El nombre
de la carpeta es el del código (`OBJ_CODE_YOUNGSTER` → `youngster`); la mayoría de códigos no tiene
nombre (`10`, `249`…): la clase de entrenador está en el nombre cuando la hay. Formato de pokebw2,
juegos de animaciones y la tabla de conversión: `docs/guia_claude/13_sprites_overworld.md`.

### En la plantilla

`tools/rpg/build_bw2_overworld.py` (mismo código) deja en `graphics/characters/bw2/` (con
`indice.json`) y `data/characters/bw2/` (los `RpgObjectGraphics`):

| Nombre | De pokebw2 | Hojas | Recursos |
|---|---|---|---|
| `nate`, `rosa` | `hero` / `heroine`, bici `232` / `241`, surf `233` / `242` | `andar_correr.png` (3×8), `bici.png` (3×4), `bici_quieto.png` (1×4), `surf.png` (1×4) | `nate.tres` (andar y correr, tabla del jugador), `nate_bici.tres`, `nate_surf.tres` (igual `rosa*`) |
| `youngster` | `youngster` | `andar.png` | `youngster.tres` |
| `lass` | `lass` | ídem | `lass.tres` |
| `hiker` | `hiker` (montañero) | ídem | `hiker.tres` |
| `nurse` | `nurse` (enfermera) | ídem | `nurse.tres` |
| `clerk_m`, `clerk_f` | `clerk_m_67`, `clerk_f` (dependiente/a) | ídem | `clerk_m.tres`, `clerk_f.tres` |
| `scientist_m` | `scientist_m_52` (científico; profesor genérico) | ídem | `scientist_m.tres` |
| `rival` | `10` (Matís/Hugh, reconocido por la imagen) | ídem | `rival.tres` |
| `bianca` | `249` (Bel) | ídem | `bianca.tres` |

**Usarlos** (la plantilla sigue con sus gráficos de antes):

- Un PNJ: en su `ObjectEvent`, `graphics = res://data/characters/bw2/<nombre>.tres` (en el editor
  o con `o.set_graphics(load(...))`). Cualquier otro de `extraido/bw2/overworld/<x>/andar.png`
  sirve igual con `RpgObjectGraphics.from_sheet_3x4(load(".../andar.png"))` o copiando un `.tres`.
- El jugador: en la escena del mapa, nodo `Player`: `graphics = nate.tres`,
  `graphics_mach_bike` / `graphics_acro_bike = nate_bici.tres`, `graphics_surfing = nate_surf.tres`.
  En `scripts/maps/map_test.gd`, `BOY_GRAPHICS` / `GIRL_GRAPHICS` (el aspecto de la nueva partida) a
  `data/characters/bw2/nate.tres` / `rosa.tres`. Con correr: la hoja de 8 filas ya lo trae.
- Pescar: Nova usa la hoja de pokeemerald (`rpg_fishing.gd`); la de B2W2 (`pescar`, 64×64) está en el
  extractor (`239/direcciones.png`) pero no se puede poner sin tocar `rpg_fishing.gd`.

Prueba: `tests/test_bw2_overworld.tscn` (tamaños, transparencia, cada celda contra pokebw2 píxel a
píxel y el jugador y un PNJ andando en `map_test`).
