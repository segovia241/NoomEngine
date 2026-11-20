# Extractor de recursos de Black 2 / White 2

`tools/extract/extract_bw2.py` saca recursos de `../pokebw2` a archivos que Godot lee sin nada
especial (PNG, OGG y JSON) en **`extraido/bw2/`**. Esa carpeta no se versiona (`.gitignore`) y
lleva un `.gdignore` para que el editor de NoomEngine no la importe: es un almacén del que copiar a
un juego lo que haga falta.

De momento hay una categoría, **entrenadores**: sus sprites de combate animados y su música. El
resto (gráficos de pantallas, efectos, sonidos…) irá entrando por categorías con el mismo comando.

```bash
python3 tools/extract/extract_bw2.py entrenadores                 # todo (la música necesita ffmpeg)
python3 tools/extract/extract_bw2.py entrenadores --solo-graficos # ~1 min
python3 tools/extract/extract_bw2.py entrenadores --solo-musica -j 6
python3 tools/extract/extract_bw2.py entrenadores --sprites front/hiker,back/pkmn_trainer_nate
python3 tools/extract/extract_bw2.py entrenadores --solo-musica --pistas eye_01,vs_rival
python3 tools/extract/extract_bw2.py entrenadores --pokebw2 /otra/ruta/pokebw2
```

## Qué sale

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
