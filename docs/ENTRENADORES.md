# Entrenadores que te ven, gimnasios, medallas y ficha de entrenador

Como en Black 2 / White 2. Referencias en `../pokebw2`:

| Qué | De dónde |
|---|---|
| Línea de visión, «!», acercarse | `src/ov036/event_trainer_eye.c` (`EventTrainerEye_*`) |
| El guion del entrenador que te ve | `res/field/scripts/global_3000.s` (`TrainerBGMPlayPush`, `TrainerEyeEventStart`, `TrainerSayMessage`, `CallTrainerBattle`, `TrainerFlagSet`) |
| Cuándo se mira | `src/ov036/fieldmap_event.c` (`EventTrainerEye_CheckAll`) |
| El líder, la medalla y la MT | `res/field/scripts/aspertia_city_gym.s` (`TrainerCardHasBadge`, `TrainerCardAddBadge`, `MEPlay SEQ_ME_BADGE`, MT83) |
| La ficha de entrenador | `src/ov186/trainer_card.c`, `trcard_bmp.c`, `badge_view.c`; `res/graphics/trainer_card_gra` |

## 1. Entrenadores que te ven

### En un mapa 2D (`ObjectEvent`)

En el inspector del NPC (o en la pestaña Mapas de Nova):

| Campo | Qué es |
|---|---|
| `trainer_type` | `NINGUNO`, `NORMAL` (mira solo hacia donde mira: `TRAINER_SIGHT_FACING`), `TODAS_DIRECCIONES` (a los cuatro lados: `TRAINER_SIGHT_ALL_DIRS`) o `ESCONDIDO` (el de pokeemerald; mira al frente) |
| `trainer_range` | Casillas que ve (0-15) |
| `script_label` | Su script, como el de cualquier NPC. **El entrenador es el del primer `trainerbattle_*` del script** (como `GetNPCTrainerIDFromSCRID`) |
| `trainer` | Sin script: `TRAINER_X`. Lucha con las frases de su `TrainerData` |

Con script (lo normal):

```
script Ruta1_EventScript_Colegial {
    lock
    faceplayer
    trainerbattle_single(TRAINER_COLEGIAL_PABLO, "¡Alto ahí!", "¡Me has ganado!")
    msgbox("Lo que dice si le hablas ya vencido.")
    release
    end
}
```

Es **el mismo script** al hablarle y al verte: cuando te ve, primero se acerca y después corre el
script, que ya le encuentra a tu lado y mirándote.

Sin script: `trainer = "TRAINER_CHICA_LIDIA"` en el NPC y, en `data/trainers/chica_lidia.tres`,
`intro_text` (antes del combate), `lose_text` (al perder) y `after_text` (vencido; vacío = `lose_text`).
Nova genera el script (`RpgTrainerSight.builtin_script`: `lock`, `faceplayer`, `trainerbattle_single`,
`msgbox`, `release`) y lo compila en memoria.

**Qué pasa al verte** (`RpgTrainerSight.Approach`, las rutinas de `EVENT_TRAINER_EYE_ROUTINES` con los
tiempos de 30 fps pasados a 60):

1. Te quedas quieto; los demás NPC se paran.
2. Suena su música de «te ha visto» (la de su `TrainerData.encounter_music` o la de su `class_id`).
3. Se gira hacia ti y sale el «!» sobre su cabeza, con su sonido.
4. 60 fotogramas; anda hasta la casilla de al lado; 16 fotogramas.
5. Te giras hacia él y corre su script: su frase y el combate.
6. Al ganar queda vencido (`trainer:TRAINER_X` en la partida) y ya no te ve. Si pierdes, la vuelta al
   Centro Pokémon de siempre y seguirá viéndote.

**Cuándo mira** (`RpgMap.try_trainer_sight`): al acabar cada paso y cada fotograma que estás quieto
con el control libre (así uno que se gira te ve aunque no te muevas). Te ve si estás en su línea, a
`trainer_range` casillas como mucho, a la misma altura y sin nada en medio (una pared u otro NPC:
`EventTrainerEye_CheckPathObstacle`), no está vencido y te queda algún Pokémon que pueda luchar.

**Lo que no hace aún:** dos entrenadores que te ven a la vez (B2W2 los junta en un combate doble), el
entrenador escondido que salta del suelo (`MOVE_CODE_HIDE_*`) y la pareja de dobles que te ve junta.

### En un mapa 3D (`Personaje3DBW2`)

En el grupo «Entrenador» del inspector (o en la herramienta de personajes del editor 3D de Nova:
Entrenador, Te ve, Alcance):

| Campo | Qué es |
|---|---|
| `entrenador` | `TRAINER_X`: al hablarle lucha con las frases de su `TrainerData`; vencido dice su `mensaje` (o `after_text`) |
| `vision_tipo` | `NINGUNA`, `AL_FRENTE` o `TODAS` |
| `vision` | Casillas que ve |

Hace lo mismo que en 2D (`Campo3DBW2.comprobar_vista` y `_te_ve`): música, «!» (un `Billboard3DBW2`
con el globo de B2W2 y su saltito), se acerca, os miráis, su frase y el combate; al volver, si ganaste,
queda vencido (`Campo3DBW2.entrenador_pendiente`). Los mapas 3D no tienen scripts `.pks`.

### Ejemplos

- **Gimnasio de Prueba** (2D, `scenes/maps/gimnasio_prueba.tscn`, se entra hablando con el guía del
  Pueblo de Prueba, al este de los NPC): el Colegial (con script, mira a la derecha) y la Chica (solo
  inspector, a los cuatro lados).
