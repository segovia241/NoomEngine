# Transición de entrada al combate

Antes de cada combate, la pantalla del mapa se rompe en la transición de Black 2 / White 2 que
corresponde al terreno, y el combate empieza debajo. Viene de pokebw2: `src/ov036/enceff.c`,
`enceff_data.c` y los efectos de `src/ov148` a `src/ov154`.

## Cómo es
1. **Destellos:** dos destellos blancos sobre la pantalla, de 16 fotogramas cada mitad.
2. **Captura:** se captura la pantalla.
3. **Efecto:** la captura se mueve según el efecto.
4. **Fundido:** la pantalla se funde a blanco o a negro; la transición emite `finished`.
5. **Cambio de escena:** se carga el combate debajo y `release()` destapa la pantalla.

Todo cuenta en fotogramas de 60 por segundo, como en la DS.

| Efecto (`kind`) | Qué hace | De dónde sale |
|---|---|---|
| `MODEL` | Plano con huesos texturizado con la captura, que su animación deforma, acerca o aleja | `encount_effect_model` (modelos 07, 09, 05, 03, 01 y sus `.nsbca`), `encounter_effect_model.c` |
| `RIPPLE` | La captura se ondula como el agua por gotas que caen en el centro | `encounter_effect_ripple.c` |
| `CELLS` | Cuadros de 32 px que giran uno a uno y desaparecen (fondo negro) | `encounter_effect_cells.c` |
| `COLUMNS` | Cuadros de 16 px que giran por columnas (fondo blanco) | `encounter_effect_columns.c` |
| `SPREAD` | Cuadros de 16 px que salen volando en ondas desde tres puntos (fondo blanco) | `encounter_effect_spread.c` |
| `FADE` | Solo los destellos y un fundido | Lo que hace B2W2 cuando falta un cut-in |

## El combate se prepara durante la transición
Generar los equipos y arrancar el simulador lleva 1-2 s. Para que no se vea un «Cargando…» al
entrar, el mapa crea la escena de combate al empezar la transición y llama a `begin_loading()`,
que la prepara en un hilo. Al terminar, `play_into_scene` cambia a ese mismo nodo
(`change_scene_to_node`), y el combate aparece ya listo.

**La cámara:** desde el primer fotograma está en la pose inicial de la presentación (sobre el
rival, acercada; `BattleCamera.intro_pose()`), así que `intro()` la abre sin saltos.

**Sin precarga** (el combate abierto solo con F6): «Cargando el combate…» sale solo si la espera
pasa de `loading_message_delay` (0,4 s).

## Qué efecto en cada terreno
`data/encounter/encounter_effects.tres` (`EncounterEffects`) asigna un efecto a cada terreno.
`EncounterEffects.zone_for(map, entrenador, dobles, pescando, fuerte)` decide el terreno con lo
que pisa el jugador: agua (o haciendo Surf), hierba alta o arena. Si no pisa nada de eso, usa el
entorno del mapa: `RpgMap.environment` (`ground`, `cave` o `indoor`).

| Terreno | Efecto | En B2W2 |
|---|---|---|
| `grass` | `wild_grass` (modelo 07) | El mismo |
| `grass_double` (hierba alta, dobles) | `wild_grass_double` (modelo 09) | El mismo |
| `water`, `fishing` | `water_ripple` | El mismo |
| `strong` (fuerte, legendario, sacudida de hierba) | `strong` (modelo 01) | El mismo |
| `trainer` | `trainer` (modelo 05) | El mismo |
| `trainer_water` | `trainer_water` (modelo 03) | El mismo |
| `trainer_indoor` (interior y cueva) | `cells` | El mismo |
| `trainer_sand` | `spread` | El mismo |
| `ground` | `columns` | Cut-in 25, con partículas |
| `cave`, `indoor` | `cells` | Cut-in 25, con partículas |
| `sand` | `spread` | Cut-in 26, con partículas |

Los cut-ins 25 y 26 de B2W2 usan partículas y modelos 3D de `fld3d_ci`, que no están portados.
Esos terrenos usan efectos de cuadros; se cambian en la tabla.

## Personalizar
- **La tabla** (`encounter_effects.tres`): qué efecto va en cada terreno y el de reserva.
- **Cada efecto** (`data/encounter/effects/*.tres`, `EncounterEffect`):
  - tipo;
  - número, duración y color de los destellos;
  - color y fotogramas del fundido final;
  - fondo detrás de la captura;
  - velocidad;
  - sonido;
  - según el tipo: modelo y cuándo empieza el fundido, gotas del agua, tamaño de los cuadros.
- **Un efecto nuevo:** se duplica un `.tres` y se pone en la tabla.
- **La escena** (`scenes/encounter/encounter_transition.tscn`): `%Background`, `%View3D` (con la
  cámara y el modelo), `%Canvas`, `%Flash` y `%Fade` son nodos normales del editor.
- **Señales:** `started`, `captured(imagen)` y `finished`.

```gdscript
var fx := EncounterEffects.load_default().for_zone(EncounterEffects.zone_for(map))
EncounterTransition.play_into_scene(self, fx, "res://scenes/battle/battle_scene.tscn")
# o a mano:
var t := EncounterTransition.play(self, fx)
await t.finished
get_tree().change_scene_to_file(...)
t.release()
```

**Abierta sola** (F6 o la pestaña Escenas de Nova): enseña todos los efectos de la tabla, uno tras
otro, sobre una pantalla de ejemplo.

**En el mapa de prueba:** Start > SIMULACIÓN DE BATALLA la usa con el terreno del jugador.

## Los modelos de B2W2
`tools/rpg/build_encounter_effects.py` copia los modelos (`.glb`) de pokebw2 a
`graphics/encounter/models/<efecto>/`. También convierte sus animaciones de huesos de la DS
(`.nsbca`) a `data/encounter/anims/<efecto>.json` con `tools/rpg/nitro_bca.py`.

**El lector de `.nsbca`** lee:
- las pistas de posición, rotación y escala;
- las rotaciones comprimidas (por pivote o por base).

**Cómo se reproduce:**
- Cada pista se empareja con su hueso por la pose del fotograma 0.
- La cámara es la de la DS: perspectiva de 40°, mirando el plano desde arriba.
- El plano se estira a 16:9.

## Fuentes
pokebw2: `src/ov036/enceff.c`, `src/ov036/enceff_data.c`, `src/ov149/encounter_effect_model.c`,
`src/ov148/encounter_effect_capture.c`, `src/ov150/encounter_effect_grid.c`,
`src/ov151/encounter_effect_ripple.c`, `src/ov152` a `src/ov154`, `src/ov146/event_encounter_cutin.c`
y `res/field/effects/encount_effect_model/`.
