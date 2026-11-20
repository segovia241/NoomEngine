# Elección de chico o chica (presentación de B2W2)

La pantalla en la que se elige el aspecto del jugador al empezar partida. En la plantilla:
`GenderSelect` (`scripts/system/gender_select/gender_select.gd`, escena
`scenes/system/gender_select.tscn`), usada por `NewGameIntro` (`new_game_intro.gd`). Escribe
`PlayerData.current.appearance` (0 chico, 1 chica), que ya usan `battle_scene.gd` (espalda de
Nate / Rosa) y el resto del juego.

## Cómo es en B2W2 (pokebw2, overlay 294)

| Qué | Dónde |
|---|---|
| Guion de la presentación: `sScriptGender` (abrir el modelo, preguntar, elegir, «¿seguro?», sí → nombre, no → `INTRO_CMD_MODEL_BACK` y otra vez) | `src/ov294/intro_script.c` |
| La elección: `IntroCmd_ChooseGender` (← / → con `SEQ_SE_SELECT1`, A con `SEQ_SE_DECIDE2`, `setTrainerGender`), `IntroCmd_ModelBack`, `IntroCmd_YesNo` | `src/ov294/intro_cmd.c` |
| El modelo 3D y sus fotogramas: `IntroG3d_Open` (`SEQ_SE_OPEN2`), `IntroG3d_SetMode`, `IntroG3d_Animate`, `IntroG3d_AnimateBack`; cámara ortográfica de 16×12 unidades | `src/ov294/intro_g3d.c` |
| Fondos (BG 3 de arriba: pantalla 04, hoja 00, paleta 02 en Black 2 / 01 en White 2) | `IntroCmd_LoadGraphics` en `intro_cmd.c` |

No es un menú: es un modelo 3D (`res/graphics/intro/22/model.glb` en Black 2, `23/` en White 2)
con dos cuadros (los personajes, texturas `int_swan_m/f`) y dos bandas de cuadros con borde
(`int_bg?1?` y `int_bg?2?`). La animación de la elección tiene 121 fotogramas y el juego salta
entre ellos uno por fotograma:

| Fotograma | Qué se ve |
|---|---|
| 60 | los dos, iguales (al abrir y al volver tras «No») |
| 50 | el chico delante; la chica más pequeña y apagada |
| 70 | la chica delante; el chico apagado |
| 0 / 120 | el elegido solo, en el centro; el otro se desvanece (`.nsbma`) |

La textura iluminada o apagada de cada pieza cambia con el patrón de texturas (`.nsbtp`): `.2`
iluminado y `.1` apagado en los personajes; al revés en las bandas.

En B2W2 la elección **solo va con la cruceta**: el táctil pasa los mensajes, pero no elige. La
plantilla añade toque/clic sobre cada personaje (sobre el de atrás: lo pone delante; sobre el de
delante: lo elige; `tap_confirms_at_once` lo elige a la primera).

## Extracción: `tools/rpg/build_gender_select.py`

```bash
python3 tools/rpg/build_gender_select.py            # usa ../pokebw2
python3 tools/rpg/build_gender_select.py /ruta/a/pokebw2
```

| Sale | De |
|---|---|
| `graphics/ui/gender_select/boy.png`, `boy_dim.png`, `girl.png`, `girl_dim.png` (128×256) | `22/int_swan_m.2/.1.png`, `int_swan_f.2/.1.png` (iguales en las dos versiones) |
| `graphics/ui/gender_select/band_{boy,girl}[_dim]_{b2,w2}.png` | se **pintan** los triángulos del modelo (`model.glb`, en el espacio de su hueso con las `inverseBindMatrices`): tesela de cuadros, degradado de los colores de vértice, alfa del material y borde |
| `graphics/ui/gender_select/background_{b2,w2}.png` (320×180) | `04.nscr` + `00.png` + `02.pal`/`01.pal` con `nitro_screen.render`, alargado a la derecha |
| `data/intro/gender_select_{b2,w2}.json` | huesos `12/16.nsbca` (B2) o `14/19.nsbca` (W2) con `nitro_bca.read_bca`; alfa de `13/17.nsbma` (`15/20`); patrón de `18.nsbtp` (`21`). Lectores de BMA0/BTP0 mínimos dentro del script |
| `audio/sfx/ui/intro_open.ogg`, `intro_decide.ogg` | `SEQ_SE_OPEN2`, `SEQ_SE_DECIDE2` con `nds_sequence.render` (mover es el `select.ogg` de siempre) |

El JSON guarda, por fotograma y por pieza (`band_boy`, `band_girl`, `boy`, `girl`): `x`, `y` en
píxeles desde el centro de la pantalla de la DS (16 px por unidad, y hacia abajo), `sx`, `sy`,
`alpha` (0–1) y `lit` (textura iluminada). `bands.<pieza>.origin` es dónde cae el (0, 0) del hueso
en el PNG de la banda.

Trampas:
- Los huesos sin pista de escala en una animación (la de apertura) tienen escala 1, no la de la
  pose de reposo del glb (`bg_boy` 0,85 en y; `swan_girl1` 0,75).
- La apertura de White 2 dura 121 fotogramas; la de Black 2, 41.
- La DS mide 256×192 y la plantilla 320×180: `screen_center` (160, 96) alinea el borde de arriba y
  recorta 12 píxeles por abajo.

## En Godot

`GenderSelect` crea un `Node2D` a ×`pixel_scale` con el fondo y cuatro `Sprite2D`, y en cada
fotograma de física (60 por segundo, como la DS; `speed` lo cambia) pone cada pieza como dice el
JSON. API: `await open()`, `await choose() -> int`, `await go_back()`, `await close()`; señales
`opened`, `preview_changed`, `chosen`, `closed`; `press(botones)` y `tap(aspecto)` para inyectar
entrada; `character_rect(aspecto)` para saber dónde tocar.

Todo se cambia en el inspector de `gender_select.tscn`: las 10 texturas (se pueden poner las
`_w2` o las de otro juego; sin banda = vacía), el JSON, la escala, los fotogramas de cada pose, la
velocidad, quién empieza delante, el toque y los sonidos. En `new_game_intro.tscn`, el paso `IntroStepGender` de la secuencia: las preguntas
(`question`, `confirm_questions`), `confirm` y `scene` (vacía = lista «Chico / Chica» de antes);
el resto de la presentación en [12_presentacion_profesor.md](12_presentacion_profesor.md). Los textos son propios de la plantilla, no los del profesor de
B2W2.

Prueba: `tests/test_gender_select.tscn` (sonda `tests/data/gender_select_probe.gd.txt`); la nueva
partida entera también en `tests/test_mvp_screens.tscn`.