- **Pueblo Esmeralda**: la Entrenadora (`trainer_type 1`, visión 4).
- **Ruta de Teselia** (3D, `ruta_tiles`): el Entrenador Guay, que vigila el camino de piedra de la casa.

## 2. Gimnasio y medallas

Las medallas son las ocho de Teselia (`GameBadges.LIST`: Básica, Toxina, Insecto, Voltio, Temblor,
Jet, Leyenda y Ola; los números de B2W2, 0-7). Se guardan en `PlayerData.badges` por su id
(`basic_badge`…). Un fangame con otras medallas cambia `GameBadges.LIST` y los iconos.

| En el script | Qué hace |
|---|---|
| `setbadge(BADGE_BASIC)` / `setbadge(0)` | Da la medalla (`TrainerCardAddBadge`) |
| `checkbadge(BADGE_BASIC)` | `VAR_RESULT` = 1 si la tiene (`TrainerCardHasBadge`) |
| `clearbadge(BADGE_BASIC)` | La quita |
| `playfanfare(MUS_OBTAIN_BADGE)` + `waitfanfare` | La fanfarria de la medalla (`SEQ_ME_BADGE`) |
| `special(GetBadgeCount)` | Cuántas tiene |

El líder de ejemplo (`scripts/maps/gimnasio_prueba.pks`, `GimnasioPrueba_EventScript_Lider`) es el de
Ciudad Hiún: con la medalla dice su frase; sin ella, `trainerbattle_single` con un script de después
(`GimnasioPrueba_EventScript_LiderVencido`) que da la medalla con su fanfarria y la MT83 (Avivar).

## 3. Ficha de entrenador

**FICHA** en el menú del mapa (2D y 3D): `TrainerCardScreen` (`scripts/ui/trainer_card/`).

- **Anverso**: el dibujo del jugador (chico o chica según `PlayerData.appearance`), NOMBRE, N.º ID,
  TIEMPO, POKéDEX (vistos) y DINERO, en las filas de `trcard_bmp.c` (`sTrCardBmpWinDefs`). B2W2 pone en
  el anverso el nombre, la clase de la Unión, la naturaleza, la Pokédex y el dinero, y el ID y el
  tiempo en la lista de la pantalla de arriba; aquí van en las filas de la clase y la naturaleza.
- **Reverso**: las ocho medallas en el recuadro de la firma; las que faltan, en sombra.
- **← / → o A** la giran (`TrainerCard_FlipSeq`: se estrecha con un coseno, cambia de cara y se
  ensancha, 32 fotogramas, sonido `SEQ_SE_SW_CARD_06`). **B** la cierra (`SEQ_SE_SW_CARD_04`).
- Detrás, la cuadrícula de B2W2 que se desplaza en diagonal.

**Gráficos** (`tools/rpg/build_bw2_ficha_entrenador.py` → `graphics/ui/ficha_entrenador/`):
`anverso.png` y `reverso.png` (la ficha de Black 2: la sub-pantalla es de 256 colores, así que se monta
con índices de 8 bits; el magenta de relleno queda transparente), `fondo.png`, `entrenador_chico.png` y
`entrenador_chica.png`, `caja.png` (el fondo de la caja de medallas) y `medallas/1..8.png`.

**Las medallas**: en la caja de medallas de B2W2 (`badge_view.c`) son **modelos 3D**
(`trainer_card_gra` 56-63, con texturas de atlas que no sirven de icono). Como iconos planos se usan
las texturas de cada medalla de la escena de recibirla (`res/demo/fld3d_ci_resources/207`:
`badge_01a`… `badge_05a`, `badge_06.2`, `badge_07.2` y `badge_08.2`), que son la medalla de frente.

**Sonidos**: `audio/me/badge.ogg` (`SEQ_ME_BADGE`), `audio/sfx/ui/ficha_girar.ogg` y
`ficha_cerrar.ogg`, tocados con `tools/rpg/nds_sseq.py`.

## 4. Archivos

```
addons/nova_rpg/rpg_trainer_sight.gd     RpgTrainerSight: línea de visión, Approach, script generado
addons/nova_rpg/rpg_map.gd               try_trainer_sight, run_trainer_script, hablar con `trainer`
addons/nova_rpg/object_event.gd          trainer_type (enum), trainer_range, trainer
addons/nova_rpg/game/trainer_data.gd     intro_text, after_text
addons/nova_rpg/game/game_badges.gd      GameBadges: las medallas
addons/nova_script/runtime/pks_commands.gd   setbadge, checkbadge, clearbadge, BADGE_*, MUS_OBTAIN_BADGE
_templates/project_base/
  scripts/maps3d/personaje3d_bw2.gd      entrenador, vision_tipo, vision
  scripts/maps3d/campo3d_bw2.gd          la vista en 3D, el «!», el combate, FICHA en el menú
  scripts/maps/map_test.gd               FICHA en el menú
  scripts/ui/trainer_card/trainer_card_screen.gd   TrainerCardScreen
  scenes/maps/gimnasio_prueba.tscn       (tools/rpg/build_gimnasio_prueba.py)
  scripts/maps/gimnasio_prueba.pks
  data/trainers/colegial_pablo, chica_lidia, lider_cheren, guay_saul
tools/rpg/build_gimnasio_prueba.py, build_bw2_ficha_entrenador.py, build_mapa_ruta_tiles.gd (el 3D)
tests/test_entrenadores.gd (+ tests/data/entrenadores_probe.gd.txt)
```

Prueba: `godot --headless --path . res://tests/test_entrenadores.tscn` (unos 10 minutos: crea un
proyecto, juega el gimnasio, el líder, la ficha y la ruta 3D).
